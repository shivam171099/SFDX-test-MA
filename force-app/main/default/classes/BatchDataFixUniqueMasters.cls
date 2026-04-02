/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  BatchDataFixUniqueMasters
* @DESCRIPTION  :  Batch class to fix Unique Master contacts that share Person Accounts with other contacts.
*                  1. Check if Unique contact's Person Account has more than one Contact associated
*                  2. If multiple contacts exist, create new Person Account for the Unique contact
*                  3. Re-run master determination rules on existing Person Account for remaining contacts
*                  4. Update all duplicates to point to new master, handle fuzzy contacts
* @AUTHOR       :  Ashwini
* @DATE         :  12/03/2026
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
public with sharing class BatchDataFixUniqueMasters implements Database.Batchable<SObject> {
    
    private static final String CLASS_NAME = 'BatchDataFixUniqueMasters';
    private static final String PERSON_RECORDTYPE_NAME = 'Person';
    private String configQuery;
    private Integer batchSize;
    
    /**
     * @description Start method to query Unique Master contacts that have Person Accounts
     * @param bc BatchableContext
     * @return Database.QueryLocator with Contact records to process
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        List<Batch_Job_Configuration__mdt> batchConfigList = [SELECT Id, Batch_Size__c, SOQL_Query__c FROM Batch_Job_Configuration__mdt WHERE DeveloperName =:CLASS_NAME];
        
        if(!batchConfigList.isEmpty()){
           Batch_Job_Configuration__mdt batchConfig = batchConfigList.get(0);
           configQuery = batchConfig.SOQL_Query__c;
           batchSize = Integer.valueOf(batchConfig.Batch_Size__c);
        }
        return Database.getQueryLocator(configQuery);
    }
    
    /**
     * @description Execute method to process each batch of Unique Master contacts
     * @param bc BatchableContext
     * @param scope List of Contact records to process
     */
    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        try {
            // Step 1: Collect all Person Account IDs from scope
            Set<Id> personAccountIds = collectPersonAccountIds(scope);
            if (personAccountIds.isEmpty()) {
                return;
            }
            
            // Step 2: Query all contacts associated with these Person Accounts
            Map<Id, List<Contact>> contactsByPersonAccount = queryContactsByPersonAccount(personAccountIds);
            
            // Step 3: Build a Set of unique contact IDs from scope for O(1) lookup
            Set<Id> scopeContactIds = new Set<Id>();
            for (Contact con : scope) {
                scopeContactIds.add(con.Id);
            }
            
            // Step 4: Identify Unique contacts that need new Person Accounts (PA has multiple contacts)
            List<Contact> uniqueContactsNeedingNewPA = new List<Contact>();
            Map<Id, List<Contact>> remainingContactsByPA = new Map<Id, List<Contact>>();
            
            for (Contact uniqueContact : scope) {
                Id personAccountId = uniqueContact.Person_Account__c;
                List<Contact> allContactsInPA = contactsByPersonAccount.get(personAccountId);
                
                if (allContactsInPA != null && allContactsInPA.size() > 1) {
                    uniqueContactsNeedingNewPA.add(uniqueContact);
                    
                    // Build remaining contacts list using the pre-built map
                    List<Contact> remaining = buildRemainingContactsList(allContactsInPA, uniqueContact.Id);
                    remainingContactsByPA.put(personAccountId, remaining);
                    
                    logInfo('execute', 'Unique contact ' + uniqueContact.Id + ' shares Person Account ' + 
                            personAccountId + ' with ' + (allContactsInPA.size() - 1) + ' other contacts');
                }
            }
            
            if (uniqueContactsNeedingNewPA.isEmpty()) {
                logInfo('execute', 'No Unique contacts found that need new Person Accounts in this batch');
                return;
            }
            
            // Step 5: Get Person Account RecordType Id
            Id personRecordTypeId = getPersonAccountRecordTypeId();
            if (personRecordTypeId == null) {
                logError('execute', 'Person Account RecordType not found with DeveloperName: ' + PERSON_RECORDTYPE_NAME);
                return;
            }
            
            // Step 6: Create new Person Accounts for Unique contacts
            Map<Id, Account> contactToNewAccountMap = createPersonAccountsForUniqueContacts(
                uniqueContactsNeedingNewPA, personRecordTypeId);
            
            // Step 7: Update Unique contacts with new Person Account IDs
            updateUniqueContactsWithNewPA(contactToNewAccountMap);
            
            // Step 8: Re-run master determination on existing Person Accounts for remaining contacts
            processRemainingContactsOnExistingPA(remainingContactsByPA);
            
        } catch (Exception ex) {
            logError('execute', ex.getMessage() + ' >> Line No.' + ex.getLineNumber());
        }
    }
    
    /**
     * @description Builds a list of remaining contacts excluding the specified contact ID
     * @param allContacts List of all contacts
     * @param excludeContactId Contact ID to exclude
     * @return List of remaining contacts
     */
    private List<Contact> buildRemainingContactsList(List<Contact> allContacts, Id excludeContactId) {
        List<Contact> remaining = new List<Contact>();
        for (Contact con : allContacts) {
            if (con.Id != excludeContactId) {
                remaining.add(con);
            }
        }
        return remaining;
    }
    
    /**
     * @description Finish method called after all batches are processed
     * @param bc BatchableContext
     */
    public void finish(Database.BatchableContext bc) {
        logInfo('finish', CLASS_NAME + ': Batch process completed successfully.');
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
     * @description Queries all contacts associated with given Person Accounts
     * @param personAccountIds Set of Person Account IDs
     * @return Map of Person Account ID to List of Contacts
     */
    private Map<Id, List<Contact>> queryContactsByPersonAccount(Set<Id> personAccountIds) {
        Map<Id, List<Contact>> contactsByPA = new Map<Id, List<Contact>>();
        
        List<Contact> allContacts = [
            SELECT Id, FirstName, LastName, Name, Person_Account__c, Contact_Match_Type__c,
                   Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c,
                   (SELECT Id, CreatedDate FROM Users ORDER BY CreatedDate DESC LIMIT 1)
            FROM Contact 
            WHERE Person_Account__c IN :personAccountIds
            AND Contact_Type__c IN ('Household', '', NULL)
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ];
        
        for (Contact con : allContacts) {
            if (!contactsByPA.containsKey(con.Person_Account__c)) {
                contactsByPA.put(con.Person_Account__c, new List<Contact>());
            }
            contactsByPA.get(con.Person_Account__c).add(con);
        }
        
        return contactsByPA;
    }
    
    /**
     * @description Gets the Person Account RecordType Id
     * @return RecordType Id or null if not found
     */
    private Id getPersonAccountRecordTypeId() {
        try {
            return Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get(PERSON_RECORDTYPE_NAME).getRecordTypeId();
        } catch (Exception ex) {
            logError('getPersonAccountRecordTypeId', 'Error getting RecordType: ' + ex.getMessage());
            return null;
        }
    }
    
    /**
     * @description Creates new Person Accounts for Unique contacts
     * @param uniqueContacts List of Unique contacts needing new Person Accounts
     * @param recordTypeId Person Account RecordType Id
     * @return Map of Contact Id to created Account
     */
    private Map<Id, Account> createPersonAccountsForUniqueContacts(List<Contact> uniqueContacts, Id recordTypeId) {
        Map<Id, Account> contactToAccountMap = new Map<Id, Account>();
        List<Account> accountsToInsert = new List<Account>();
        Map<Integer, Contact> indexToContactMap = new Map<Integer, Contact>();
        
        for (Integer i = 0; i < uniqueContacts.size(); i++) {
            Contact con = uniqueContacts[i];
            Account personAccount = new Account(
                FirstName = con.FirstName,
                LastName = con.LastName,
                RecordTypeId = recordTypeId,
                Master_Contact__pc = con.Id,
                OwnerId = System.Label.AdminIdTaskcreation
            );
            accountsToInsert.add(personAccount);
            indexToContactMap.put(i, con);
        }
        
        if (!accountsToInsert.isEmpty() && Schema.sObjectType.Account.isCreateable()) {
            Database.SaveResult[] saveResults = Database.insert(accountsToInsert, false);
            
            for (Integer i = 0; i < saveResults.size(); i++) {
                Database.SaveResult sr = saveResults[i];
                Contact originalContact = indexToContactMap.get(i);
                
                if (sr.isSuccess()) {
                    contactToAccountMap.put(originalContact.Id, accountsToInsert[i]);
                    logInfo('createPersonAccountsForUniqueContacts', 
                            'Created new Person Account ' + sr.getId() + ' for Unique contact ' + originalContact.Id);
                } else {
                    logSaveErrors(new List<Database.SaveResult>{ sr }, 'Account Insert for Contact ' + originalContact.Id);
                }
            }
        }
        
        return contactToAccountMap;
    }
    
    /**
     * @description Updates Unique contacts with their new Person Account IDs
     * @param contactToAccountMap Map of Contact Id to Account
     */
    private void updateUniqueContactsWithNewPA(Map<Id, Account> contactToAccountMap) {
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for (Id contactId : contactToAccountMap.keySet()) {
            Account personAccount = contactToAccountMap.get(contactId);
            
            if (personAccount.Id != null) {
                Contact contactToUpdate = new Contact(
                    Id = contactId,
                    Person_Account__c = personAccount.Id,
                    Master_Contact__c = null
                );
                contactsToUpdate.add(contactToUpdate);
            }
        }
        
        if (!contactsToUpdate.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
            Database.SaveResult[] saveResults = Database.update(contactsToUpdate, false);
            logSaveErrors(saveResults, 'Contact Update with new Person Account');
            
            logInfo('updateUniqueContactsWithNewPA', 
                    'Updated ' + contactsToUpdate.size() + ' Unique contacts with new Person Accounts');
        }
    }
    
    /**
     * @description Processes remaining contacts on existing Person Accounts
     *              Re-runs master determination and updates all relationships
     *              Uses ERAPLoginController.determineMasterContact for master determination
     * @param remainingContactsByPA Map of Person Account ID to remaining contacts
     */
    private void processRemainingContactsOnExistingPA(Map<Id, List<Contact>> remainingContactsByPA) {
        if (remainingContactsByPA.isEmpty()) {
            return;
        }
        
        // Collect all remaining contact IDs using a single pass
        Set<Id> allRemainingContactIds = collectAllContactIds(remainingContactsByPA);
        Map<Id, Boolean> contactToPortalMap = queryPortalStatusForContacts(allRemainingContactIds);
        
        List<Contact> allContactsToUpdate = new List<Contact>();
        List<Account> personAccountsToUpdate = new List<Account>();
        Map<Id, Id> oldMasterToNewMasterMap = new Map<Id, Id>();
        
        for (Id personAccountId : remainingContactsByPA.keySet()) {
            List<Contact> remainingContacts = remainingContactsByPA.get(personAccountId);
            
            if (remainingContacts.isEmpty()) {
                continue;
            }
            
            // Find current master using Map lookup
            Contact currentMaster = findCurrentMaster(remainingContacts);
            
            if (remainingContacts.size() == 1) {
                Contact singleContact = remainingContacts[0];
                
                allContactsToUpdate.add(new Contact(
                    Id = singleContact.Id,
                    Contact_Match_Type__c = 'Unique',
                    Contact_Duplicate_Type__c = 'Master',
                    Master_Contact__c = null
                ));
                
                personAccountsToUpdate.add(new Account(
                    Id = personAccountId,
                    Master_Contact__pc = singleContact.Id
                ));
                
                logInfo('processRemainingContactsOnExistingPA', 
                        'Single contact ' + singleContact.Id + ' remaining in Person Account ' + personAccountId + 
                        ' - converted to Unique Master');
            } else {
                Map<Id, Boolean> contactToHoHMap = buildHoHMap(remainingContacts);
                
                Contact newMaster = ERAPLoginController.determineMasterContact(
                    remainingContacts, contactToHoHMap, contactToPortalMap);
                
                if (newMaster != null) {
                    if (currentMaster != null && currentMaster.Id != newMaster.Id) {
                        oldMasterToNewMasterMap.put(currentMaster.Id, newMaster.Id);
                        logInfo('processRemainingContactsOnExistingPA', 
                                'Master changed for Person Account ' + personAccountId + 
                                ' from ' + currentMaster.Id + ' to ' + newMaster.Id);
                    }
                    
                    addContactUpdatesForPA(remainingContacts, newMaster.Id, allContactsToUpdate);
                    
                    personAccountsToUpdate.add(new Account(
                        Id = personAccountId,
                        Master_Contact__pc = newMaster.Id
                    ));
                    
                    logInfo('processRemainingContactsOnExistingPA', 
                            'New master ' + newMaster.Id + ' determined for Person Account ' + personAccountId + 
                            ' with ' + remainingContacts.size() + ' remaining contacts');
                }
            }
        }
        
        if (!oldMasterToNewMasterMap.isEmpty()) {
            updateFuzzyContactsForMasterChanges(oldMasterToNewMasterMap, allContactsToUpdate);
        }
        
        if (!personAccountsToUpdate.isEmpty() && Schema.sObjectType.Account.isUpdateable()) {
            Database.SaveResult[] paResults = Database.update(personAccountsToUpdate, false);
            logSaveErrors(paResults, 'Person Account Master_Contact__c Update');
        }
        
        if (!allContactsToUpdate.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
            Map<Id, Contact> uniqueContactsMap = new Map<Id, Contact>();
            for (Contact con : allContactsToUpdate) {
                uniqueContactsMap.put(con.Id, con);
            }
            
            Database.SaveResult[] contactResults = Database.update(uniqueContactsMap.values(), false);
            logSaveErrors(contactResults, 'Contact Update for remaining contacts');
        }
    }
    
    /**
     * @description Builds HoH map from contacts for ERAPLoginController.determineMasterContact
     * @param contacts List of contacts
     * @return Map of Contact ID to Is_HOH__c value
     */
    private Map<Id, Boolean> buildHoHMap(List<Contact> contacts) {
        Map<Id, Boolean> hohMap = new Map<Id, Boolean>();
        for (Contact con : contacts) {
            hohMap.put(con.Id, con.Is_HOH__c == true);
        }
        return hohMap;
    }
    
    /**
     * @description Collects all contact IDs from the map values
     * @param contactsByPA Map of Person Account ID to contacts
     * @return Set of all contact IDs
     */
    private Set<Id> collectAllContactIds(Map<Id, List<Contact>> contactsByPA) {
        Set<Id> allContactIds = new Set<Id>();
        for (Id paId : contactsByPA.keySet()) {
            List<Contact> contacts = contactsByPA.get(paId);
            for (Contact con : contacts) {
                allContactIds.add(con.Id);
            }
        }
        return allContactIds;
    }
    
    /**
     * @description Finds the current master contact from a list
     * @param contacts List of contacts
     * @return The master contact or null
     */
    private Contact findCurrentMaster(List<Contact> contacts) {
        for (Contact con : contacts) {
            if (con.Contact_Duplicate_Type__c == 'Master') {
                return con;
            }
        }
        return null;
    }
    
    /**
     * @description Adds contact updates for a Person Account
     * @param contacts List of contacts to update
     * @param newMasterId The new master contact ID
     * @param allContactsToUpdate List to add updates to
     */
    private void addContactUpdatesForPA(List<Contact> contacts, Id newMasterId, List<Contact> allContactsToUpdate) {
        for (Contact con : contacts) {
            Boolean isMaster = (con.Id == newMasterId);
            allContactsToUpdate.add(new Contact(
                Id = con.Id,
                Contact_Duplicate_Type__c = isMaster ? 'Master' : 'Duplicate',
                Master_Contact__c = isMaster ? null : newMasterId
            ));
        }
    }
    
    /**
     * @description Updates fuzzy contacts that were pointing to old masters
     * @param oldMasterToNewMasterMap Map of old master ID to new master ID
     * @param allContactsToUpdate List to add contact updates to
     */
    private void updateFuzzyContactsForMasterChanges(Map<Id, Id> oldMasterToNewMasterMap, 
                                                      List<Contact> allContactsToUpdate) {
        Set<Id> oldMasterIds = oldMasterToNewMasterMap.keySet();
        
        Set<Id> contactsAlreadyInList = buildContactIdSet(allContactsToUpdate);
        
        List<Contact> fuzzyContacts = [
            SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
            FROM Contact 
            WHERE Master_Contact__c IN :oldMasterIds 
            AND Contact_Match_Type__c = 'Fuzzy'
            AND Contact_Duplicate_Type__c = 'Duplicate'
            AND Contact_Type__c IN ('Household', '', NULL)
            WITH SECURITY_ENFORCED 
            LIMIT 49999
        ];
        
        for (Contact fuzzyContact : fuzzyContacts) {
            Id newMasterId = oldMasterToNewMasterMap.get(fuzzyContact.Master_Contact__c);
            
            if (newMasterId != null && !contactsAlreadyInList.contains(fuzzyContact.Id)) {
                allContactsToUpdate.add(new Contact(
                    Id = fuzzyContact.Id,
                    Master_Contact__c = newMasterId
                ));
                contactsAlreadyInList.add(fuzzyContact.Id);
                
                logInfo('updateFuzzyContactsForMasterChanges', 
                        'Updated fuzzy contact ' + fuzzyContact.Id + ' to point to new master ' + newMasterId);
            }
        }
        
        for (Id oldMasterId : oldMasterIds) {
            Id newMasterId = oldMasterToNewMasterMap.get(oldMasterId);
            
            if (!contactsAlreadyInList.contains(oldMasterId)) {
                allContactsToUpdate.add(new Contact(
                    Id = oldMasterId,
                    Contact_Duplicate_Type__c = 'Duplicate',
                    Master_Contact__c = newMasterId
                ));
                contactsAlreadyInList.add(oldMasterId);
                
                logInfo('updateFuzzyContactsForMasterChanges', 
                        'Demoted old master ' + oldMasterId + ' to duplicate pointing to ' + newMasterId);
            }
        }
    }
    
    /**
     * @description Builds a Set of contact IDs from a list
     * @param contacts List of contacts
     * @return Set of contact IDs
     */
    private Set<Id> buildContactIdSet(List<Contact> contacts) {
        Set<Id> contactIds = new Set<Id>();
        for (Contact con : contacts) {
            contactIds.add(con.Id);
        }
        return contactIds;
    }
    
    /**
     * @description Queries portal status for contacts
     * @param contactIds Set of Contact IDs
     * @return Map of Contact ID to Boolean (has portal user)
     */
    private Map<Id, Boolean> queryPortalStatusForContacts(Set<Id> contactIds) {
        Map<Id, Boolean> contactToPortalMap = new Map<Id, Boolean>();
        
        if (contactIds.isEmpty()) {
            return contactToPortalMap;
        }
        
        for (Id contactId : contactIds) {
            contactToPortalMap.put(contactId, false);
        }
        
        try {
            List<User> portalUsers = [
                SELECT ContactId 
                FROM User 
                WHERE ContactId IN :contactIds 
                AND IsActive = true
                WITH USER_MODE 
                LIMIT 10000
            ];
            
            for (User u : portalUsers) {
                if (u.ContactId != null) {
                    contactToPortalMap.put(u.ContactId, true);
                }
            }
        } catch (Exception ex) {
            logError('queryPortalStatusForContacts', 'Error querying Users: ' + ex.getMessage());
        }
        
        return contactToPortalMap;
    }
    
    /**
     * @description Logs save errors from Database operations
     * @param saveResults Array of SaveResult
     * @param operation Description of the operation
     */
    private void logSaveErrors(Database.SaveResult[] saveResults, String operation) {
        for (Database.SaveResult sr : saveResults) {
            if (!sr.isSuccess()) {
                List<Database.Error> errors = sr.getErrors();
                String errorDetails = buildErrorDetails(errors, operation);
                if (String.isNotBlank(errorDetails)) {
                    logError('logSaveErrors', errorDetails);
                }
            }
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
    
    /**
     * @description Logs info messages using CreateLogMessage
     * @param methodName Name of the method
     * @param message Info message to log
     */
    private void logInfo(String methodName, String message) {
        CreateLogMessage.logMessageRecord(CLASS_NAME, methodName, message, 'INFO');
    }
}