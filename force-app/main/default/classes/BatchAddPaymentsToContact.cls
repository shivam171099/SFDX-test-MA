public with sharing class BatchAddPaymentsToContact implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([SELECT Id, Tenant__c, Case__r.Renters_Contact__c from Payment__c where Tenant_Mismatch__c = true]);  
          
    }
  
     public void execute(Database.BatchableContext BC, List<Payment__c> scope){
          
        List<Payment__c> PaymentContactToUpdate = new List<Payment__c>();
        for(Payment__c varPayment : scope){
            varPayment.Tenant__c = varPayment.Case__r.Renters_Contact__c;
            PaymentContactToUpdate.add(varPayment);
        }
        update PaymentContactToUpdate;
                
      }
  
     public void finish(Database.BatchableContext BC){
     }
}