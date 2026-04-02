// This is a batch class to handle operations in bulk.
public with sharing class BatchTimeoutCases implements Database.Batchable<sObject>{
    // This method is to query records and sent to execution method.
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([select id, status, Timeout_Reason__c, Unsubmitted_Draft__c, Send_Back_to_Draft_Timeout__c, Application_Match_Timeouts__c from Case where Unsubmitted_Draft__c = true or Send_Back_to_Draft_Timeout__c = true or Application_Match_Timeouts__c = true ]);  
    }
  	// Execute method to handle the DML logics.
     public void execute(Database.BatchableContext BC, List<Case> scope){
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
  	// Finish method to handle post execution jobs.
     public void finish(Database.BatchableContext BC){
     }
}