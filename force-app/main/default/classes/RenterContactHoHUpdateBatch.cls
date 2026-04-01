/**
 * @description Batch class to update is_HoH__c field to true for Contacts linked to Cases.
 * @author      Mahesh
 * @date        2026-02-09
 */
public class RenterContactHoHUpdateBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    /** @description Counter to track total number of successfully processed records across all batches */
    private Integer totalProcessed = 0;
    /** @description Counter to track total number of failed records across all batches */
    private Integer totalFailed = 0;
    
    /**
     * @description Returns QueryLocator for Contacts with is_HoH__c=false linked to Cases.
     * @param batchContext The Database.BatchableContext object containing batch job information.
     * @return Database.QueryLocator QueryLocator containing Contact records to be processed.
     */
    public Database.QueryLocator start(Database.BatchableContext batchContext) {
        String query = 'SELECT Id, is_HoH__c ' +
                       'FROM Contact ' +
                       'WHERE is_HoH__c = false ' +
                       'AND Id IN (SELECT Renters_Contact__c FROM Case WHERE Renters_Contact__c != NULL) ' +
                       'WITH SECURITY_ENFORCED';
        
        return Database.getQueryLocator(query);
    }
    
    /**
     * @description Sets is_HoH__c to true and performs bulk update with partial success handling.
     * @param batchContext The Database.BatchableContext object containing batch job information.
     * @param scope List of Contact records to be processed in the current batch.
     */
    public void execute(Database.BatchableContext batchContext, List<Contact> scope) {
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for (Contact con : scope) {
            con.is_HoH__c = true;
            contactsToUpdate.add(con);
        }
        
        if (!contactsToUpdate.isEmpty()) {
            Database.SaveResult[] saveResults = Database.update(contactsToUpdate, false);
            
            for (Database.SaveResult sr : saveResults) {
                if (sr.isSuccess()) {
                    totalProcessed++;
                } else {
                    totalFailed++;
                    for (Database.Error err : sr.getErrors()) {
                        System.debug(LoggingLevel.ERROR, 
                            'RenterContactHoHUpdateBatch - Error updating Contact Id: ' + sr.getId() + 
                            ' | Field: ' + err.getFields() + 
                            ' | Message: ' + err.getMessage());
                    }
                }
            }
        }
    }
    
    /**
     * @description Logs summary of processed and failed records to debug log.
     * @param batchContext The Database.BatchableContext object containing batch job information.
     */
    public void finish(Database.BatchableContext batchContext) {
        System.debug(LoggingLevel.INFO, 
            '=== RenterContactHoHUpdateBatch Completed ===' +
            '\nTotal Records Processed Successfully: ' + totalProcessed +
            '\nTotal Records Failed: ' + totalFailed +
            '\nTotal Records Attempted: ' + (totalProcessed + totalFailed));
    }
}