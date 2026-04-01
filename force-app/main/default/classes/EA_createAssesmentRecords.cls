public without sharing  class EA_createAssesmentRecords {
    @InvocableMethod(label='Get Assesment')
    public static void createChildAssesmentRecords(List<AssesmentRequest> request) {
       // User syAdminUser = [Select id,UserRoleId,Email from user where Profile.Name='System Administrator' LIMIT 1];
       // System.runAs(syAdminUser){
        List<Assessment> AssessmentList = request.get(0).Assessments;
        String caseId = request.get(0).CaseId;
        List<Assessment> newAssessmentList = new List<Assessment>();
        Set<Id> pdIds = new Set<Id>();
       
        List<Assessment> assessmentRecs = [Select Id,EA_PersonDisability__c, EA_PersonDisability__r.HouseholdMember__r.Name from Assessment WHERE CaseId =:caseId AND RecordType.DeveloperName = 'Reasonable_Accommodation_Request' WITH SECURITY_ENFORCED LIMIT 50000];
        Set<Id> assessmentIds = new Set<Id>();
        Map<Id,String> assessmentMap = new Map<Id,String>();
        for(Assessment assessmentId :assessmentRecs){
            assessmentIds.add(assessmentId.Id);
            assessmentMap.put(assessmentId.EA_PersonDisability__c,assessmentId.Id);
        }
        Group ADAC = [select Id,Name, DeveloperName from Group where Name = 'ADAC' and Type = 'Queue' WITH SECURITY_ENFORCED LIMIT 1];
        If(AssessmentList != null){
            for(Assessment acs: AssessmentList){
                Integer Counter = 1;
                List<String> accReasonList = acs.EA_RequestedAccommodations__c.split(';');
                for(String accReason :accReasonList){
                    Assessment assess = new Assessment();
                    System.debug('assessmentIDDDDD>>>>>'+assessmentMap.get(acs.EA_PersonDisability__c));
                    assess.ParentId = assessmentMap.get(acs.EA_PersonDisability__c);
                    assess.EA_Assessment__c = acs.Id;
                    assess.EA_RequestedAccommodation__c = accReason;
                    assess.AssessmentStatus = acs.AssessmentStatus;
                    assess.EA_ETOCaseNumber__c = acs.EA_ETOCaseNumber__c;
                    assess.RecordTypeId = acs.RecordTypeId;
                    if(Counter <= 9){
                    	assess.Name = acs.Name +'-0'+ Counter;
                    }else{
                        assess.Name = acs.Name +'-'+ Counter;
                    }
                    assess.Type='Reasonable Accommodation'; 
                    assess.EA_DesiredPlacementRegion__c = acs.EA_DesiredPlacementRegion__c;
                    assess.EA_FirstName__c = acs.EA_FirstName__c;
                    assess.EA_LastName__c = acs.EA_LastName__c;
                    assess.EA_PartythatsubmittedRArequest__c = acs.EA_PartythatsubmittedRArequest__c;
                    assess.EA_HouseholdMember__c = acs.EA_HouseholdMember__c;
                    assess.EA_ChildAssessmentCaseNumber__c = acs.CaseId;
                    assess.EA_CaseNumberInfo__c = acs.EA_CaseNumberInfo__c;
                    assess.EA_ChildAssessmentContactNumber__c = acs.ContactId;
                    assess.EA_PersonDisabilityChild__c = acs.EA_PersonDisability__c;
                    assess.OwnerId = ADAC.Id;
                    newAssessmentList.add(assess);
                    Counter++;
                }
            }
            System.debug('newAssessmentList>>>>>'+newAssessmentList);
            If(newAssessmentList != null && Schema.sObjectType.Assessment.isCreateable()){
                Insert newAssessmentList;
            }
      //  }
        }
    }
    public class AssesmentRequest{
        @InvocableVariable
        public List<Assessment> Assessments;
        
        @InvocableVariable
        public String CaseId;
        
        
    }
}