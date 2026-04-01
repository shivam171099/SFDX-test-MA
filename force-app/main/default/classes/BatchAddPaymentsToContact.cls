/** @description Batch class to update Payment Tenant field from associated Case Renters Contact */
public with sharing class BatchAddPaymentsToContact implements Database.Batchable<sObject>{
    /** @description Returns query locator for Payment records with Tenant mismatch */
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([SELECT Id, Tenant__c, Case__r.Renters_Contact__c from Payment__c where Tenant_Mismatch__c = true]);  
          
    }
  
     /** @description Updates Tenant field on Payment records from Case Renters Contact */
     public void execute(Database.BatchableContext BC, List<Payment__c> scope){
          
        List<Payment__c> PaymentContactToUpdate = new List<Payment__c>();
        for(Payment__c varPayment : scope){
            varPayment.Tenant__c = varPayment.Case__r.Renters_Contact__c;
            PaymentContactToUpdate.add(varPayment);
        }
        update PaymentContactToUpdate;
                
      }
  
     /** @description Performs post-batch processing operations */
     public void finish(Database.BatchableContext BC){
     }
}