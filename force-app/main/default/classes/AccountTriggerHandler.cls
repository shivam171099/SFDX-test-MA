/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  AccountTriggerHandler 
* @DESCRIPTION  :  This is hepler class for ERAPAccountTrigger. When duplicates person accounts are merged into single then re-determine master from all the contacts
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  19/02/2026 (DD/MM/YYYY)
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
* Ashwini Shirali             12/03/2026                  Added fuzzy contact master re-assignment after merge, Added EA_ETO field sync from Person Account to Contacts after merge               
--------------
*/
public with sharing class AccountTriggerHandler {
    
    /**
     * @description Helper method invoked from ERAPAccountTrigger
     * @param allPersonAccounts List of person accounts that were merged
     */
    public static void determineNewMasterAfterMerge(List<Account> allPersonAccounts) {
        Set<Id> masterAccountIds = extractMasterAccountIds(allPersonAccounts);
        
        if (masterAccountIds.isEmpty()) {
            return;
        }
        
        List<Contact> relatedContacts = queryRelatedContacts(masterAccountIds);
        Map<Id, List<Contact>> personAccountToContactMap = groupContactsByPersonAccount(relatedContacts);
        
        processMasterContactDetermination(personAccountToContactMap);
    }
    
    /**
     * @description Extracts master account IDs from merged person accounts
     * @param allPersonAccounts List of person accounts
     * @return Set of master account IDs
     */
    public static Set<Id> extractMasterAccountIds(List<Account> allPersonAccounts) {
        Set<Id> accountIds = new Set<Id>();
        
        for (Account acc : allPersonAccounts) {
            if (acc.MasterRecordId != null && acc.IsPersonAccount) {
                accountIds.add(acc.MasterRecordId);
            }
        }
        
        return accountIds;
    }
    
    /**
     * @description Queries related contacts for the master accounts
     * @param masterAccountIds Set of master account IDs
     * @return List of related contacts
     */
    public static List<Contact> queryRelatedContacts(Set<Id> masterAccountIds) {
        return [
            SELECT Id, Name, AccountId, Person_Account__c, Contact_Duplicate_Type__c, 
                   FirstName, LastName, Email, Phone, Birthdate, SSN__c, Master_Contact__c,
                   CreatedDate, Is_HOH__c, Contact_Match_Type__c
            FROM Contact 
            WHERE Person_Account__c IN :masterAccountIds
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ];
    }
    
    /**
     * @description Groups contacts by their person account
     * @param relatedContacts List of contacts to group
     * @return Map of person account ID to list of contacts
     */
    public static Map<Id, List<Contact>> groupContactsByPersonAccount(List<Contact> relatedContacts) {
        Map<Id, List<Contact>> personAccountToContactMap = new Map<Id, List<Contact>>();
        
        for (Contact con : relatedContacts) {
            if (!personAccountToContactMap.containsKey(con.Person_Account__c)) {
                personAccountToContactMap.put(con.Person_Account__c, new List<Contact>());
            }
            personAccountToContactMap.get(con.Person_Account__c).add(con);
        }
        
        return personAccountToContactMap;
    }
    
    /**
     * @description Processes master contact determination for each person account
     * @param personAccountToContactMap Map of person account to contacts
     */
    public static void processMasterContactDetermination(Map<Id, List<Contact>> personAccountToContactMap) {
        List<Contact> contactsToUpdate = new List<Contact>();
        List<Account> accountsToUpdate = new List<Account>();
        
        // Query portal status for ALL contacts upfront to avoid SOQL in loops
        Set<Id> allContactIds = extractAllContactIds(personAccountToContactMap);
        Map<Id, Boolean> allContactToPortalMap = ERAPLoginController.queryPortalStatusForContacts(allContactIds);
        
        // Step 1: Collect old master contact IDs BEFORE determining new masters
        Set<Id> oldMasterContactIds = collectOldMasterContactIds(personAccountToContactMap);
        
        // Step 2: Map to track old master to new master relationship
        Map<Id, Id> oldToNewMasterMap = new Map<Id, Id>();
        
        for (Id personAccountId : personAccountToContactMap.keySet()) {
            List<Contact> duplicateContacts = personAccountToContactMap.get(personAccountId);
            
            if (duplicateContacts.isEmpty()) {
                continue;
            }
            
            Contact masterContact = determineMasterForGroup(duplicateContacts, allContactToPortalMap);
            
            if (masterContact != null) {
                // Build old-to-new master mapping for fuzzy contact updates
                buildOldToNewMasterMapping(duplicateContacts, masterContact, oldToNewMasterMap);
                
                prepareContactUpdates(duplicateContacts, masterContact, contactsToUpdate);
                prepareAccountUpdate(personAccountId, masterContact, accountsToUpdate);
            }
        }
        
        // Step 3: Query and update fuzzy contacts pointing to old masters
        if (!oldMasterContactIds.isEmpty()) {
            List<Contact> fuzzyContacts = queryFuzzyContactsForOldMasters(oldMasterContactIds);
            prepareFuzzyContactUpdates(fuzzyContacts, oldToNewMasterMap, contactsToUpdate);
        }
        
        performBulkUpdates(contactsToUpdate, accountsToUpdate);
        
        // Step 4: Sync EA_ETO fields from Person Account to all related Contacts
        if (!allContactIds.isEmpty()) {
            ERAPLoginController.syncPAFieldsToContactsAsync(allContactIds);
        }
    }
    
    /**
     * @description Extracts all contact IDs from the person account to contact map
     * @param personAccountToContactMap Map of person account to contacts
     * @return Set of all contact IDs
     */
    public static Set<Id> extractAllContactIds(Map<Id, List<Contact>> personAccountToContactMap) {
        Set<Id> allContactIds = new Set<Id>();
        List<Contact> allContacts = new List<Contact>();
        
        for (List<Contact> contactList : personAccountToContactMap.values()) {
            allContacts.addAll(contactList);
        }
        
        for (Contact con : allContacts) {
            allContactIds.add(con.Id);
        }
        
        return allContactIds;
    }
    
    /**
     * @description Determines master contact for a group of contacts using pre-queried portal map
     * @param duplicateContacts List of contacts in the group
     * @param contactToPortalMap Pre-queried portal status map for all contacts
     * @return Master contact
     */
    public static Contact determineMasterForGroup(List<Contact> duplicateContacts, Map<Id, Boolean> contactToPortalMap) {
        Contact masterContact = ERAPLoginController.determineMasterContact(duplicateContacts, new Map<Id, Boolean>(), contactToPortalMap);
        return masterContact;
    }
    
    
    /**
     * @description Prepares contact updates for master/duplicate assignment
     * @param duplicateContacts List of contacts to update
     * @param masterContact The determined master contact
     * @param contactsToUpdate List to add contact updates to
     */
    public static void prepareContactUpdates(List<Contact> duplicateContacts, Contact masterContact, List<Contact> contactsToUpdate) {
        // Only update Contact_Match_Type__c if there are multiple contacts for the same person account
        Boolean hasMultipleContacts = duplicateContacts.size() > 1;
        
        for (Contact con : duplicateContacts) {
            Contact contactToUpdate = new Contact(
                Id = con.Id,
                Master_Contact__c = (con.Id == masterContact.Id) ? null : masterContact.Id,
                Contact_Duplicate_Type__c = (con.Id == masterContact.Id) ? 'Master' : 'Duplicate'
            );
            
            // Only set Contact_Match_Type__c to 'Exact' if there are multiple contacts
            if (hasMultipleContacts) {
                contactToUpdate.Contact_Match_Type__c = 'Exact';
            }
            
            contactsToUpdate.add(contactToUpdate);
        }
    }
    
    /**
     * @description Prepares account update with new master contact reference
     * @param personAccountId ID of person account to update
     * @param masterContact The determined master contact
     * @param accountsToUpdate List to add account update to
     */
    public static void prepareAccountUpdate(Id personAccountId, Contact masterContact, List<Account> accountsToUpdate) {
        Account accountToUpdate = new Account(
            Id = personAccountId,
            Master_Contact__pc = masterContact.Id
        );
        accountsToUpdate.add(accountToUpdate);
    }
    
    /**
     * @description Performs bulk updates for contacts and accounts
     * @param contactsToUpdate List of contacts to update
     * @param accountsToUpdate List of accounts to update
     */
    public static void performBulkUpdates(List<Contact> contactsToUpdate, List<Account> accountsToUpdate) {
        updateContacts(contactsToUpdate);
        updateAccounts(accountsToUpdate);
    }
    
    /**
     * @description Updates contacts with error handling
     * @param contactsToUpdate List of contacts to update
     */
    public static void updateContacts(List<Contact> contactsToUpdate) {
        if (contactsToUpdate.isEmpty()) {
            return;
        }
        
        try {
            if(Schema.sObjectType.Contact.isUpdateable()){
               Database.SaveResult[] contactResults = Database.update(contactsToUpdate, false);
               logUpdateErrors(contactResults, 'Contact');
            }
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR,'Error updating contacts: ' + ex.getMessage());
        }
    }
    
    /**
     * @description Updates accounts with error handling, using queueable for merge operation context
     * @param accountsToUpdate List of accounts to update
     */
    public static void updateAccounts(List<Account> accountsToUpdate) {
        if (accountsToUpdate.isEmpty()) {
            return;
        }
        
        // Use queueable to handle account updates outside of merge transaction context
        System.enqueueJob(new AccountUpdateQueueable(accountsToUpdate));
    }
    
    /**
     * @description Logs update errors for debugging
     * @param results Database save results
     * @param objectType Type of object being updated
     */
    public static void logUpdateErrors(Database.SaveResult[] results, String objectType) {
        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    System.debug(LoggingLevel.ERROR,objectType + ' update error: ' + err.getMessage());
                }
            }
        }
    }
    
    /**
     * @description Collects current master contact IDs from all person account groups
     * @param personAccountToContactMap Map of person account to contacts
     * @return Set of old master contact IDs
     */
    public static Set<Id> collectOldMasterContactIds(Map<Id, List<Contact>> personAccountToContactMap) {
        Set<Id> oldMasterIds = new Set<Id>();
        List<Contact> allContacts = new List<Contact>();
        
        for (List<Contact> contactList : personAccountToContactMap.values()) {
            allContacts.addAll(contactList);
        }
        
        for (Contact con : allContacts) {
            if (con.Contact_Duplicate_Type__c == 'Master') {
                oldMasterIds.add(con.Id);
            }
        }
        
        return oldMasterIds;
    }
    
    /**
     * @description Builds mapping from old master contact IDs to new master contact ID
     * @param duplicateContacts List of contacts in the group
     * @param newMasterContact The newly determined master contact
     * @param oldToNewMasterMap Map to populate with old-to-new master mappings
     */
    public static void buildOldToNewMasterMapping(List<Contact> duplicateContacts, Contact newMasterContact, Map<Id, Id> oldToNewMasterMap) {
        for (Contact con : duplicateContacts) {
            if (con.Contact_Duplicate_Type__c == 'Master' && con.Id != newMasterContact.Id) {
                oldToNewMasterMap.put(con.Id, newMasterContact.Id);
            }
        }
        
        oldToNewMasterMap.put(newMasterContact.Id, newMasterContact.Id);
    }
    
    /**
     * @description Queries fuzzy contacts that have Master_Contact__c pointing to old masters
     * @param oldMasterContactIds Set of old master contact IDs
     * @return List of fuzzy contacts to update
     */
    public static List<Contact> queryFuzzyContactsForOldMasters(Set<Id> oldMasterContactIds) {
        return [
            SELECT Id, Master_Contact__c
            FROM Contact
            WHERE Contact_Match_Type__c = 'Fuzzy'
            AND Master_Contact__c IN :oldMasterContactIds
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ];
    }
    
    /**
     * @description Prepares fuzzy contact updates to point to new masters
     * @param fuzzyContacts List of fuzzy contacts to update
     * @param oldToNewMasterMap Map of old master ID to new master ID
     * @param contactsToUpdate List to add contact updates to
     */
    public static void prepareFuzzyContactUpdates(List<Contact> fuzzyContacts, Map<Id, Id> oldToNewMasterMap, List<Contact> contactsToUpdate) {
        for (Contact fuzzyContact : fuzzyContacts) {
            Id oldMasterId = fuzzyContact.Master_Contact__c;
            Id newMasterId = oldToNewMasterMap.get(oldMasterId);
            
            if (newMasterId != null && newMasterId != oldMasterId) {
                Contact contactToUpdate = new Contact(
                    Id = fuzzyContact.Id,
                    Master_Contact__c = newMasterId
                );
                contactsToUpdate.add(contactToUpdate);
            }
        }
    }
    
    /**
     * @description Queueable class to handle account updates outside of merge transaction context
     */
    public class AccountUpdateQueueable implements Queueable {
        private List<Account> accountsToUpdate;
        
        public AccountUpdateQueueable(List<Account> accounts) {
            this.accountsToUpdate = accounts;
        }
        
        public void execute(QueueableContext context) {
            if (accountsToUpdate == null || accountsToUpdate.isEmpty()) {
                return;
            }
            
            try {
                if(Schema.sObjectType.Account.isUpdateable()){
                Database.SaveResult[] accountResults = Database.update(accountsToUpdate, false);
                logUpdateErrors(accountResults, 'Account');
                }
            } catch (Exception ex) {
                System.debug(LoggingLevel.ERROR,'Error updating accounts in queueable: ' + ex.getMessage());
            }
        }
    }
}