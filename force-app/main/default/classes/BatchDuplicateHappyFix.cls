public with sharing class BatchDuplicateHappyFix implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator([SELECT Id, Contact_Type__c,MailingState, MailingCity, MailingCountry, MailingPostalCode, MailingStreet, OtherState, OtherCity, OtherCountry, OtherPostalCode, OtherStreet FROM Contact WHERE MailingState != null AND OtherState = null AND (Contact_Type__c = 'Household' OR Contact_Type__c = '')]);
     }
  
     public void execute(Database.BatchableContext BC, List<Contact> scope){
        System.debug('scope >> ' + scope.size());
        List<Contact> lstContactToUpdate = new List<Contact>();
       for(Contact varContact : scope){
        varContact.OtherState = varContact.MailingState;
        varContact.OtherCity = varContact.MailingCity;
        varContact.OtherCountry = varContact.MailingCountry;
        varContact.OtherPostalCode = varContact.MailingPostalCode;
        varContact.OtherStreet = varContact.MailingStreet;
        lstContactToUpdate.add(varContact);
       }
    //    System.debug('lstContactToUpdate[0]' + lstContactToUpdate[0]);
       update lstContactToUpdate;
      }
  
     public void finish(Database.BatchableContext BC){
     }
}