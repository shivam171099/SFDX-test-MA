/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_CaseEmailHandler
* @DESCRIPTION  :  Class for DV Unit Notification/Email for appeal submitted/withdrawn
* @AUTHOR       :  Mahesh Shindge
* @DATE         :  09/07/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Muskan                      09/09/2024                  	Method-sendAppealEmail
Ashwini                     09/23/2024                      Task Creation
------------------------------------------------------------------------------------------------------------------------------
*/
public with sharing class EA_CaseEmailHandler {
    @InvocableMethod
    public static void sendEmailsToAddresses(List<Id> caseIds) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        
       //Query Email Templates
        try{
        EmailTemplate emailTemplate = [SELECT Id,Subject, Body FROM EmailTemplate WHERE Name = 'EA DV Unit Notification'  LIMIT 1];
        EmailTemplate advocateTemplate = [SELECT Id,Subject, Body FROM EmailTemplate WHERE Name = 'EA DV Unit Notification for Advocate' LIMIT 1];
        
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
                    
                    //if (c.DomesticVolianceEmailCheck__c) {
                        emails.add(mail);
                    //}
                }
                
            }
        }
        
        
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
                        System.debug('emails++++++++'+emails);
            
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
            System.debug('EXCEPTION = ' + excp.getMessage());
            System.debug('EXCEPTION = ' + excp.getStackTraceString());
        }
}
    
    
    /*
** @Method NAME  :  sendAppealEmail
** @DESCRIPTION  :  Method for EA appeal is submitted/withdrawn email with attachment.
** @Author       :  Muskan Samal
*/
    
    public static void sendAppealEmail(Map<Id, Case> caseOldMap, List<Case> newCases) {
        List<Id> caseIds = new List<Id>();
        
        try {
            for (Case c : newCases) {
                if(caseOldMap.get(c.id).Status != c.Status) {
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
            List<Case> appealCaseRecs = [SELECT Id,ParentId,RecordType.DeveloperName, Status FROM Case WHERE Id IN :caseIds AND RecordType.DeveloperName = 'EA_Appeal' AND (Status = 'Submitted' OR Status = 'Withdrawn') AND EA_Whatareyouappealing__c = 'Application Appeal' LIMIT 1];
            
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
                
                toAddresses.add(Label.EA_EmailToAddress);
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
                Messaging.sendEmail(emailList);

                
                //Task Creation
                List<Task> listOfTasks = new List<Task>();
                if(!caseIds.isEmpty()){
                    for(Case cs : newCases){
                        Task createTask = new Task();
                        createTask.Status = 'Completed';
                        if(cs.Status == 'Submitted'){
                            createTask.Subject = 'Email: New Appeal Request';
                        }
                        else if(cs.Status == 'Withdrawn'){
                            createTask.Subject = 'Email: Appeal Withdrawn'; 
                        }
                        createTask.OwnerId = System.Label.AdminIdTaskcreation;
                        createTask.WhatId = cs.Id;
                        listOfTasks.add(createTask);
                    }
                    if(!listOfTasks.isEmpty()){
                        Map<String, Object> Params = new Map<String, Object>();
                        Params.put('TaskList',listOfTasks);
                        Flow.Interview.EA_Create_Task_For_Email_Notifications taskForEmailNotifications = new Flow.Interview.EA_Create_Task_For_Email_Notifications(Params);
                        taskForEmailNotifications.start();
                    }
                }
            }
         }  
                
        } catch (Exception excp) {
            System.debug('EXCEPTION = ' + excp.getMessage());
            System.debug('EXCEPTION = ' + excp.getStackTraceString());
        }
    }
    
}