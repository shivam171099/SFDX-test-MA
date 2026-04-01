/*
------------------------------------------------
* @NAME             :   VisitAccountMappingBatch 
* @DESCRIPTION      :   Batch class to map existing Visit records' AccountId field with Unit__c.EA_Program_Name__r.Id
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   01/08/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class VisitAccountMappingBatch implements Database.Batchable<sObject> {
    
    //Returns QueryLocator for Visit records with Unit but no AccountId to process in batch
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, AccountId, Unit__c, Unit__r.EA_Program_Name__c 
            FROM Visit 
            WHERE Unit__c != null 
            AND AccountId = null
            AND Unit__r.EA_Program_Name__c != null 
        ]);
    }
    // Updates Visit records' AccountId with their associated Unit's EA_Program_Name__c value
    public void execute(Database.BatchableContext bc, List<Visit> scope) {
        for (Visit visit : scope) {
            visit.AccountId = visit.Unit__r.EA_Program_Name__c;
        }
        
        update scope;
    }
    //Empty finish method 
    public void finish(Database.BatchableContext bc) {
        
    }
}