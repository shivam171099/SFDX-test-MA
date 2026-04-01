/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchCreatePersonAccForFuzzy
* @DESCRIPTION  :  Batch class to create Person Accounts for fuzzy contacts that are related to EA Cases
*                  via Case_Family__c records. Only creates Person Account if contact has Case_Family__c
*                  records linked to a Case.
* @AUTHOR       :  Ashwini
* @DATE         :  12/03/2026
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
public with sharing class EA_BatchCreatePersonAccForFuzzy implements Database.Batchable<SObject> {
    
    private static final String CLASS_NAME = 'EA_BatchCreatePersonAccForFuzzy';
    private static final String PERSON_RECORDTYPE_NAME = 'Person';
    private String configQuery;
    private Integer batchSize;
    
    /**
     * @description Start method to define the query for Case_Family__c records with fuzzy contacts without Person Account
     * @param bc BatchableContext
     * @return Database.QueryLocator with Case_Family__c records to process
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<Batch_Job_Configuration__mdt> batchConfigList = [
            SELECT Id, Batch_Size__c, SOQL_Query__c 
            FROM Batch_Job_Configuration__mdt 
            WHERE DeveloperName = :CLASS_NAME
        ];
        
        if (!batchConfigList.isEmpty()) {
            Batch_Job_Configuration__mdt batchConfig = batchConfigList.get(0);
            configQuery = batchConfig.SOQL_Query__c;
            batchSize = Integer.valueOf(batchConfig.Batch_Size__c);
        }
        return Database.getQueryLocator(configQuery);
    }
    
    /**
     * @description Execute method to process each batch of Case_Family__c records
     * @param bc BatchableContext
     * @param scope List of Case_Family__c records to process
     */
    public void execute(Database.BatchableContext bc, List<Case_Family__c> scope) {
        try {
            Map<Id, Contact> uniqueContactsMap = extractUniqueContacts(scope);
            if (uniqueContactsMap.isEmpty()) {
                return;
            }
            
            Id personRecordTypeId = getPersonAccountRecordTypeId();
            if (personRecordTypeId == null) {
                logError('execute', 'Person Account RecordType not found with DeveloperName: ' + PERSON_RECORDTYPE_NAME);
                return;
            }
            
            Map<Id, Account> contactToAccountMap = createPersonAccounts(uniqueContactsMap, personRecordTypeId);
            updateContactsWithPersonAccount(contactToAccountMap);
            
        } catch (Exception ex) {
            logError('execute', ex.getMessage() + ' >> Line No.' + ex.getLineNumber());
        }
    }
    
    /**
     * @description Finish method called after all batches are processed
     * @param bc BatchableContext
     */
    public void finish(Database.BatchableContext bc) {
        System.debug(LoggingLevel.INFO, CLASS_NAME + ': Batch process completed successfully.');
    }
    
    /**
     * @description Extracts unique Contacts from Case_Family__c records to avoid duplicate Person Account creation
     * @param caseFamilyRecords List of Case_Family__c records
     * @return Map of Contact Id to Contact record with relevant fields
     */
    private Map<Id, Contact> extractUniqueContacts(List<Case_Family__c> caseFamilyRecords) {
        Map<Id, Contact> uniqueContactsMap = new Map<Id, Contact>();
        
        for (Case_Family__c cf : caseFamilyRecords) {
            if (cf.Contact__c != null && cf.Contact__r != null && !uniqueContactsMap.containsKey(cf.Contact__c)) {
                Contact con = new Contact(
                    Id = cf.Contact__c,
                    FirstName = cf.Contact__r.FirstName,
                    LastName = cf.Contact__r.LastName
                );
                uniqueContactsMap.put(cf.Contact__c, con);
            }
        }
        
        return uniqueContactsMap;
    }
    
    /**
     * @description Gets the Person Account RecordType Id
     * @return RecordType Id or null if not found
     */
    private Id getPersonAccountRecordTypeId() {
        List<RecordType> recordTypes = [
            SELECT Id 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName = :PERSON_RECORDTYPE_NAME
            AND IsPersonType = true
            LIMIT 1
        ];
        
        return recordTypes.isEmpty() ? null : recordTypes[0].Id;
    }
    
    /**
     * @description Creates Person Accounts for unique contacts
     * @param uniqueContactsMap Map of Contact Id to Contact record
     * @param recordTypeId Person Account RecordType Id
     * @return Map of Contact Id to created Account
     */
    private Map<Id, Account> createPersonAccounts(Map<Id, Contact> uniqueContactsMap, Id recordTypeId) {
        Map<Id, Account> contactToAccountMap = new Map<Id, Account>();
        List<Account> accountsToInsert = new List<Account>();
        
        for (Id contactId : uniqueContactsMap.keySet()) {
            Contact con = uniqueContactsMap.get(contactId);
            Account personAccount = new Account(
                FirstName = con.FirstName,
                LastName = con.LastName,
                RecordTypeId = recordTypeId,
                Master_Contact__pc = contactId
            );
            accountsToInsert.add(personAccount);
            contactToAccountMap.put(contactId, personAccount);
        }
        
        if (!accountsToInsert.isEmpty() && Schema.sObjectType.Account.isCreateable()) {
            Database.SaveResult[] saveResults = Database.insert(accountsToInsert, false);
            logSaveErrors(saveResults, 'Account Insert');
        }
        
        return contactToAccountMap;
    }
    
    /**
     * @description Updates Contacts with the newly created Person Account lookup
     * @param contactToAccountMap Map of Contact Id to Account
     */
    private void updateContactsWithPersonAccount(Map<Id, Account> contactToAccountMap) {
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for (Id contactId : contactToAccountMap.keySet()) {
            Account personAccount = contactToAccountMap.get(contactId);
            
            if (personAccount.Id != null) {
                Contact contactToUpdate = new Contact(
                    Id = contactId,
                    Person_Account__c = personAccount.Id
                );
                contactsToUpdate.add(contactToUpdate);
            }
        }
        
        if (!contactsToUpdate.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
            Database.SaveResult[] saveResults = Database.update(contactsToUpdate, false);
            logSaveErrors(saveResults, 'Contact Update');
        }
    }
    
    /**
     * @description Logs save errors from Database operations
     * @param saveResults Array of SaveResult
     * @param operation Description of the operation
     */
    private void logSaveErrors(Database.SaveResult[] saveResults, String operation) {
        List<String> errorMessages = new List<String>();
        
        for (Database.SaveResult sr : saveResults) {
            if (!sr.isSuccess()) {
                List<Database.Error> errors = sr.getErrors();
                String errorDetails = buildErrorDetails(errors, operation);
                if (String.isNotBlank(errorDetails)) {
                    errorMessages.add(errorDetails);
                }
            }
        }
        
        for (String errorMessage : errorMessages) {
            logError('logSaveErrors', errorMessage);
        }
    }
    
    /**
     * @description Builds error details string from Database.Error list
     * @param errors List of Database.Error
     * @param operation Description of the operation
     * @return Concatenated error details string
     */
    private String buildErrorDetails(List<Database.Error> errors, String operation) {
        List<String> errorParts = new List<String>();
        
        for (Database.Error err : errors) {
            errorParts.add('Fields: ' + err.getFields() + ', Message: ' + err.getMessage());
        }
        
        if (errorParts.isEmpty()) {
            return '';
        }
        
        return operation + ' Error - ' + String.join(errorParts, '; ');
    }
    
    /**
     * @description Logs error messages using CreateLogMessage
     * @param methodName Name of the method where error occurred
     * @param errorMessage Error message to log
     */
    private void logError(String methodName, String errorMessage) {
        CreateLogMessage.logMessageRecord(CLASS_NAME, methodName, errorMessage, 'ERROR');
    }
}
//__________________________GenAI: Generated code ends here______________________________//