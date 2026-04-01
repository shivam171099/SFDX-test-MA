/*
------------------------------------------------
* @NAME             :   FollowUpCopyJob 
* @DESCRIPTION      :   Copy values from parent visit to FollowUp visit
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   10/10/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public class FollowUpCopyJob  implements Queueable{
    Id parentVisitId;
    Id followupVisitId;
    public static Boolean hasRetried = false;
    
    /** @description Constructor to initialize parent and follow-up visit IDs */
    public FollowUpCopyJob(Id parentVisitId, Id followupVisitId){
        this.parentVisitId=parentVisitId;
        this.followupVisitId=followupVisitId; 
       
    }
 
    /** @description Executes the queueable job to copy assessment data from parent to follow-up visit */
    public void execute(QueueableContext context){
         //Get all Assessment Tasks of parent visit
        List<AssessmentTask> parentAssessmentTasks =[
            Select Id, parentId,AssessmentTaskDefinitionId from AssessmentTask  where parentId=:parentVisitId WITH SECURITY_ENFORCED
        ];
        
        //Map parent AssessmentTaskId -> parent AssessmentTask
        Map<Id, AssessmentTask> parentAssessmentTaskMap= new Map<Id,AssessmentTask>();
        for(AssessmentTask t: parentAssessmentTasks){
            parentAssessmentTaskMap.put(t.Id, t);
        }
        
        //Get parent InspectionAssessmentIndicators - Only Pass or Fail
        List<InspectionAssessmentInd> parentInspecAssesIndicators=[
            Select Id,AssessmentTaskId,Result,AssessmentIndDefinitionId,TextFieldResponse,NumberFieldResponse
            from InspectionAssessmentInd 
            where AssessmentTaskId IN: parentAssessmentTasks AND Result IN ('Pass','Fail','Inconclusive','NA') WITH SECURITY_ENFORCED
        ];
        
        //Map parent InspectionAssessmentInd -> parent InspectionAssessmentInd
        Map<Id,InspectionAssessmentInd> parentInspecAssesIndicatorsMap = new Map<Id,InspectionAssessmentInd>();
        for(InspectionAssessmentInd p : parentInspecAssesIndicators){
            parentInspecAssesIndicatorsMap.put(p.Id, p);
        }

        //Get parent selected options AssessmentIndValue for filtered InspectionAssessmentInd
        List<AssessmentIndValue> parentAssesIndValues = [
            Select Id,SourceObjectId,AssessmentIndDefinedValueId from AssessmentIndValue
            where SourceObjectId IN:parentInspecAssesIndicators  WITH SECURITY_ENFORCED
        ];
        
        // Get Assessment Tasks for follow-up visit
        List<AssessmentTask> followUpAssessmentTasks = [
            SELECT Id, AssessmentTaskDefinitionId
            FROM AssessmentTask
            Where ParentId =:followupVisitId WITH SECURITY_ENFORCED
        ];
        
        Map<Id,AssessmentTask> followUpTaskMap = new Map<Id, AssessmentTask>(followUpAssessmentTasks);
       
       
        List<InspectionAssessmentInd> followUpInspecAssesIndicators = [
            SELECT Id, AssessmentTaskId, AssessmentIndDefinitionId
            FROM InspectionAssessmentInd
            WHERE AssessmentTaskId IN :followUpAssessmentTasks WITH SECURITY_ENFORCED
        ];
       
        
        if(followUpInspecAssesIndicators.isEmpty() && !test.isRunningtest() && !hasRetried){
            hasRetried=true;
            System.enqueueJob(new FollowUpCopyJob(parentVisitId,followupVisitId));
        }
        
       Map<String, Id> followUpKeyToInsAssesIndicatorId= new Map<String,Id>();
        
        for(InspectionAssessmentInd f:followUpInspecAssesIndicators ){
            AssessmentTask followUpAssesTask = followUpTaskMap.get(f.AssessmentTaskId);
            if(followUpAssesTask!=null){
                String key = followUpAssesTask.AssessmentTaskDefinitionId +'_'+f.AssessmentIndDefinitionId;
                followUpKeyToInsAssesIndicatorId.put(key,f.Id);
            }
        }

       //Map parent Indicator Id-> follow-up Indicator Id
        Map<Id,Id> parentToFollowUpInspecAssesIndMap= new Map<Id,Id>();
        for(InspectionAssessmentInd p :parentInspecAssesIndicators){
            AssessmentTask parentAssesTask =parentAssessmentTaskMap.get(p.AssessmentTaskId);
            if(parentAssesTask!=null){
                String key = parentAssesTask.AssessmentTaskDefinitionId +'_'+p.AssessmentIndDefinitionId;
                Id followUpInspAssesIndId = followUpKeyToInsAssesIndicatorId.get(key);
                if(followUpInspAssesIndId!=null){
                    parentToFollowUpInspecAssesIndMap.put(p.Id, followUpInspAssesIndId);
                } 
            }
        }
       
        // insert selected options to follow-up AssessmentIndicatorValues
        List<AssessmentIndValue> followUpAssesIndValuesToInsert = new List<AssessmentIndValue>();
        for(AssessmentIndValue parentAssesIndVal : parentAssesIndValues){
            if(parentToFollowUpInspecAssesIndMap.containsKey(parentAssesIndVal.SourceObjectId)){
                 AssessmentIndValue newVal = new AssessmentIndValue();
                 newVal.SourceObjectId = parentToFollowUpInspecAssesIndMap.get(parentAssesIndVal.SourceObjectId);
                 newVal.AssessmentIndDefinedValueId = parentAssesIndVal.AssessmentIndDefinedValueId;
                 followUpAssesIndValuesToInsert.add(newVal);
            }
            
        }
        if(!followUpAssesIndValuesToInsert.isEmpty()){
            insert followUpAssesIndValuesToInsert;
        }
        
        //Update follow-up InspectionAssessmentIndicators - pass or fail 
        List<InspectionAssessmentInd> followUpIndicatorsToUpdate = new List<InspectionAssessmentInd>();
        for(Id parentInsAssesIndId :parentToFollowUpInspecAssesIndMap.keySet() ){
            Id followUpInsAssesInd = parentToFollowUpInspecAssesIndMap.get(parentInsAssesIndId);
            InspectionAssessmentInd parentInsAssesInd = parentInspecAssesIndicatorsMap.get(parentInsAssesIndId);
            if(parentInsAssesInd!=null){
                followUpIndicatorsToUpdate.add(new InspectionAssessmentInd(
                    Id=followUpInsAssesInd,
                    Result=parentInsAssesInd.Result,
                   TextFieldResponse=parentInsAssesInd.TextFieldResponse,
                    NumberFieldResponse=parentInsAssesInd.NumberFieldResponse
                ));
            } 
        }
        if(!followUpIndicatorsToUpdate.isEmpty()){
            update followUpIndicatorsToUpdate;
        }
        
        // insert related uploaded files for failed questions
     List<ContentDocumentLink> parentQuestionFiles= [
         select Id, LinkedEntityId,
         ContentDocumentId 
         from ContentDocumentLink 
         where LinkedEntityId IN:parentToFollowUpInspecAssesIndMap.keySet() AND 
         LinkedEntityId IN (Select Id from InspectionAssessmentInd where Result='Fail') WITH SECURITY_ENFORCED
       ];
        
         List<ContentDocumentLink> followupFileLinks = new List<ContentDocumentLink>();
        for(ContentDocumentLink fileLink :parentQuestionFiles){
            Id parentIndId = fileLink.LinkedEntityId;
            if(parentToFollowUpInspecAssesIndMap.containsKey(parentIndId)){
                followupFileLinks.add(new ContentDocumentLink(
                    ContentDocumentId = fileLink.ContentDocumentId,
                    LinkedEntityId=parentToFollowUpInspecAssesIndMap.get(parentIndId),
                    ShareType ='V',
                    Visibility='AllUsers'
                ));
            }
        }
        if(!followupFileLinks.isEmpty()){
            insert followupFileLinks;
            
        }
        
    }
    

}