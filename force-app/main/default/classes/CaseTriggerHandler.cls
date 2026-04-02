/*
*********************************************************
Apex Class Name    : CaseTriggerHandler
Created Date       : May 12, 2023
@description       : This is class is used to build Case Trigger business rules
@author            : Eduardo Marques
Modification Log:
Ver   Date         Author                               Modification
1.0   05-12-2023   Sriramreddy Mettu                      Initial Version
1.1   02-03-2026   Ashwini                              Added fetchDuplicateContactsOnStatusChange method
1.2   03-04-2026   Mahesh                               Added sendVendorCommitmentEmail method for DHC-5296
*********************************************************
*/
public with sharing class CaseTriggerHandler {

           /*
    *********************************************************
    @Method Name    : checkChangeOwner
    @author         : Eduardo Marques
    @description    : Throw error if user is not allowed to change the owner
    @param          : Map<Id,Case> mapCaseOld, Map<Id,Case> mapCaseNew
    @return         : 
    ********************************************************
    */
   public static void checkChangeOwner(Map<Id,Case> mapCaseOld, Map<Id,Case> mapCaseNew){
        if(mapCaseNew.size() > 1){
            if(!isAllowToChangeOwnerListView()){
                for(Case varNewCase : mapCaseNew.values()){
                    if(varNewCase.OwnerId != mapCaseOld.get(varNewCase.Id).Id && (varNewCase.ID_me_Verification__c == mapCaseOld.get(varNewCase.Id).ID_me_Verification__c)){
                        varNewCase.addError(Label.ChangeOwnerButtonStop);
                    }
                }
            }
        }
   }

       /*
    *********************************************************
    @Method Name    : isAllowToChangeOwnerListView
    @author         : Eduardo Marques
    @description    : check if user is allow to change list view
    @param          :
    @return         : Boolean
    ********************************************************
    */
   private static Boolean isAllowToChangeOwnerListView(){
    
       set<id> setProfileIds = new set<id>();
      
       for(Profile profilesPermitted: [SELECT Id FROM Profile WHERE Name IN ('System Administrator', 'Integration Job','Integration Job Pallium') WITH SECURITY_ENFORCED LIMIT 10])
       {
           setProfileIds.add(profilesPermitted.Id);
       }     
       
        
        List<PermissionSetAssignment> lstPermissionsetCuerrentUser = [SELECT PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId =:UserInfo.getUserId() AND PermissionSet.Name IN ('Business_Administrator', 'Supervisor') WITH SECURITY_ENFORCED LIMIT 50000];
        
       //added {} as part of Review Now fix
       if(FeatureManagement.checkPermission('Accounting_Seed_Custom_Permission')){
           return true;
       }
       
        //profile check
        if(setProfileIds.contains(UserInfo.getProfileId())){
            return true;
        }
        // permissionset check
        if(lstPermissionsetCuerrentUser != null  && lstPermissionsetCuerrentUser.size() > 0){
            return true;
        }
        return false;
   }

   /*
    *********************************************************
    @Method Name    : fetchDuplicateContactsOnStatusChange
    @author         : Ashwini
    @description    : Fetches duplicate contacts when case is updated from Draft status to any other status
    @param          : Map<Id,Case> mapCaseOld, Map<Id,Case> mapCaseNew
    @return         : void
    ********************************************************
    */
    
   public static void fetchDuplicateContactsOnStatusChange(Map<Id,Case> mapCaseOld, Map<Id,Case> mapCaseNew){
        try {
            // Collect cases that changed from Draft to any other status
            List<Case> casesChangedFromDraft = new List<Case>();
            
            for(Case newCase : mapCaseNew.values()){
                Case oldCase = mapCaseOld.get(newCase.Id);
                if(oldCase != null && oldCase.Status == 'Draft' && newCase.Status != 'Draft'){
                    casesChangedFromDraft.add(newCase);
                }
            }
            
            if(casesChangedFromDraft.isEmpty()){
                return;
            }
            
            // Collect all case IDs for querying related contacts
            Set<Id> caseIds = new Set<Id>();
            for(Case c : casesChangedFromDraft){
                caseIds.add(c.Id);
            }
            
            // Collect all contacts to process
            List<Contact> contactsToProcess = new List<Contact>();
            
            // Step 1: Get Case Family contacts
            List<Case_Family__c> caseFamilyRecords = [
                SELECT Id, Case__c, Contact__c 
                FROM Case_Family__c 
                WHERE Case__c IN :caseIds 
                AND Contact__c != null
                WITH SECURITY_ENFORCED
                LIMIT 49999
            ];
            
            Set<Id> contactIds = new Set<Id>();
            for(Case_Family__c cf : caseFamilyRecords){
                contactIds.add(cf.Contact__c);
            }
            
            // Step 2: Get Renters Contact and Landlord Contact from triggering cases
            for(Case triggeringCase : casesChangedFromDraft){
                if(String.isNotBlank(triggeringCase.Renters_Contact__c)){
                    contactIds.add(triggeringCase.Renters_Contact__c);
                }
                if(String.isNotBlank(triggeringCase.Landlord_Contact__c)){
                    contactIds.add(triggeringCase.Landlord_Contact__c);
                }
            }
            
            // Step 3: Get household members (contacts associated with cases)
            List<Contact> householdMembers = [
                SELECT Id, Case__c 
                FROM Contact 
                WHERE Case__c IN :caseIds
                WITH SECURITY_ENFORCED
                LIMIT 49999
            ];
            
            for(Contact hm : householdMembers){
                contactIds.add(hm.Id);
            }
            
            // Query all collected contacts with required fields for duplicate processing
            if(!contactIds.isEmpty()){
                contactsToProcess = [
                    SELECT Id, FirstName, LastName, Name, SSN__c, Birth_Date__c, 
                           Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c,
                           Person_Account__c, CreatedDate, Is_HOH__c, Case__c,Contact_Type__c,IsPersonAccount
                    FROM Contact 
                    WHERE Id IN :contactIds
                    WITH SECURITY_ENFORCED
                    LIMIT 49999
                ];
                
                // Filter out contacts that have associated Draft cases before processing
                // Note: ERAPLoginController.fetchDulplicateContacts already includes filterContactsWithDraftCases logic
                // which now includes Landlord_Contact__c filtering, so contacts with Draft cases will be automatically filtered
                // IMPORTANT: Pass the new case status as third parameter to skip draft filtering when case is no longer in Draft
                if(!contactsToProcess.isEmpty()){
                    // Get the new status from the first case that changed from Draft
                    // All cases in this batch changed from Draft to a non-Draft status
                    String newCaseStatus = casesChangedFromDraft[0].Status;
                    ERAPLoginController.fetchDulplicateContacts(contactsToProcess, null, newCaseStatus);
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('CaseTriggerHandler', 'fetchDuplicateContactsOnStatusChange', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
   }

   /*
    *********************************************************
    @Method Name    : sendVendorCommitmentEmail
    @author         : Mahesh
    @description    : Sends Vendor Commitment emails to providers when Case status 
                      changes to 'Submitted for Payment'. Called from Flow with 
                      Case ID. Queries Payments directly by Case ID.
    @param          : List<Id> caseIds - List of Case record IDs from Flow
    @return         : void
    ********************************************************
    */
    @InvocableMethod(label='Send Vendor Commitment Email' 
                     description='Sends commitment email to providers for payments when case is submitted for payment')
    public static void sendVendorCommitmentEmail(List<Id> caseIds) {
        if (caseIds == null || caseIds.isEmpty()) {
            return;
        }
        
        try {
            // Query payments with provider and case details including HOH Contact
            // Filter by: Case ID, Provider exists, Provider Type is UTILITIES/MOVING/FURNITURE
            // Filter by: Status__c is 'Verified By Worker' or 'Submitted for Payment'
            // Note: Email__c filter moved to Apex code as it's an encrypted/non-filterable field
            List<Payment__c> payments = [
                SELECT Id, Account_Number__c, Payment_Amount__c, Status__c,
                       Paid_To_Utility__c, 
                       Paid_To_Utility__r.Email__c,
                       Paid_To_Utility__r.Additional_Email1__c,
                       Paid_To_Utility__r.Provider_name__c,
                       Paid_To_Utility__r.Provider_Type__c,
                       Case__c,
                       Case__r.Tenant_Name__c,
                       Case__r.ContactId,
                       Case__r.Renters_Contact__c
                FROM Payment__c
                WHERE Case__c IN :caseIds
                AND Paid_To_Utility__c != null
                AND Paid_To_Utility__r.Provider_Type__c INCLUDES ('UTILITIES', 'MOVING', 'FURNITURE')
                AND Status__c IN ('Verified By Worker', 'Submitted for Payment')
                WITH SECURITY_ENFORCED
                LIMIT 49999
            ];
            
            // Filter payments with valid provider email (Email__c cannot be filtered in SOQL)
            List<Payment__c> paymentsWithEmail = new List<Payment__c>();
            for (Payment__c payment : payments) {
                if (String.isNotBlank(payment.Paid_To_Utility__r.Email__c)) {
                    paymentsWithEmail.add(payment);
                }
            }
            
            if (paymentsWithEmail.isEmpty()) {
                return;
            }
            
            // Get Email Template (folder is Public - all users have access)
            List<EmailTemplate> templates = [
                SELECT Id 
                FROM EmailTemplate 
                WHERE DeveloperName = 'Vendor_Commitment_Notice' 
                AND IsActive = true
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
            
            if (templates.isEmpty()) {
                CreateLogMessage.logMessageRecord('CaseTriggerHandler', 'sendVendorCommitmentEmail', 
                    'Email template Vendor_Commitment_Notice not found or inactive', 'ERROR');
                return;
            }
            
            // Get OrgWideEmailAddress using existing label
            List<OrgWideEmailAddress> oweaList = [
                SELECT Id 
                FROM OrgWideEmailAddress 
                WHERE Address = :Label.EA_OrgWideEmailAddress 
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
            
            if (oweaList.isEmpty()) {
                CreateLogMessage.logMessageRecord('CaseTriggerHandler', 'sendVendorCommitmentEmail', 
                    'OrgWideEmailAddress not found for: ' + Label.EA_OrgWideEmailAddress, 'ERROR');
                return;
            }
            
            // Determine target object ID for template rendering from Case relationship
            // Use HOH Contact (Renters_Contact__c) or fallback to Case ContactId
            Id targetObjectId = null;
            if (!paymentsWithEmail.isEmpty()) {
                if (paymentsWithEmail[0].Case__r.Renters_Contact__c != null) {
                    targetObjectId = paymentsWithEmail[0].Case__r.Renters_Contact__c;
                } else if (paymentsWithEmail[0].Case__r.ContactId != null) {
                    targetObjectId = paymentsWithEmail[0].Case__r.ContactId;
                }
            }
            
            if (targetObjectId == null) {
                CreateLogMessage.logMessageRecord('CaseTriggerHandler', 'sendVendorCommitmentEmail', 
                    'No valid Contact ID found for template rendering', 'ERROR');
                return;
            }
            
            // Build emails for each payment with valid provider email
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            
            for (Payment__c payment : paymentsWithEmail) {
                // Use renderStoredEmailTemplate to render template with Payment as whatId
                Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(
                    templates[0].Id,
                    targetObjectId,  // HOH Contact - for rendering only
                    payment.Id       // Payment - resolves {!relatedTo.X} merge fields
                );
                
                // Build recipient list - include Additional_Email1__c if present
                List<String> toAddresses = new List<String>{payment.Paid_To_Utility__r.Email__c};
                if (String.isNotBlank(payment.Paid_To_Utility__r.Additional_Email1__c)) {
                    toAddresses.add(payment.Paid_To_Utility__r.Additional_Email1__c);
                }
                email.setToAddresses(toAddresses);
                email.setOrgWideEmailAddressId(oweaList[0].Id);
                email.setTreatTargetObjectAsRecipient(false);  // Don't send to HOH
                email.setSaveAsActivity(true);
                
                emails.add(email);
            }
            
            // Send all emails
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails, false);
                
                // Create Task for logging (following existing pattern)
                List<Task> tasks = new List<Task>();
                for (Payment__c payment : paymentsWithEmail) {
                    Task t = new Task();
                    t.Subject = 'Email: Vendor Commitment Notice Sent to ' + payment.Paid_To_Utility__r.Provider_name__c;
                    t.Status = 'Completed';
                    t.OwnerId = System.Label.AdminIdTaskcreation;
                    t.WhatId = payment.Case__c;
                    tasks.add(t);
                }
                
                if (!tasks.isEmpty()) {
                    insert tasks;
                }
            }
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('CaseTriggerHandler', 'sendVendorCommitmentEmail', 
                e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
}