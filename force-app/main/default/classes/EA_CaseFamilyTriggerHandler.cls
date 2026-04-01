/*
*********************************************************
Apex Class Name    : EA_CaseFamilyTriggerHandler
Created Date       : February 13, 2026
@description       : This class handles Case_Family__c trigger business rules
@author            : Ashwini
Modification Log:
Ver   Date         Author                               Modification
1.0   02-13-2026   Ashwini                    Initial Version - Call fetchDulplicateContacts when Case_Family__c created with non-draft Case
*********************************************************
*/
public with sharing class EA_CaseFamilyTriggerHandler {

    /*
    *********************************************************
    @Method Name    : run
    @author         : Ashwini
    @description    : Main trigger handler method that routes to appropriate context methods
    @param          : None
    @return         : void
    ********************************************************
    */
    public void run() {
        if (Trigger.isAfter && Trigger.isInsert) {
            handleAfterInsert(Trigger.new);
        }
    }

    /*
    *********************************************************
    @Method Name    : handleAfterInsert
    @author         : Ashwini
    @description    : Handles after insert operations for Case_Family__c records
                      Calls fetchDulplicateContacts when Case_Family__c is created with associated Case not in Draft status
    @param          : List<Case_Family__c> newCaseFamilyRecords
    @return         : void
    ********************************************************
    */
    private static void handleAfterInsert(List<Case_Family__c> newCaseFamilyRecords) {
        try {
            Set<Id> caseIds = collectCaseIds(newCaseFamilyRecords);
            if (caseIds.isEmpty()) {
                return;
            }

            Map<Id, Case> caseMap = queryCaseStatuses(caseIds);
            Set<Id> contactIds = collectValidContactIds(newCaseFamilyRecords, caseMap);
            
            if (contactIds.isEmpty()) {
                return;
            }

            List<Contact> contactsToProcess = queryContactsForProcessing(contactIds);
            processContactsForDuplicateDetection(contactsToProcess);

        } catch (Exception ex) {
            handleException(ex, 'handleAfterInsert');
        }
    }

    /*
    *********************************************************
    @Method Name    : collectCaseIds
    @author         : Ashwini
    @description    : Collects Case IDs from Case_Family__c records
    @param          : List<Case_Family__c> caseFamilyRecords
    @return         : Set<Id> - Set of Case IDs
    ********************************************************
    */
    private static Set<Id> collectCaseIds(List<Case_Family__c> caseFamilyRecords) {
        Set<Id> caseIds = new Set<Id>();
        for (Case_Family__c cf : caseFamilyRecords) {
            if (cf.Case__c != null) {
                caseIds.add(cf.Case__c);
            }
        }
        return caseIds;
    }

    /*
    *********************************************************
    @Method Name    : queryCaseStatuses
    @author         : Ashwini
    @description    : Queries Case records to get their status
    @param          : Set<Id> caseIds
    @return         : Map<Id, Case> - Map of Case IDs to Case records
    ********************************************************
    */
    private static Map<Id, Case> queryCaseStatuses(Set<Id> caseIds) {
        return new Map<Id, Case>([
            SELECT Id, Status 
            FROM Case 
            WHERE Id IN :caseIds 
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ]);
    }

    /*
    *********************************************************
    @Method Name    : collectValidContactIds
    @author         : Ashwini
    @description    : Collects Contact IDs from Case_Family__c records where associated Case is not Draft
    @param          : List<Case_Family__c> caseFamilyRecords, Map<Id, Case> caseMap
    @return         : Set<Id> - Set of valid Contact IDs
    ********************************************************
    */
    private static Set<Id> collectValidContactIds(List<Case_Family__c> caseFamilyRecords, Map<Id, Case> caseMap) {
        Set<Id> contactIds = new Set<Id>();

        for (Case_Family__c cf : caseFamilyRecords) {
            if (isValidCaseFamilyRecord(cf, caseMap)) {
                contactIds.add(cf.Contact__c);
            } 
        }

        return contactIds;
    }

    /*
    *********************************************************
    @Method Name    : isValidCaseFamilyRecord
    @author         : Ashwini
    @description    : Checks if Case_Family__c record is valid for processing
    @param          : Case_Family__c cf, Map<Id, Case> caseMap
    @return         : Boolean - True if valid for processing
    ********************************************************
    */
    private static Boolean isValidCaseFamilyRecord(Case_Family__c cf, Map<Id, Case> caseMap) {
        if (cf.Case__c == null || cf.Contact__c == null) {
            return false;
        }

        Case associatedCase = caseMap.get(cf.Case__c);
        return associatedCase != null && associatedCase.Status != 'Draft';
    }

    /*
    *********************************************************
    @Method Name    : queryContactsForProcessing
    @author         : Ashwini
    @description    : Queries Contact records with required fields for duplicate processing
    @param          : Set<Id> contactIds
    @return         : List<Contact> - List of contacts to process
    ********************************************************
    */
    private static List<Contact> queryContactsForProcessing(Set<Id> contactIds) {
        return [
            SELECT Id, FirstName, LastName, Name, SSN__c, Birth_Date__c, 
                   Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c,
                   Person_Account__c, CreatedDate, Is_HOH__c, Case__c,Contact_Type__c,IsPersonAccount
            FROM Contact 
            WHERE Id IN :contactIds
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ];
    }

    /*
    *********************************************************
    @Method Name    : processContactsForDuplicateDetection
    @author         : Ashwini
    @description    : Processes contacts for duplicate detection
    @param          : List<Contact> contactsToProcess
    @return         : void
    ********************************************************
    */
    private static void processContactsForDuplicateDetection(List<Contact> contactsToProcess) {
        if (contactsToProcess.isEmpty()) {
            return;
        }
        ERAPLoginController.fetchDulplicateContacts(contactsToProcess, null);
    }

    /*
    *********************************************************
    @Method Name    : handleException
    @author         : Ashwini
    @description    : Handles exceptions and logs errors
    @param          : Exception ex, String methodName
    @return         : void
    ********************************************************
    */
    private static void handleException(Exception ex, String methodName) {
        CreateLogMessage.logMessageRecord('EA_CaseFamilyTriggerHandler', methodName, 
            ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
    }
}