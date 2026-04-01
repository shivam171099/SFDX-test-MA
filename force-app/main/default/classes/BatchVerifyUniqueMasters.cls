/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  BatchVerifyUniqueMasters
* @DESCRIPTION  :  Batch class to verify Unique contacts where Person Account has only 1 contact (SUCCESS cases).
*                  This is a read-only verification batch that:
*                  1. Finds Unique contacts with Person Accounts
*                  2. Counts how many contacts each Person Account has
*                  3. Reports SUCCESS (PA has 1 contact) vs PENDING (PA has multiple contacts)
*                  4. Logs individual details for contacts still sharing Person Accounts
* @AUTHOR       :  Ashwini
* @DATE         :  27/03/2026
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
public with sharing class BatchVerifyUniqueMasters implements Database.Batchable<SObject>, Database.Stateful {
    
    private static final String CLASS_NAME = 'BatchVerifyUniqueMasters';
    private String configQuery;
    private Integer batchSize;
    
    // Stateful counters to track across batches
    private Integer successCount = 0;
    private Integer pendingCount = 0;
    private Integer totalProcessed = 0;
    
    /**
     * @description Start method to query Unique contacts that have Person Accounts
     * @param bc BatchableContext
     * @return Database.QueryLocator with Contact records to verify
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<Batch_Job_Configuration__mdt> batchConfigList = [
            SELECT Id, Batch_Size__c, SOQL_Query__c 
            FROM Batch_Job_Configuration__mdt 
            WHERE DeveloperName = :CLASS_NAME
            LIMIT 1
        ];
        
        if (!batchConfigList.isEmpty()) {
            Batch_Job_Configuration__mdt batchConfig = batchConfigList[0];
            configQuery = batchConfig.SOQL_Query__c;
            batchSize = Integer.valueOf(batchConfig.Batch_Size__c);
        } else {
            // Default query if no configuration found
            configQuery = 'SELECT Id, Name, FirstName, LastName, Person_Account__c, ' +
                         'Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c ' +
                         'FROM Contact ' +
                         'WHERE Contact_Match_Type__c = \'Unique\' ' +
                         'AND Contact_Duplicate_Type__c =\'Master\' ' +
                         'AND Person_Account__c != null ' +
                         'AND Contact_Type__c IN (\'Household\', \'\', null)';
            logInfo('start', 'No batch configuration found. Using default query.');
        }
        
        logInfo('start', CLASS_NAME + ' batch started.');
        return Database.getQueryLocator(configQuery);
    }
    
    /**
     * @description Execute method to verify each batch of Unique contacts
     * @param bc BatchableContext
     * @param scope List of Contact records to verify
     */
    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        try {
            // Step 1: Collect all Person Account IDs from scope
            Set<Id> personAccountIds = collectPersonAccountIds(scope);
            
            if (personAccountIds.isEmpty()) {
                logInfo('execute', 'No Person Account IDs found in this batch.');
                return;
            }
            
            // Step 2: Query all contacts for these Person Accounts and build count map
            Map<Id, Integer> paContactCount = buildContactCountMap(personAccountIds);
            
            // Step 3: Categorize contacts as SUCCESS or PENDING
            for (Contact con : scope) {
                totalProcessed++;
                Integer count = paContactCount.get(con.Person_Account__c);
                
                if (count != null && count == 1) {
                    // SUCCESS - Contact is correctly isolated
                    successCount++;
                } else {
                    // PENDING - Contact still shares PA with others
                    pendingCount++;
                    
                    // Log individual pending contact details
                    String details = 'NEEDS FIX -> Contact: ' + con.Name + 
                                    ' | Id: ' + con.Id + 
                                    ' | PA: ' + con.Person_Account__c + 
                                    ' | Contacts in PA: ' + count;
                    logInfo('execute', details);
                }
            }
            
            logInfo('execute', 'Batch processed: ' + scope.size() + ' contacts. ' +
                   'Running totals - Success: ' + successCount + ', Pending: ' + pendingCount);
            
        } catch (Exception ex) {
            logError('execute', ex.getMessage() + ' >> Line No.' + ex.getLineNumber());
        }
    }
    
    /**
     * @description Finish method called after all batches are processed
     * @param bc BatchableContext
     */
    public void finish(Database.BatchableContext bc) {
        // Log final summary
        logInfo('finish', 'Total Unique contacts processed: ' + totalProcessed);
        logInfo('finish', 'SUCCESS - Correctly Isolated (PA has only 1 contact): ' + successCount);
        logInfo('finish', 'PENDING - Still Sharing PA (needs fixing): ' + pendingCount);
        
        if (pendingCount == 0) {
            logInfo('finish', 'ALL UNIQUE CONTACTS ARE CORRECTLY ISOLATED! Batch completed successfully.');
        } else {
            logInfo('finish', 'Some Unique contacts still share Person Accounts. Check INFO logs for details.');
        }
        
        logInfo('finish', CLASS_NAME + ': Batch process completed.');
    }
    
    /**
     * @description Collects Person Account IDs from the scope
     * @param contacts List of contacts
     * @return Set of Person Account IDs
     */
    private Set<Id> collectPersonAccountIds(List<Contact> contacts) {
        Set<Id> personAccountIds = new Set<Id>();
        for (Contact con : contacts) {
            if (String.isNotBlank(con.Person_Account__c)) {
                personAccountIds.add(con.Person_Account__c);
            }
        }
        return personAccountIds;
    }
    
    /**
     * @description Builds a map of Person Account ID to contact count
     * @param personAccountIds Set of Person Account IDs
     * @return Map of Person Account ID to Integer count
     */
    private Map<Id, Integer> buildContactCountMap(Set<Id> personAccountIds) {
        // Initialize map with zero counts
        Map<Id, Integer> paContactCount = new Map<Id, Integer>();
        for (Id paId : personAccountIds) {
            paContactCount.put(paId, 0);
        }
        
        // Query all contacts for these Person Accounts
        List<Contact> allContactsInPAs = [
            SELECT Id, Person_Account__c
            FROM Contact
            WHERE Person_Account__c IN :personAccountIds
            AND (Contact_Type__c = 'Household' OR Contact_Type__c = null)
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ];
        
        // Count contacts per Person Account
        for (Contact con : allContactsInPAs) {
            Integer currentCount = paContactCount.get(con.Person_Account__c);
            if (currentCount != null) {
                paContactCount.put(con.Person_Account__c, currentCount + 1);
            }
        }
        
        return paContactCount;
    }
    
    /**
     * @description Logs error messages using CreateLogMessage
     * @param methodName Name of the method where error occurred
     * @param errorMessage Error message to log
     */
    private void logError(String methodName, String errorMessage) {
        CreateLogMessage.logMessageRecord(CLASS_NAME, methodName, errorMessage, 'ERROR');
    }
    
    /**
     * @description Logs info messages using CreateLogMessage
     * @param methodName Name of the method
     * @param message Info message to log
     */
    private void logInfo(String methodName, String message) {
        CreateLogMessage.logMessageRecord(CLASS_NAME, methodName, message, 'INFO');
    }
}