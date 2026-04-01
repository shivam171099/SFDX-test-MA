/**
 * @description Batch class to process contacts with Contact_Type = 'Owner'
 * Handles person account removal and duplicate processing based on master status
 * @author Ashwini
 * @date 2026-03-06
 */
public with sharing class OwnerContactProcessingBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    private Integer totalRecordsProcessed = 0;
    private Integer totalRecordsFailed = 0;
    private List<String> errorMessages = new List<String>();
    private String configQuery;
    private Integer batchSize;
    private String configName = 'OwnerContactProcessingBatch';
    
    
    /**
     * @description Start method to query contacts with Contact_Type = 'Owner'
     * @param bc BatchableContext
     * @return Database.QueryLocator
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<Batch_Job_Configuration__mdt> batchConfigList = [SELECT Id, Batch_Size__c, SOQL_Query__c FROM Batch_Job_Configuration__mdt WHERE DeveloperName =:configName];
        
        if(!batchConfigList.isEmpty()){
           Batch_Job_Configuration__mdt batchConfig = batchConfigList.get(0);
           configQuery = batchConfig.SOQL_Query__c;
           batchSize = Integer.valueOf(batchConfig.Batch_Size__c);
        }
        return Database.getQueryLocator(configQuery);
    }
    
    /**
     * @description Execute method to process each batch of Owner contacts
     * @param bc BatchableContext
     * @param contacts List of contacts to process
     */
    public void execute(Database.BatchableContext bc, List<Contact> contacts) {
        List<Contact> contactsToUpdate = new List<Contact>();
        Set<Id> accountIdsToDelete = new Set<Id>();
        Map<Id, Account> accountsToUpdateMap = new Map<Id, Account>();
        Set<Id> personAccountIds = new Set<Id>();
        Set<Id> processedPersonAccounts = new Set<Id>();
        
        try {
            // Collect all person account IDs from Owner contacts
            for (Contact con : contacts) {
                if (con.Person_Account__c != null) {
                    personAccountIds.add(con.Person_Account__c);
                }
            }
            
            // Get all contacts associated with these person accounts
            Map<Id, List<Contact>> personAccountToContactsMap = new Map<Id, List<Contact>>();
            if (!personAccountIds.isEmpty()) {
                List<Contact> allRelatedContacts = [SELECT Id, Name, Is_HoH__c,Contact_Type__c, Person_Account__c, 
                                                   Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate
                                                   FROM Contact 
                                                   WHERE Person_Account__c IN :personAccountIds
                                                   AND IsDeleted = false
                                                   WITH USER_MODE
                                                   LIMIT 49999];
                
                for (Contact con : allRelatedContacts) {
                    if (!personAccountToContactsMap.containsKey(con.Person_Account__c)) {
                        personAccountToContactsMap.put(con.Person_Account__c, new List<Contact>());
                    }
                    personAccountToContactsMap.get(con.Person_Account__c).add(con);
                }
            }
            
            // Process each Owner contact based on person account composition
            for (Contact ownerContact : contacts) {
                processOwnerContact(ownerContact, personAccountToContactsMap, contactsToUpdate, 
                                  accountIdsToDelete, accountsToUpdateMap, processedPersonAccounts);
            }
            
            // Convert sets/maps to lists for DML operations
            List<Account> accountsToDelete = new List<Account>();
            for (Id accountId : accountIdsToDelete) {
                accountsToDelete.add(new Account(Id = accountId));
            }
            
            List<Account> accountsToUpdate = accountsToUpdateMap.values();
            
            // Perform DML operations
            performDMLOperations(contactsToUpdate, accountsToDelete, accountsToUpdate);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in OwnerContactProcessingBatch.execute: ' + e.getMessage());
            errorMessages.add('Batch execution error: ' + e.getMessage());
            totalRecordsFailed += contacts.size();
        }
    }
    
    /**
     * @description Process individual Owner contact based on person account composition
     * @param ownerContact Owner contact to process
     * @param personAccountToContactsMap Map of person account to all its contacts
     * @param contactsToUpdate List to collect contacts for update
     * @param accountIdsToDelete Set to collect account IDs for deletion
     * @param accountsToUpdateMap Map to collect accounts for update
     * @param processedPersonAccounts Set to track processed person accounts
     */
    private void processOwnerContact(Contact ownerContact, 
                                   Map<Id, List<Contact>> personAccountToContactsMap,
                                   List<Contact> contactsToUpdate, 
                                   Set<Id> accountIdsToDelete,
                                   Map<Id, Account> accountsToUpdateMap,
                                   Set<Id> processedPersonAccounts) {
        
        if (ownerContact.Person_Account__c == null) {
            // No person account - just clear fields and continue to next contact
            clearOwnerContactFields(ownerContact, contactsToUpdate);
        } else {
            // Skip if this person account has already been processed
            if (processedPersonAccounts.contains(ownerContact.Person_Account__c)) {
                clearOwnerContactFields(ownerContact, contactsToUpdate);
                return;
            }
            
            List<Contact> allContactsForPA = personAccountToContactsMap.get(ownerContact.Person_Account__c);
            if (allContactsForPA == null || allContactsForPA.isEmpty()) {
                // No contacts found - delete person account and clear fields
                accountIdsToDelete.add(ownerContact.Person_Account__c);
                clearOwnerContactFields(ownerContact, contactsToUpdate);
            } else {
                // Process person account logic
                processPersonAccountLogic(ownerContact, allContactsForPA, contactsToUpdate, 
                                        accountIdsToDelete, accountsToUpdateMap, processedPersonAccounts);
            }
        }
    }
    
    /**
     * @description Process person account logic for contacts that have person accounts
     * @param ownerContact Owner contact to process
     * @param allContactsForPA All contacts associated with the person account
     * @param contactsToUpdate List to collect contacts for update
     * @param accountIdsToDelete Set to collect account IDs for deletion
     * @param accountsToUpdateMap Map to collect accounts for update
     * @param processedPersonAccounts Set to track processed person accounts
     */
    private void processPersonAccountLogic(Contact ownerContact,
                                         List<Contact> allContactsForPA,
                                         List<Contact> contactsToUpdate, 
                                         Set<Id> accountIdsToDelete,
                                         Map<Id, Account> accountsToUpdateMap,
                                         Set<Id> processedPersonAccounts) {
        
        // Mark this person account as processed
        processedPersonAccounts.add(ownerContact.Person_Account__c);
        
        // Analyze contact composition
        List<Contact> ownerContacts = new List<Contact>();
        List<Contact> nonOwnerContacts = new List<Contact>();
        
        for (Contact con : allContactsForPA) {
            if (con.Contact_Type__c != 'Household' && con.Contact_Type__c != '' && con.Contact_Type__c != NULL) {
                ownerContacts.add(con);
            } else {
                nonOwnerContacts.add(con);
            }
        }
        
        // Decision logic based on composition
        if (nonOwnerContacts.isEmpty()) {
            // All contacts are Owner - delete person account
            accountIdsToDelete.add(ownerContact.Person_Account__c);
            clearOwnerContactFields(ownerContact, contactsToUpdate);
            
        } else if (ownerContact.Contact_Duplicate_Type__c == 'Master') {
            // Owner is master but has non-Owner duplicates - re-determine master
            Contact newMaster = determineNewMaster(nonOwnerContacts);
            if (newMaster != null) {
                transferPersonAccountToNewMaster(ownerContact.Person_Account__c, newMaster, 
                                                nonOwnerContacts, contactsToUpdate, accountsToUpdateMap);
            }
            clearOwnerContactFields(ownerContact, contactsToUpdate);
            
        } else {
            // Owner is not master - still need to update non-Owner contacts
            // as they may be duplicates that need to become Master/Unique
            Contact newMaster = determineNewMaster(nonOwnerContacts);
            if (newMaster != null) {
                transferPersonAccountToNewMaster(ownerContact.Person_Account__c, newMaster, 
                                                nonOwnerContacts, contactsToUpdate, accountsToUpdateMap);
            }
            clearOwnerContactFields(ownerContact, contactsToUpdate);
        }
    }
    
    /**
     * @description Determine new master from non-Owner contacts
     * @param nonOwnerContacts List of non-Owner contacts
     * @return Contact New master contact
     */
    private Contact determineNewMaster(List<Contact> nonOwnerContacts) {
        if (nonOwnerContacts == null || nonOwnerContacts.isEmpty()) {
            return null;
        }
        
        // Get contact IDs for portal status query
        Set<Id> contactIds = new Set<Id>();
        for (Contact con : nonOwnerContacts) {
            contactIds.add(con.Id);
        }
        
        // Use ERAPLoginController methods to determine master
        Map<Id, Boolean> contactToPortalMap = ERAPLoginController.queryPortalStatusForContacts(contactIds);
        Contact masterContact = ERAPLoginController.determineMasterContact(nonOwnerContacts, new Map<Id, Boolean>(), contactToPortalMap);
        
        return masterContact;
    }
    
    /**
     * @description Transfer person account to new master and update all duplicates
     * @param personAccountId Person account ID to transfer
     * @param newMaster New master contact
     * @param allNonOwnerContacts All non-Owner contacts for this person account
     * @param contactsToUpdate List to collect contacts for update
     * @param accountsToUpdateMap Map to collect accounts for update
     */
    private void transferPersonAccountToNewMaster(Id personAccountId, 
                                                Contact newMaster,
                                                List<Contact> allNonOwnerContacts,
                                                List<Contact> contactsToUpdate,
                                                Map<Id, Account> accountsToUpdateMap) {
        try {
            // Collect person account for bulk update
            if (personAccountId != null) {
                Account personAccount = new Account();
                personAccount.Id = personAccountId;
                personAccount.Master_Contact__pc = newMaster.Id;
                accountsToUpdateMap.put(personAccountId, personAccount);
            }
            
            // Update all non-Owner contacts to point to new master
            if (allNonOwnerContacts.size() == 1) {
                // Only one contact left - set as Unique
                Contact uniqueContact = allNonOwnerContacts[0];
                uniqueContact.Master_Contact__c = null;
                uniqueContact.Contact_Duplicate_Type__c = 'Master';
                uniqueContact.Contact_Match_Type__c = 'Unique';
                contactsToUpdate.add(uniqueContact);
            } else {
                // Multiple contacts - set master/duplicate relationships
                for (Contact con : allNonOwnerContacts) {
                    if (con.Id != newMaster.Id) {
                        con.Master_Contact__c = newMaster.Id;
                        con.Contact_Duplicate_Type__c = 'Duplicate';
                        contactsToUpdate.add(con);
                    } else {
                        // Set new master properties
                        con.Master_Contact__c = null;
                        con.Contact_Duplicate_Type__c = 'Master';
                        contactsToUpdate.add(con);
                    }
                }
            }
            
        } catch (Exception e) {
            String errorMsg = 'Error transferring person account to new master: ' + e.getMessage();
            System.debug(LoggingLevel.ERROR, errorMsg);
            errorMessages.add(errorMsg);
        }
    }
    
    /**
     * @description Clear fields from owner contact (overloaded method for simple clearing)
     * @param ownerContact Owner contact to clear
     * @param contactsToUpdate List to collect contacts for update
     */
    private void clearOwnerContactFields(Contact ownerContact, 
                                       List<Contact> contactsToUpdate) {
        ownerContact.Person_Account__c = null;
        ownerContact.Contact_Match_Type__c = null;
        ownerContact.Contact_Duplicate_Type__c = null;
        ownerContact.Master_Contact__c = null;
        contactsToUpdate.add(ownerContact);
    }
    
    /**
     * @description Perform DML operations
     * @param contactsToUpdate List of contacts to update
     * @param accountsToDelete List of accounts to delete
     * @param accountsToUpdate List of accounts to update
     */
    private void performDMLOperations(List<Contact> contactsToUpdate, List<Account> accountsToDelete, List<Account> accountsToUpdate) {
        // Update contacts
        if (!contactsToUpdate.isEmpty()) {
            Database.SaveResult[] contactResults = Database.update(contactsToUpdate, false);
            processResults(contactResults, 'Contact Update');
        }
        
        // Update person accounts
        if (!accountsToUpdate.isEmpty()) {
            Database.SaveResult[] accountUpdateResults = Database.update(accountsToUpdate, false);
            processResults(accountUpdateResults, 'Account Update');
        }
        
        // Delete person accounts
        if (!accountsToDelete.isEmpty()) {
            Database.DeleteResult[] accountResults = Database.delete(accountsToDelete, false);
            processDeleteResults(accountResults, 'Account Delete');
        }
    }
    
    /**
     * @description Process save results
     * @param results Database save results
     * @param operation Operation name for logging
     */
    private void processResults(Database.SaveResult[] results, String operation) {
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                totalRecordsProcessed++;
            } else {
                totalRecordsFailed++;
                for (Database.Error err : sr.getErrors()) {
                    String errorMsg = operation + ' Error: ' + err.getStatusCode() + ' - ' + err.getMessage();
                    System.debug(LoggingLevel.ERROR, errorMsg);
                    errorMessages.add(errorMsg);
                }
            }
        }
    }
    
    /**
     * @description Process delete results
     * @param results Database delete results
     * @param operation Operation name for logging
     */
    private void processDeleteResults(Database.DeleteResult[] results, String operation) {
        for (Database.DeleteResult dr : results) {
            if (dr.isSuccess()) {
                totalRecordsProcessed++;
            } else {
                totalRecordsFailed++;
                for (Database.Error err : dr.getErrors()) {
                    String errorMsg = operation + ' Error: ' + err.getStatusCode() + ' - ' + err.getMessage();
                    System.debug(LoggingLevel.ERROR, errorMsg);
                    errorMessages.add(errorMsg);
                }
            }
        }
    }
    
    /**
     * @description Finish method to log final statistics
     * @param bc BatchableContext
     */
    public void finish(Database.BatchableContext bc) {
        System.debug(LoggingLevel.INFO, 'OwnerContactProcessingBatch completed.');
        System.debug(LoggingLevel.INFO, 'Records processed successfully: ' + totalRecordsProcessed);
        System.debug(LoggingLevel.INFO, 'Records failed: ' + totalRecordsFailed);
        
        if (!errorMessages.isEmpty()) {
            System.debug(LoggingLevel.ERROR, 'Error messages: ' + String.join(errorMessages, '; '));
        }
    }
    
}