public with sharing class BatchTimeoutCases implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([select id, status, Timeout_Reason__c, Unsubmitted_Draft__c, Send_Back_to_Draft_Timeout__c, Application_Match_Timeouts__c from Case where Unsubmitted_Draft__c = true or Send_Back_to_Draft_Timeout__c = true or Application_Match_Timeouts__c = true]);  
    }
  
     public void execute(Database.BatchableContext BC, List<Case> scope){
        System.debug('scope >> ' + scope);
        List<Case> CaseToUpdate = new List<Case>();
        for(Case varCase : scope){    
            if(varCase.Unsubmitted_Draft__c == true){
                varCase.Status = 'App Timeout';
                varCase.Timeout_Reason__c = '21 Day Unsubmitted Draft';
            }
            if(varCase.Send_Back_to_Draft_Timeout__c == true){
                varCase.Timeout_Reason__c = '14 Day Returned Draft';
                varCase.Status = 'App Timeout';
            }
            if(varCase.Application_Match_Timeouts__c == true){
                varCase.Status = 'App Timeout';
                varCase.Timeout_Reason__c = '21 Day Application Match';
            }
            CaseToUpdate.add(varCase); 
        }
        update CaseToUpdate;                      
      }
  
     public void finish(Database.BatchableContext BC){
     }
}