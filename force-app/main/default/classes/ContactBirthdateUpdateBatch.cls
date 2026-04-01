/**
 * @description Batch class to copy the standard Birthdate field value to the custom Birth_Date__c text field
 *              on Contact records. This batch processes all Contacts where Birthdate is not null.
 * @author Mahesh
 * @date 2026-02-02
 */
public with sharing class ContactBirthdateUpdateBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    private Integer totalRecordsProcessed = 0;
    private Integer totalRecordsFailed = 0;
    
    // Returns QueryLocator for Contact records with Birthdate populated
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Birthdate, Birth_Date__c  FROM Contact WHERE Birthdate != NULL AND Birth_Date__c = NULL]);
    }
    
    // Processes each batch of Contact records and copies Birthdate to Birth_Date__c
    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for (Contact con : scope) {
            con.Birth_Date__c = String.valueOf(con.Birthdate);
            contactsToUpdate.add(con);
        }
        
        if (!contactsToUpdate.isEmpty()) {
            Database.SaveResult[] saveResults = Database.update(contactsToUpdate, false);
            
            for (Database.SaveResult sr : saveResults) {
                if (sr.isSuccess()) {
                    totalRecordsProcessed++;
                } else {
                    totalRecordsFailed++;
                    for (Database.Error err : sr.getErrors()) {
                        System.debug(LoggingLevel.ERROR, 'Error updating Contact: ' + err.getStatusCode() + ' - ' + err.getMessage());
                    }
                }
            }
        }
    }
    
    // Logs the final statistics after all batches are processed
    public void finish(Database.BatchableContext bc) {
        System.debug(LoggingLevel.INFO, 'ContactBirthdateUpdateBatch completed. Records processed: ' + totalRecordsProcessed + ', Records failed: ' + totalRecordsFailed);
    }
}