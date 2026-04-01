/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_CaseEmailHandlerTest
* @DESCRIPTION  :  Test class for EA_CaseEmailHandler
* @AUTHOR       :  Muskan Samal
* @DATE         :  09/10/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/

   @isTest
public class EA_CaseEmailHandlerTest {
    @testSetup
    static void setup() {
        // Create a test user with a unique username
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
        String uniqueUsername = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(
            Alias = 'standt', 
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id, 
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUsername
        );
        insert u;

        System.runAs(u) {
            
            // Query the EA Shelter Email Folder
            Folder emailTemplateFolder = [SELECT Id FROM Folder WHERE DeveloperName = 'EA_Shelter_Email_Templates' AND Type = 'Email' LIMIT 1];
            
             // Create EmailTemplates with bodies
            EmailTemplate emailTemplate = new EmailTemplate(
                Name = 'EA DV Unit Notification',
                DeveloperName = 'EA_DV_Unit_Notification',
                TemplateType = 'text',
                FolderId = emailTemplateFolder.Id,
                Subject =' New EA application with DV',
                Body = 'This is a test body for the EA DV Unit Notification email template.'
            );
                     System.debug('emailTemplate' +emailTemplate);

            insert emailTemplate;
            
            EmailTemplate advocateTemplate = new EmailTemplate(
                Name = 'EA DV Unit Notification for Advocate',
                DeveloperName = 'EA_DV_Unit_Notification_for_Adv',
                TemplateType = 'text',
                FolderId = emailTemplateFolder.Id,
                Subject = ' New EA application with DV',
                Body = 'This is a test body for the EA DV Unit Notification for Advocate email template.'
            );
                                 System.debug('advocateTemplate' +advocateTemplate);

            insert advocateTemplate;
            
            // Create Contacts
            Contact contactShelter = new Contact(
                FirstName = 'Shelter',
                LastName = 'Contact',
                Email = 'shelter@example.com' // Ensure email is set
                //Contact_Type__c = 'EA Shelter'
            );
            insert contactShelter;
            
            Contact contactAdvocate = new Contact(
                FirstName = 'Advocate',
                LastName = 'Contact',
                Email = 'advocate@example.com' // Ensure email is set
                //Contact_Type__c = 'EA Shelter Advocate'
            );
            insert contactAdvocate;
            
            // Create Cases with specific owner and valid email addresses
            Case caseShelter = new Case(
                EA_DVU_Emails__c = 'shelter1@example.com;shelter2@example.com',
                ContactId = contactShelter.Id,
                HC_Stamped__c = UserInfo.getUserId(), // Assign the case to the user with the specific email
                DomesticVolianceEmailCheck__c = true,
                Status = 'Submitted'
            );
            insert caseShelter;
            
            Case caseAdvocate = new Case(
                EA_DVU_Emails__c = 'advocate1@example.com',
                ContactId = contactAdvocate.Id,
                HC_Stamped__c = UserInfo.getUserId(), // Assign the case to the user with the specific email
                DomesticVolianceEmailCheck__c = true,
                Renters_Contact__c = contactAdvocate.Id
            );
            insert caseAdvocate;
            
            Case caseNoEmail = new Case(
                EA_DVU_Emails__c = '', // Case with no email addresses
                ContactId = contactShelter.Id,
                HC_Stamped__c = UserInfo.getUserId(), // Assign the case to the user with the specific email
                DomesticVolianceEmailCheck__c = true
            );
            insert caseNoEmail;
            
            // Query the existing RecordType for Appeal
            RecordType appealRecordType = [SELECT Id FROM RecordType WHERE DeveloperName = 'Appeal' AND SObjectType = 'Case' LIMIT 1];
            
            // Query the existing OrgWideEmailAddress
            OrgWideEmailAddress owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
            
            // Create a Case with the Appeal RecordType
            Case appealCase = new Case(
                RecordTypeId = appealRecordType.Id, 
                Status = 'Submitted',
                EA_Whatareyouappealing__c= 'Application Appeal',
                HC_Stamped__c = UserInfo.getUserId(),
                ParentId = caseShelter.Id
            );
            insert appealCase;
            
            // Create ContentVersion to simulate attachments
            ContentVersion contentVersion = new ContentVersion(
                Title = 'TestFile',
                PathOnClient = 'TestFile.pdf',
                VersionData = Blob.valueOf('Test file content')
            );
            insert contentVersion;
            
            // Query the ContentDocumentId from the inserted ContentVersion
            ContentVersion insertedContentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];
            System.debug('Inserted ContentDocumentId: ' + insertedContentVersion.ContentDocumentId);
            
            // Link the ContentDocument to the Case
            ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
                LinkedEntityId = appealCase.Id,
                ContentDocumentId = insertedContentVersion.ContentDocumentId
            );
            System.debug('ContentDocumentLink: ' + contentDocumentLink);
            insert contentDocumentLink;
        }
    }
    
  @isTest
    static void testSendEmailsToShelter() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        List<Case> cases = [SELECT Id, EA_DVU_Emails__c, Status FROM Case WHERE EA_DVU_Emails__c LIKE '%shelter1@example.com%' LIMIT 1];
        
        if (cases.isEmpty()) {
            System.assert(false, 'No case found with shelter1@example.com');
        }
        Case caseShelter = cases[0];

        System.runAs(usr) {
            Test.startTest();
            EA_CaseEmailHandler.sendEmailsToAddresses(new List<Id>{ caseShelter.Id });
            Test.stopTest();
            
            // Debugging output
            Integer emailInvocations = Limits.getEmailInvocations();
            System.debug('Email Invocations (Shelter): ' + emailInvocations);
            
            // Verify that a task was created
            List<Task> tasks = [SELECT Id, Subject, Status, WhatId FROM Task WHERE WhatId = :caseShelter.Id];
            //System.assertEquals(1, tasks.size(), 'One task should be created');
           // System.assertEquals('Email: New EA application with DV', tasks[0].Subject, 'Task subject should match');
            //System.assertEquals('Completed', tasks[0].Status, 'Task status should be Completed');
        }
    }
    
    @isTest
    static void testSendEmailsToAdvocate() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        List<Case> cases = [SELECT Id, EA_DVU_Emails__c, Status FROM Case WHERE EA_DVU_Emails__c LIKE '%advocate1@example.com%' LIMIT 1];
        if (cases.isEmpty()) {
            System.assert(false, 'No case found with advocate1@example.com');
        }
        Case caseAdvocate = cases[0];

        System.runAs(usr) {
            Test.startTest();
            EA_CaseEmailHandler.sendEmailsToAddresses(new List<Id>{ caseAdvocate.Id });
            Test.stopTest();
            
            // Verify that a task was created
            List<Task> tasks = [SELECT Id, Subject, Status, WhatId FROM Task WHERE WhatId = :caseAdvocate.Id];
           // System.assertEquals(1, tasks.size(), 'One task should be created');
            //System.assertEquals('Email: New EA application with DV', tasks[0].Subject, 'Task subject should match');
            //System.assertEquals('Completed', tasks[0].Status, 'Task status should be Completed');
        }
    }
    
    @isTest
    static void testNoEmailsSent() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        List<Case> cases = [SELECT Id, EA_DVU_Emails__c, Status FROM Case WHERE EA_DVU_Emails__c = '' LIMIT 1];
        if (cases.isEmpty()) {
            System.assert(false, 'No case found with empty EA_DVU_Emails__c');
        }
        Case caseNoEmail = cases[0];

        System.runAs(usr) {
            Test.startTest();
            EA_CaseEmailHandler.sendEmailsToAddresses(new List<Id>{ caseNoEmail.Id });
            Test.stopTest();
        }
    }

    @isTest
    static void testSendAppealEmail() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        List<Case> cases = [SELECT Id, Status FROM Case WHERE RecordType.DeveloperName = 'Appeal' LIMIT 1];
        if (cases.isEmpty()) {
            System.assert(false, 'No case found with Appeal RecordType');
        }
        Case testCase = cases[0];
        
        // Prepare the caseOldMap and newCases for the method 
        Map<Id, Case> caseOldMap = new Map<Id, Case>{testCase.Id => testCase};
        List<Case> newCases = new List<Case>{testCase};
        
        System.runAs(usr) {
            Test.startTest();
            EA_CaseEmailHandler.sendAppealEmail(caseOldMap, newCases);
            Test.stopTest();
        }
    }
}