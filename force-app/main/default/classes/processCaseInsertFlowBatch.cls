global with sharing class processCaseInsertFlowBatch implements Database.Batchable<sObject>{
    public processCaseInsertFlowBatch(){
        
    }
    public Database.QueryLocator start(Database.BatchableContext BC){     
        return Database.getQueryLocator([select id, status,Trigger_Case_Status_Insert_Flow__c  from Case where CreatedBy.profile.name != 'System Administrator' AND Status IN ('QA/QC Review','Funding Decision','Application Review') AND Trigger_Case_Status_Insert_Flow__c != true]);  
    } 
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
     public void finish(Database.BatchableContext BC){
         system.debug('Finish method');
     }

}