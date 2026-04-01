/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchPopulateEligibleForRASign 
* @DESCRIPTION  :  This class updates EA_Eligible_For_RA_Sign__c to true if any household member has reasonable accommodation request.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/24/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
/* This class updates EA_Eligible_For_RA_Sign__c to true if any household member has reasonable accommodation request.     
*/
public with sharing class EA_BatchPopulateEligibleForRASign implements Database.Batchable<SObject>{
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // query to fetch Case Contact Junction records
        return Database.getQueryLocator([SELECT Id, EA_Contact__r.Is_HOH__c, EA_Signed_By__c, EA_Case__c,EA_Eligible_For_RA_Sign__c, EA_Contact__c 
                                         FROM EA_Case_Contact_Junction__c 
                                         WHERE EA_Eligible_For_RA_Sign__c = false  WITH SECURITY_ENFORCED]);
    }
    
    public void execute(Database.BatchableContext BC, List<EA_Case_Contact_Junction__c> cs) {
        Set<Id> nonHOHContactIds = new Set<Id>();
        Set<Id> hohContactIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        Set<Id> caseIds = new Set<Id>();
        
        Map<Id, Id> junctionMap = new Map<Id, Id>();
        Map<Id, Id> hohMap = new Map<Id, Id>();
        
        List<EA_Case_Contact_Junction__c> recordsToUpdate = new List<EA_Case_Contact_Junction__c>();
        Set<Id> processedIds = new Set<Id>(); // To track processed IDs
        
        for (EA_Case_Contact_Junction__c jun : cs) {
            contactIds.add(jun.EA_Contact__c);
            caseIds.add(jun.EA_Case__c);
            junctionMap.put(jun.Id, jun.EA_Contact__c);
            if (jun.EA_Contact__r.Is_HOH__c == true) {
                hohMap.put(jun.EA_Case__c, jun.EA_Contact__c);
            } 
        }
        
        List<Contact> contacts = [SELECT Id FROM Contact WHERE Case__c IN :caseIds];
        Set<Id> resultIds = (new Map<Id, Contact>(contacts)).keySet();
        
        List<PersonDisability__c> pd = [SELECT Id, HouseholdMember__c, HouseholdMember__r.Is_HOH__c, Case__c 
                                        FROM PersonDisability__c 
                                        WHERE HouseholdMember__c IN :contactIds OR HouseholdMember__c IN :resultIds];
        
        
        for (PersonDisability__c pds : pd) {
            if (pds.HouseholdMember__r.Is_HOH__c == false) {
                Id hohContactId = hohMap.get(pds.Case__c);
                for (Id key : junctionMap.keySet()) {
                    if(junctionMap.get(key) == pds.HouseholdMember__c && !processedIds.contains(key)){
                        EA_Case_Contact_Junction__c cc = new EA_Case_Contact_Junction__c(Id = key, EA_Eligible_For_RA_Sign__c = true);
                        recordsToUpdate.add(cc);
                        processedIds.add(key); // Mark this ID as processed
                    }
                    
                    if (junctionMap.get(key) == hohContactId && !processedIds.contains(key)) {
                        EA_Case_Contact_Junction__c ccj = new EA_Case_Contact_Junction__c(Id = key, EA_Eligible_For_RA_Sign__c = true);
                        recordsToUpdate.add(ccj);
                        processedIds.add(key); // Mark this ID as processed
                    }
                }
            } else {
                for (Id key : junctionMap.keySet()) {
                    if (junctionMap.get(key) == pds.HouseholdMember__c && !processedIds.contains(key)) {
                        EA_Case_Contact_Junction__c ccj = new EA_Case_Contact_Junction__c(Id = key, EA_Eligible_For_RA_Sign__c = true);
                        recordsToUpdate.add(ccj);
                        processedIds.add(key); // Mark this ID as processed
                    }
                }
            }
        }
        
        if (recordsToUpdate.size() > 0) {
            update recordsToUpdate;
        }
        
        
    }
    
    public void finish(Database.BatchableContext BC) {
        
    }
}