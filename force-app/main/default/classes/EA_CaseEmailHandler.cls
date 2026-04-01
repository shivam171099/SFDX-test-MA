/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_CaseEmailHandler
* @DESCRIPTION  :  Class for DV Unit Notification/Email for appeal submitted/withdrawn
* @AUTHOR       :  Mahesh Shindge
* @DATE         :  09/07/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Muskan                      09/09/2024                      Method-sendAppealEmail
Ashwini                     09/23/2024                      Task Creation
Muskan                      01/21/2025                      ApexDoc comments should be present at Class and method level.
Muskan                      01/21/2025                      Removed System debug Statements
Pooja                       04/11/2025                      DHC-4964 Addded new method : sendVisitNotifications
------------------------------------------------------------------------------------------------------------------------------
*/

public with sharing class EA_CaseEmailHandler {
/*
 * @description -This class handles the logic for sending emails to specified addresses for cases, 
 *              based on their details and associated email templates. It also creates tasks for 
 *              email notifications and triggers relevant flows.
*/
 private static final String COMPLAINT_TYPE = 'Complaint';
    private static final String ENGLISH_TEMPLATE = 'Inspection_Visit_scheduled_Notification';
    
    // Language-specific template mapping using language codes
    private static final Map<String, String> LANGUAGE_TEMPLATES = new Map<String, String>{
        'es' => 'Inspection_Visit_scheduled_Notification_Spanish',
        'ht' => 'Inspection_Visit_scheduled_Notification_Haitian_Creole',
        'pt_BR' => 'Inspection_Visit_scheduled_Notification_Cape_Verdean_Creole',
        'pt_PT' => 'Inspection_Visit_scheduled_Notification_Portugese'
    };
    
    // Building-level annual visit HOH templates - Reusing existing translated templates
    // These are the same templates used for regular visit notifications (HOH content is identical)
    private static final String ANNUAL_HOH_ENGLISH_TEMPLATE = 'Inspection_Visit_scheduled_Notification';
    private static final Map<String, String> ANNUAL_HOH_LANGUAGE_TEMPLATES = new Map<String, String>{
        'es' => 'Inspection_Visit_scheduled_Notification_Spanish',
        'ht' => 'Inspection_Visit_scheduled_Notification_Haitian_Creole',
        'pt_BR' => 'Inspection_Visit_scheduled_Notification_Cape_Verdean_Creole',
        'pt_PT' => 'Inspection_Visit_scheduled_Notification_Portugese'
    };
    
    // Building-level Provider email template (VF template with placeholders)
    private static final String BUILDING_LEVEL_PROVIDER_TEMPLATE = 'EA_Building_Level_Provider_Notice';
   // @InvocableMethod : Commented by Pooja, as confirmed by DEV team , we are not using this method
    public static void sendEmailsToAddresses(List<Id> caseIds) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
       /* 
       //Query Email Templates
        try{
        EmailTemplate emailTemplate = [SELECT Id,Subject, Body FROM EmailTemplate WHERE Developername = 'EA_DV_Unit_Notification_for_Advocate'  LIMIT 1];
        EmailTemplate advocateTemplate = [SELECT Id,Subject, Body FROM EmailTemplate WHERE Developername = 'EA_DV_Unit_Notification_for_Advocate' LIMIT 1];
        
        // Query the cases and related data
        List<Case> caseList = [SELECT Id, EA_DVU_Emails__c,Renters_Contact__c,ContactId,  Owner.Email, DomesticVolianceEmailCheck__c,Owner_Type__c,OwnerId FROM Case WHERE Id IN :caseIds WITH SECURITY_ENFORCED];
        
        // Query for OrgWideEmailAddress
        OrgWideEmailAddress oweaList = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
        for (Case c : caseList) {
            
            if (String.isNotBlank(c.EA_DVU_Emails__c)) {
                List<String> emailAddresses = c.EA_DVU_Emails__c.split(';');
                // Create a new set to include all email addresses plus the case owner's email
                List<String> allEmailAddresses = new List<String>();
                for (String email : emailAddresses) {
                    allEmailAddresses.add(email.trim());
                }
                
                // Add the case owner's email to the new set if it exists
                if (String.isNotBlank(c.Owner.Email)) {
                    allEmailAddresses.add(c.Owner.Email.trim());
                }
                
                // Create a single email message for all addresses in the set
                if (!allEmailAddresses.isEmpty()) {
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    mail.setToAddresses(new List<String>(allEmailAddresses));
                    
                    // Determine the user type and set the appropriate email template
                    
                    if ( c.Owner_Type__c == 'Tenant'){// && c.Contact.Contact_Type__c == 'EA Shelter') {
                        
                        mail.setTemplateId(emailTemplate.Id);
                    } else if (c.Owner_Type__c == 'Tenant Advocate'){// && c.Renters_Contact__r.Contact_Type__c == 'EA Shelter Advocate') {
                        
                        mail.setTemplateId(advocateTemplate.Id);
                    }
                    mail.setOrgWideEmailAddressId(oweaList.Id);
                    mail.setWhatId(c.Id);
                    mail.setTargetObjectId(c.ContactId); // Assuming the Case has a related Contact
                    mail.setTreatTargetObjectAsRecipient(false);
                    mail.setSaveAsActivity(false);
                    emails.add(mail);
                  
                }
                
            }
        }
        
        
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
            
            //Task Creation 
            List<Task> listOfTasks = new List<Task>();
            Task createTask = new Task();
            createTask.Subject = 'Email: New EA application with DV';
            createTask.Status = 'Completed';
            createTask.OwnerId = System.Label.AdminIdTaskcreation;
            createTask.WhatId = caseList[0].Id;
            listOfTasks.add(createTask);
            if (!listOfTasks.isEmpty()){
                Map<String, Object> Params = new Map<String, Object>();
                Params.put('TaskList',listOfTasks);
                Flow.Interview.EA_Create_Task_For_Email_Notifications taskForEmailNotifications = new Flow.Interview.EA_Create_Task_For_Email_Notifications(Params);
                taskForEmailNotifications.start();
            }
            
        }
        
    }
    
      catch (Exception excp) {
        }*/
}
    
    
    /*
** @Method NAME  :  sendAppealEmail
** @DESCRIPTION  :  Handles the logic for sending emails and creating tasks for appeal cases. 
                    Emails include appeal details and relevant attachments. Tasks are created to log email activities.
** @Author       :  Muskan Samal
*/
    
    public static void sendAppealEmail(Map<Id, Case> caseOldMap, List<Case> newCases) {
        List<Id> caseIds = new List<Id>();
        
        try {
            for (Case c : newCases) {
                
                if(caseOldMap.get(c.id).Status != c.Status ) {
                   caseIds.add(c.Id);
                }
            }
            
            if (caseIds != null && !caseIds.isEmpty()) {
            
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            Set<Id> contentDocumentIds = new Set<Id>();
            List<ContentVersion> contentVersions = new List<ContentVersion>();
            String emailTemplate = 'EA_Appeal_is_submitted_withdrawn';
            
            // Query for OrgWideEmailAddress
            OrgWideEmailAddress oweaList = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
            
            // Query for EmailTemplate
            EmailTemplate emailTemp = [SELECT Id, Subject, Body FROM EmailTemplate WHERE DeveloperName = :emailTemplate LIMIT 1];
            
            // Query for the appeal case records
            List<Case> appealCaseRecs = [SELECT Id,ParentId,RecordType.DeveloperName, Status FROM Case WHERE Id IN :caseIds AND RecordType.DeveloperName = 'EA_Appeal' AND (Status = 'Appeal Filed' OR Status = 'Withdrawal(Dismissed)') AND EA_Whatareyouappealing__c != 'Reasonable Accommodation Appeal' LIMIT 1];
            
            // Query for ContentDocumentLink related to the Case
            List<ContentDocumentLink> cdlList = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :caseIds];
            if (appealCaseRecs != null && !appealCaseRecs.isEmpty() && oweaList != null) {
                
                
                for (ContentDocumentLink cdl : cdlList) {
                    contentDocumentIds.add(cdl.ContentDocumentId);
                }
                
                if (!contentDocumentIds.isEmpty()) {
                    // Query for ContentVersion related to the ContentDocumentId
                    contentVersions = [SELECT Id, ContentDocumentId, IsLatest, Title, VersionData, FileType FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds];
                }
                // Query for the Parent Case HC
                Case parentCase = [SELECT Id,HC_Stamped__c,EA_HC_Name__c,EA_HC_Email__c,ContactId FROM Case WHERE Id = :appealCaseRecs[0].ParentId LIMIT 1];
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setWhatId(appealCaseRecs[0].Id);
                mail.setOrgWideEmailAddressId(oweaList.Id);
                mail.setTemplateId(emailTemp.Id);
                mail.setTreatTargetObjectAsRecipient(false);
                mail.setSaveAsActivity(false);
                
                
               // Ensure Parent Case HC is a valid User ID
                if (parentCase.ContactId!= null) {
                    mail.setTargetObjectId(parentCase.ContactId);
                } else {
                    // Handle the case where Parent Case HC_Stamped__c is not valid
                    return;
                }
                
                List<String> toAddresses = new List<String>();
                if (parentCase.EA_HC_Email__c!= null) {
                    toAddresses.add(parentCase.EA_HC_Email__c);
                }
                
                if(caseOldMap.get(appealCaseRecs[0].id).Status=='Draft' && 'Withdrawal(Dismissed)'.equalsignorecase(appealCaseRecs[0].status)){
                    //DHC-4034-Do nothing- Do not cc appeals team if prior status is draft and current status is withdrawn
                    System.debug('Comment for review now');
                }else{
                     toAddresses.add(Label.EA_EmailToAddress);    
                }
                mail.setToAddresses(toAddresses);
                if (!contentVersions.isEmpty()) {
                    List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
                    
                    for (ContentVersion cv : contentVersions) {
                        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
                        Blob body = cv.VersionData;
                        attach.setFileName(cv.Title + '.' + cv.FileType);
                        attach.setBody(body);
                        attachments.add(attach);
                    }
                    mail.setFileAttachments(attachments);
                }
                
                emailList.add(mail);
            }
            if (!emailList.isEmpty()) {
            // Added by Neha as part of DHC-5044 Start
            // Get the current logged-in user's ID
            Id currentUserId = UserInfo.getUserId();

            User currentUser = [
                SELECT Id, Name, Email, ContactId
                FROM User
                WHERE Id = :currentUserId
                LIMIT 1
            ];
                if(currentUser.ContactId != null){//End DHC-5044
                Messaging.sendEmail(emailList);
                }
                
                //Task Creation
                List<Task> listOfTasks = new List<Task>();
                if(!caseIds.isEmpty()){
                    for(Case cs : newCases){
                        Task createTask = new Task();
                        createTask.Status = 'Completed';
                        if(cs.Status == 'Appeal Filed'){
                            createTask.Subject = 'Email: New Appeal Request';
                        }
                        else if(cs.Status == 'Withdrawal(Dismissed)'){
                            createTask.Subject = 'Email: Appeal Withdrawn'; 
                        }
                        createTask.OwnerId = System.Label.AdminIdTaskcreation;
                        createTask.WhatId = cs.Id;
                        listOfTasks.add(createTask);
                    }
                    if(!listOfTasks.isEmpty() && currentUser.ContactId != null){
                        Map<String, Object> Params = new Map<String, Object>();
                        Params.put('TaskList',listOfTasks);
                        Flow.Interview.EA_Create_Task_For_Email_Notifications taskForEmailNotifications = new Flow.Interview.EA_Create_Task_For_Email_Notifications(Params);
                        taskForEmailNotifications.start();
                    }
                }
            }
         }  
                
        } catch (Exception excp) {
            CreateLogMessage.logMessageRecord('EA_CaseEmailHandler', 'sendAppealEmail', excp.getMessage() + '>>Line No.' + excp.getLineNumber(), 'ERROR');        }
    }
       /*
------------------------------------------------------------------------------------------------------------------------------
* @METHOD NAME         : DHC-4964 sendVisitNotifications
* @DESCRIPTION  : Method for inspection visit email notifications based on visit type and language
* @AUTHOR       : Pooja Pant
* @DATE         : Nov 4 ,2025
------------------------------------------------------------------------------------------------------------------------------
*/
    public class VisitNotificationWrapper {
        @InvocableVariable(label='Visit ID' required=true)
        public Id visitId;
        
        @InvocableVariable(label='Is Auto Created Visit' required=false)
        public Boolean isAutoCreatedVisit;

        @InvocableVariable(label='Context Id' required=false)
        public String contextId;
    }
    
    /**
     * @description Sends visit notification emails based on visit type and language preferences.
                    Handles different scenarios for complaint vs non-complaint visits and language-specific templates.
     * @param wrapperList List of VisitNotificationWrapper containing visit details and context information
     */
    @InvocableMethod(label='Send Visit Notifications via Apex')
    public static void sendVisitNotifications(List<VisitNotificationWrapper> wrapperList) {
        if (wrapperList == null || wrapperList.isEmpty()) {
            return;
        }
       
        VisitNotificationWrapper wrapper = wrapperList[0];
        Boolean isVisitorOnlyEdgeCase = (wrapper.isAutoCreatedVisit == true);
        processVisitNotification(wrapper.visitId, isVisitorOnlyEdgeCase,wrapper.contextId);
    }
            /**
     * @Description : Handle notification for Complaint and non-complaint Visits
     * Method Name : processVisitNotification (This Method will be called from 2 flows.)
     * Flow - Update_Unit_and_Visit_Details on CREATE Operation.
     * Flow - Inspection Completion Notice on UPDATE Operation.
     * Scenario Implemented in this method : 
     * When visits are created from a PC, all recipients get emails in English
     * When visits are created from a PC and the language is Spanish — then HoH receives Spanish, others get English.
     * When visits are created Manually from a Unit, only Provider and Visitor receive English emails; HoH does not receive an email.
     * When visits are autocreated from Unit, and visitor is stamped later, send email to only visitor.
     */

    private static void processVisitNotification(Id visitId, Boolean isVisitorOnlyEdgeCase, String contextId) {
        try {
           
            // Modified as part of DHC-5170: Added ParentVisitId to support Follow-up visit chain traversal
            Visit visit = [
                SELECT Id, Inspection_Visit_Type__c, ParentVisitId, Visitor.Email,
                       Provider__r.EA_Inspection_Provider_Contact_1__c,
                       Provider__r.EA_Inspection_Provider_Contact_2__c,
                       Provider__r.EA_Inspection_Provider_Contact_3__c,
                       Provider__r.EA_Inspection_Provider_Contact_4__c,
                       Provider__r.EA_Inspection_Provider_Contact_5__c,
                       Provider__r.EA_Inspection_Provider_Contact_6__c,
                       Provider__r.EA_Inspection_Provider_Contact_7__c,
                       Current_Head_of_Household__r.Email,
                       Current_Head_of_Household__c,
                       Current_Head_of_Household__r.Case__r.Languages__c
                FROM Visit 
                WHERE Id = :visitId AND Status = 'Planned'
                LIMIT 1
            ];

            List<PublicComplaint> pcRecords = new List<PublicComplaint>();
            if (String.isNotBlank(contextId)) {
                pcRecords = [SELECT Id,EA_Case__r.Languages__c,EA_Case__r.CaseNumber,
                            (SELECT ID ,Name from Contexts where ID =:visitId) FROM PublicComplaint WHERE ID =:contextId WITH SECURITY_ENFORCED LIMIT 1];
            }
            
            Map<String, Id> templates = getEmailTemplates();
            if (templates.isEmpty()) {
                return;
            }
            
            // Modified as part of DHC-5170: Enhanced complaint detection to check original visit type for Follow-up chains
            boolean isComplaint = COMPLAINT_TYPE.equals(visit.Inspection_Visit_Type__c);
            if (!isComplaint && ('Follow-up'.equals(visit.Inspection_Visit_Type__c) || '24-Hour Follow-Up'.equals(visit.Inspection_Visit_Type__c))) {
                String originalVisitType = getOriginalVisitType(visit.Id);
                isComplaint = COMPLAINT_TYPE.equals(originalVisitType);
            }
            
            //String language = visit.Current_Head_of_Household__r.Case__r?.Languages__c;
            String language = !pcRecords.isEmpty() ? pcRecords[0].EA_Case__r?.Languages__c : null;
            
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            
            if (isComplaint && hasNonEnglishLanguage(language)) {
                
                // Scenario 2: Complaint + Non-English language - English to provider/visitor, native language to HoH
                List<String> providerVisitorEmails = getProviderVisitorEmails(visit);
                if (!providerVisitorEmails.isEmpty()) {
                    emails.add(createEmail(visit, providerVisitorEmails, templates.get(ENGLISH_TEMPLATE)));
                }
               
                if (String.isNotBlank(visit.Current_Head_of_Household__r?.Email)) {
                    String hohTemplate = getLanguageTemplate(language);
                    if (templates.containsKey(hohTemplate)) {
                        emails.add(createEmail(visit, new List<String>{visit.Current_Head_of_Household__r.Email}, 
                                             templates.get(hohTemplate)));
                    }
                }
            } else if (isComplaint) {
                
                // Scenario 1: Complaint + English - English to all
                List<String> allEmails = getAllEmails(visit);
                if (!allEmails.isEmpty()) {
                    emails.add(createEmail(visit, allEmails, templates.get(ENGLISH_TEMPLATE)));
                }
            } else {
                 
                // Scenario 3: Non-complaint - English to provider/visitor only
                if (isVisitorOnlyEdgeCase) {
                    // Edge case: Visitor ID updated from blank to not blank - send email only to visitor
                    if (String.isNotBlank(visit.Visitor?.Email)) {
                        List<String> visitorOnlyEmails = new List<String>{visit.Visitor.Email};
                        emails.add(createEmail(visit, visitorOnlyEmails, templates.get(ENGLISH_TEMPLATE)));
                    }
                } else {
                    // Regular scenario 3: Send to both provider and visitor
                    List<String> providerVisitorEmails = getProviderVisitorEmails(visit);
                    if (!providerVisitorEmails.isEmpty()) {
                        emails.add(createEmail(visit, providerVisitorEmails, templates.get(ENGLISH_TEMPLATE)));
                    }
                }
            }
            
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails, false);
            }
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_CaseEmailHandler', 'processVisitNotification', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR'); 
        }
    }
    
    /**
     * @description Checks if the provided language is a non-English language that has a corresponding email template
     * @param language The language code to check against available non-English templates
     * @return Boolean indicating whether the language is non-English and has a template available
     */
    private static boolean hasNonEnglishLanguage(String language) {
        return String.isNotBlank(language) && LANGUAGE_TEMPLATES.containsKey(language);
    }
    
    /**
     * @description Retrieves the email template name corresponding to the specified language code
     * @param language The language code used to look up the appropriate template
     * @return String containing the email template developer name for the specified language
     */
    private static String getLanguageTemplate(String language) {
        return LANGUAGE_TEMPLATES.get(language);
    }
    
    /**
     * @description Collects email addresses from provider contacts and visitor associated with the visit
     * @param visit The Visit record containing provider and visitor information
     * @return List of email addresses for all provider contacts and visitor
     */
    private static List<String> getProviderVisitorEmails(Visit visit) {
        List<String> emails = new List<String>();
        
        // Add provider emails
        String[] providerEmails = new String[] {
            visit.Provider__r?.EA_Inspection_Provider_Contact_1__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_2__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_3__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_4__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_5__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_6__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_7__c
        };
        
        for (String email : providerEmails) {
            if (String.isNotBlank(email)) {
                emails.add(email);
            }
        }
        
        // Add visitor email
        if (String.isNotBlank(visit.Visitor?.Email)) {
            emails.add(visit.Visitor.Email);
        }
        
        return emails;
    }
    
    /**
     * @description Consolidates all email addresses from the visit including provider contacts, visitor, and Head of Household
     * @param visit The Visit record containing all relevant contact information
     * @return List of all email addresses associated with the visit (provider, visitor, and HoH)
     */
    private static List<String> getAllEmails(Visit visit) {
        List<String> emails = getProviderVisitorEmails(visit);
        
        // Add HoH email
        
        if (String.isNotBlank(visit.Current_Head_of_Household__r?.Email)) {
            emails.add(visit.Current_Head_of_Household__r.Email);
        }
        
        return emails;
    }
    
    /**
     * @description Creates a properly configured email message using the specified template and recipients
     * @param visit The Visit record to be used as the context for the email template
     * @param recipients List of email addresses to send the email to
     * @param templateId The ID of the email template to use for the message
     * @return Messaging.SingleEmailMessage configured and ready to be sent
     */
    private static Messaging.SingleEmailMessage createEmail(Visit visit, List<String> recipients, Id templateId) {
        // Query for OrgWideEmailAddress
        OrgWideEmailAddress owEmailAdd = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
        
        // Determine target object ID (User or Contact)
        Id targetObjectId = String.isNotBlank(visit.Current_Head_of_Household__c) ? visit.Current_Head_of_Household__c : visit.VisitorId;
        

        
        // Use Messaging.renderStoredEmailTemplate to bypass setWhatId restriction with User targetObjectId
        //Salesforce documentation indicates that setWhatId() does not work with a User ID for setTargetObjectId()
        Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(templateId, targetObjectId, visit.Id);
        
        // Override recipients and other settings after rendering
        email.setToAddresses(recipients);
        email.setOrgWideEmailAddressId(owEmailAdd.Id);
        email.setTreatTargetObjectAsRecipient(false);
        email.setSaveAsActivity(false);
        
        return email;
    }
    
    /**
     * @description Retrieves and maps all available email templates needed for visit notifications
     * @return Map<String, Id> containing template developer names as keys and template IDs as values
     */
    private static Map<String, Id> getEmailTemplates() {
        Map<String, Id> templateMap = new Map<String, Id>();
        
        // Build template names set dynamically
        Set<String> templateNames = new Set<String>{ENGLISH_TEMPLATE};
        templateNames.addAll(LANGUAGE_TEMPLATES.values());
        
        try {
            for (EmailTemplate template : [SELECT Id, DeveloperName FROM EmailTemplate 
                                         WHERE DeveloperName IN :templateNames 
                                         AND IsActive = true WITH SECURITY_ENFORCED]) {
                templateMap.put(template.DeveloperName, template.Id);
            }
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_CaseEmailHandler', 'getEmailTemplates', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR'); 
        }
        
        return templateMap;
    }
    
    /**
     * @description Modified as part of DHC-5170: Recursively traverses parent visit chain to find original visit type.
     *              
     *              BUSINESS CONTEXT: HOH should receive email notifications for Follow-up visits ONLY if the original 
     *              visit was a Complaint. This method handles multi-level Follow-up chains by walking up the parent 
     *              hierarchy to determine the root visit type.
     *              
     *              TRAVERSAL LOGIC:
     *              - Starts with current visit ID
     *              - Queries ParentVisitId and Inspection_Visit_Type__c
     *              - If ParentVisitId is null → This is the original visit, return its type
     *              - If ParentVisitId exists → Recursively call method with parent ID
     *              - Continues until reaching root visit (ParentVisitId = null)
     *               
     * @param: visitId The visit ID to start traversal from
     * @return: String the Inspection_Visit_Type__c of the original (root) visit in the hierarchy
     */
    private static String getOriginalVisitType(Id visitId) {
        if (visitId == null) {
            return null;
        }
        
        try {
            Visit currentVisit = [SELECT ParentVisitId, Inspection_Visit_Type__c 
                                 FROM Visit WHERE Id = :visitId 
                                 WITH SECURITY_ENFORCED LIMIT 1];
            
            // Base case: No parent means this is the original visit
            if (currentVisit.ParentVisitId == null) {
                return currentVisit.Inspection_Visit_Type__c;
            }
            return getOriginalVisitType(currentVisit.ParentVisitId);
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_CaseEmailHandler', 'getOriginalVisitType', 
                                            e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return null;
        }
    }
    
    /*
------------------------------------------------------------------------------------------------------------------------------
* @METHOD NAME  : sendBuildingLevelNotifications
* @DESCRIPTION  : DHC-5368 - Sends building-level annual visit scheduling notifications.
*                 - ONE consolidated email to Provider with list of all units being inspected
*                 - Individual emails to each HOH in their preferred language
*                 - Sets EA_Building_Level_Scheduled__c flag to prevent duplicate emails
*                 - Creates Task records for audit trail
* @AUTHOR       : Sunitha Silimarthu
* @DATE         : Mar 13, 2026
* @CR           : DHC-5368
------------------------------------------------------------------------------------------------------------------------------
*/
    
    /**
     * @description Sends building-level annual visit scheduling notifications.
     *              Provider gets ONE consolidated email listing all units.
     *              Each HOH gets individual email in their preferred language.
     * @param visitIds List of Visit IDs being scheduled at building level
     * @param buildingId The Building record ID to get provider emails from
     * @param buildingName Name of the building
     * @param buildingAddress Address of the building
     * @param scheduledDate The scheduled inspection date
     */
    public static void sendBuildingLevelNotifications(List<Id> visitIds, Id buildingId, String buildingName, String buildingAddress, Date scheduledDate) {
        if (visitIds == null || visitIds.isEmpty()) {
            return;
        }
        
        try {
            // Query all visits with related data - single query for all visits
            List<Visit> visits = [
                SELECT Id, Unit__r.Name,
                       Current_Head_of_Household__c,
                       Current_Head_of_Household__r.Email,
                       Current_Head_of_Household__r.Case__r.Languages__c,
                       PlannedVisitStartTime
                FROM Visit 
                WHERE Id IN :visitIds
                WITH SECURITY_ENFORCED
            ];
            
            if (visits.isEmpty()) {
                return;
            }
            
            // Query Building to get Provider via EA_Program_Name__r.ParentId relationship
            // Building__c.EA_Program_Name__c -> Account (Program) -> ParentId -> Account (Provider with email fields)
            // Also query Location__r for address fields if buildingAddress is not provided
            String providerName = '';
            List<String> providerEmails = new List<String>();
            String resolvedBuildingAddress = buildingAddress;
            
            if (buildingId != null) {
                List<Building__c> buildings = [
                    SELECT Id, Name,
                           EA_Program_Name__r.ParentId,
                           EA_Program_Name__r.Parent.Name,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_1__c,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_2__c,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_3__c,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_4__c,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_5__c,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_6__c,
                           EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_7__c,
                           Location__r.EA_Street_PO_Box__c,
                           Location__r.EA_City__c,
                           Location__r.EA_State__c,
                           Location__r.EA_Zip_Code__c
                    FROM Building__c 
                    WHERE Id = :buildingId
                    WITH SECURITY_ENFORCED
                    LIMIT 1
                ];
                
                if (!buildings.isEmpty()) {
                    Building__c building = buildings[0];
                    providerName = building.EA_Program_Name__r?.Parent?.Name;
                    providerEmails = getProviderEmailsFromBuilding(building);
                    
                    // If buildingAddress was not provided, construct it from Location fields
                    if (String.isBlank(resolvedBuildingAddress) && building.Location__r != null) {
                        List<String> addressParts = new List<String>();
                        if (String.isNotBlank(building.Location__r.EA_Street_PO_Box__c)) {
                            addressParts.add(building.Location__r.EA_Street_PO_Box__c);
                        }
                        if (String.isNotBlank(building.Location__r.EA_City__c)) {
                            addressParts.add(building.Location__r.EA_City__c);
                        }
                        if (String.isNotBlank(building.Location__r.EA_State__c)) {
                            addressParts.add(building.Location__r.EA_State__c);
                        }
                        if (String.isNotBlank(building.Location__r.EA_Zip_Code__c)) {
                            addressParts.add(building.Location__r.EA_Zip_Code__c);
                        }
                        if (!addressParts.isEmpty()) {
                            resolvedBuildingAddress = String.join(addressParts, ', ');
                        }
                    }
                }
            }
            
            // Get email templates for HOH notifications
            Map<String, Id> hohTemplates = getBuildingLevelHOHTemplates();
            
            // Get OrgWideEmailAddress
            OrgWideEmailAddress owEmailAdd = [SELECT Id, Address FROM OrgWideEmailAddress 
                                              WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
            
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            List<Task> tasksToCreate = new List<Task>();
            List<Visit> visitsToUpdate = new List<Visit>();
            
            // Collect UNIQUE unit names for provider email using Set to avoid duplicates
            Set<String> unitNamesSet = new Set<String>();
            for (Visit v : visits) {
                if (v.Unit__r != null && String.isNotBlank(v.Unit__r.Name)) {
                    unitNamesSet.add(v.Unit__r.Name);
                }
            }
            List<String> unitNames = new List<String>(unitNamesSet);
            
            Visit firstVisit = visits[0];
            
            // 1. Send ONE consolidated email to Provider using VF template with placeholder replacement
            if (!providerEmails.isEmpty() && !unitNames.isEmpty()) {
                // Get the VF email template
                List<EmailTemplate> providerTemplates = [SELECT Id, HtmlValue, Subject FROM EmailTemplate 
                                                         WHERE DeveloperName = :BUILDING_LEVEL_PROVIDER_TEMPLATE 
                                                         AND IsActive = true 
                                                         WITH SECURITY_ENFORCED LIMIT 1];
                
                if (!providerTemplates.isEmpty()) {
                    // Render the template with Building record to get merge field values
                    Messaging.SingleEmailMessage renderedEmail = Messaging.renderStoredEmailTemplate(
                        providerTemplates[0].Id, 
                        visits[0].Current_Head_of_Household__c != null ? visits[0].Current_Head_of_Household__c : UserInfo.getUserId(),
                        buildingId
                    );
                    
                    // Get the rendered HTML body and replace placeholders
                    String htmlBody = renderedEmail.getHtmlBody();
                    
                    // Format scheduled date
                    String formattedDate = scheduledDate != null ? 
                        String.valueOf(scheduledDate.month()).leftPad(2, '0') + '/' + 
                        String.valueOf(scheduledDate.day()).leftPad(2, '0') + '/' + 
                        String.valueOf(scheduledDate.year()) : '';
                    
                    // Build unit list HTML
                    String unitListHtml = '';
                    for (String unitName : unitNames) {
                        unitListHtml += unitName + '<br/>';
                    }
                    
                    // Replace placeholders
                    htmlBody = htmlBody.replace('[SCHEDULED_DATE]', formattedDate);
                    htmlBody = htmlBody.replace('[UNIT_LIST_PLACEHOLDER]', unitListHtml);
                    htmlBody = htmlBody.replace('[BUILDING_ADDRESS]', String.isNotBlank(resolvedBuildingAddress) ? resolvedBuildingAddress : 'N/A');

                    // Create provider email with modified body
                    Messaging.SingleEmailMessage providerEmail = new Messaging.SingleEmailMessage();
                    providerEmail.setToAddresses(providerEmails);
                    // Use hardcoded subject to avoid HTML entity encoding issues with &amp;
                    providerEmail.setSubject('NOTICE OF HEALTH & SAFETY FITNESS INSPECTIONS');
                    providerEmail.setHtmlBody(htmlBody);
                    providerEmail.setOrgWideEmailAddressId(owEmailAdd.Id);
                    providerEmail.setSaveAsActivity(false);
                    emails.add(providerEmail);
                }
                
                // Create task for provider email
                Task providerTask = new Task();
                providerTask.Subject = 'Email: Building-Level Annual Inspection Scheduling Notice - Provider';
                providerTask.Status = 'Completed';
                providerTask.OwnerId = System.Label.AdminIdTaskcreation;
                providerTask.WhatId = firstVisit.Id;
                providerTask.Description = 'Sent building-level scheduling notice to provider for ' + unitNames.size() + ' units in ' + buildingName;
                tasksToCreate.add(providerTask);
            }
            
            // 2. Send individual emails to each HOH in their preferred language
            for (Visit v : visits) {
                if (String.isNotBlank(v.Current_Head_of_Household__r?.Email) && v.Current_Head_of_Household__c != null) {
                    // Determine language for HOH
                    String language = v.Current_Head_of_Household__r.Case__r?.Languages__c;
                    String templateName = ANNUAL_HOH_ENGLISH_TEMPLATE;
                    
                    if (String.isNotBlank(language) && ANNUAL_HOH_LANGUAGE_TEMPLATES.containsKey(language)) {
                        templateName = ANNUAL_HOH_LANGUAGE_TEMPLATES.get(language);
                    }
                    
                    // Get template ID
                    Id templateId = hohTemplates.get(templateName);
                    if (templateId != null) {
                        // Create HOH email using template
                        Messaging.SingleEmailMessage hohEmail = Messaging.renderStoredEmailTemplate(
                            templateId, v.Current_Head_of_Household__c, v.Id);
                        hohEmail.setToAddresses(new List<String>{v.Current_Head_of_Household__r.Email});
                        hohEmail.setOrgWideEmailAddressId(owEmailAdd.Id);
                        hohEmail.setTreatTargetObjectAsRecipient(false);
                        hohEmail.setSaveAsActivity(false);
                        emails.add(hohEmail);
                        
                        // Create task for HOH email
                        Task hohTask = new Task();
                        hohTask.Subject = 'Email: Annual Inspection Scheduling Notice - HOH';
                        hohTask.Status = 'Completed';
                        hohTask.OwnerId = System.Label.AdminIdTaskcreation;
                        hohTask.WhatId = v.Id;
                        hohTask.Description = 'Sent scheduling notice to HOH for unit ' + v.Unit__r?.Name + ' in language: ' + (String.isNotBlank(language) ? language : 'English');
                        tasksToCreate.add(hohTask);
                    }
                }
                
                // Mark visit as building-level scheduled to prevent duplicate emails from flow
                Visit visitToUpdate = new Visit(Id = v.Id);
                visitToUpdate.EA_Building_Level_Scheduled__c = true;
                visitsToUpdate.add(visitToUpdate);
            }
            
            // Send all emails
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails, false);
            }
            
            // Update visits with building-level flag
            if (!visitsToUpdate.isEmpty()) {
                update visitsToUpdate;
            }
            
            // Create tasks using flow
            if (!tasksToCreate.isEmpty()) {
                Map<String, Object> params = new Map<String, Object>();
                params.put('TaskList', tasksToCreate);
                Flow.Interview.EA_Create_Task_For_Email_Notifications taskFlow = 
                    new Flow.Interview.EA_Create_Task_For_Email_Notifications(params);
                taskFlow.start();
            }
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_CaseEmailHandler', 'sendBuildingLevelNotifications', 
                                            e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * @description Gets provider email addresses from a Building record via EA_Program_Name__r.ParentId
     * @param building The Building record containing provider information via EA_Program_Name__r.Parent
     * @return List of provider email addresses
     */
    private static List<String> getProviderEmailsFromBuilding(Building__c building) {
        List<String> emails = new List<String>();
        
        String[] providerEmails = new String[] {
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_1__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_2__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_3__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_4__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_5__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_6__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_7__c
        };
        
        for (String email : providerEmails) {
            if (String.isNotBlank(email)) {
                emails.add(email);
            }
        }
        
        return emails;
    }
    
    /**
     * @description Gets provider email addresses from a visit record
     * @param visit The Visit record containing provider information
     * @return List of provider email addresses
     */
    @TestVisible
    private static List<String> getProviderEmailsFromVisit(Visit visit) {
        List<String> emails = new List<String>();
        
        String[] providerEmails = new String[] {
            visit.Provider__r?.EA_Inspection_Provider_Contact_1__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_2__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_3__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_4__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_5__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_6__c,
            visit.Provider__r?.EA_Inspection_Provider_Contact_7__c
        };
        
        for (String email : providerEmails) {
            if (String.isNotBlank(email)) {
                emails.add(email);
            }
        }
        
        return emails;
    }
    
    /**
     * @description Retrieves and maps all available HOH email templates for building-level notifications
     * @return Map<String, Id> containing template developer names as keys and template IDs as values
     */
    private static Map<String, Id> getBuildingLevelHOHTemplates() {
        Map<String, Id> templateMap = new Map<String, Id>();
        
        Set<String> templateNames = new Set<String>{ANNUAL_HOH_ENGLISH_TEMPLATE};
        templateNames.addAll(ANNUAL_HOH_LANGUAGE_TEMPLATES.values());
        
        try {
            for (EmailTemplate template : [SELECT Id, DeveloperName FROM EmailTemplate 
                                         WHERE DeveloperName IN :templateNames 
                                         AND IsActive = true WITH SECURITY_ENFORCED]) {
                templateMap.put(template.DeveloperName, template.Id);
            }
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_CaseEmailHandler', 'getBuildingLevelHOHTemplates', 
                                            e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
        
        return templateMap;
    }
}