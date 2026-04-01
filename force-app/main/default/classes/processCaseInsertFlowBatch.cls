/*------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ProcessCaseInsertFlowBatch
* @DESCRIPTION  :  updates Trigger_Case_Status_Insert_Flow__c=true
* @AUTHOR       :  Salesforce Admin1
* @DATE         :  7/18/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------Added as part of review now fix:Sunitha
*/
// updated the Class name as part of ReviewNow Fix:Class names should comply with a naming convention.
global with sharing class ProcessCaseInsertFlowBatch implements Database.Batchable<sObject>{
    /* Constructor for processCaseInsertFlowBatch - Added as part of review now fix:Sunitha*/
    public ProcessCaseInsertFlowBatch(){
        
    }
    /*returns records to process - Added as part of review now fix:Sunitha*/
    public Database.QueryLocator start(Database.BatchableContext BC){     
        return Database.getQueryLocator([select id, status,Trigger_Case_Status_Insert_Flow__c  from Case where CreatedBy.profile.name != 'System Administrator' AND Status IN ('QA/QC Review','Funding Decision','Application Review') AND Trigger_Case_Status_Insert_Flow__c != true]);  
    } 
    /*updates Trigger_Case_Status_Insert_Flow__c to true  - Added as part of review now fix:Sunitha*/
    public void execute(Database.BatchableContext BC, List<Case> scope){
        List<Case> CaseToUpdate = new List<Case>();
        for(case cs :scope){
            cs.Trigger_Case_Status_Insert_Flow__c = true;
            CaseToUpdate.add(cs);
        }
        if(CaseToUpdate.size()> 0){
            update CaseToUpdate;
        }
    }
     /*Finsh method  - Added as part of review now fix:Sunitha*/
     public void finish(Database.BatchableContext BC){
         
     }

}