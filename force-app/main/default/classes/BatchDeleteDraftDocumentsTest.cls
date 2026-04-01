@isTest
/*Class to test BatchDeleteDraftDocuments*/
private class BatchDeleteDraftDocumentsTest{
    /*setup method to validate BatchDeleteDraftDocuments*/
    @testSetup static void setupData() {
        
        String firstName = 'Test';
        String lastName = 'Test';
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
        
        Account account = new Account();
        account.Name = 'Utility'; 
        account.RecordTypeId=recordTypeId;
        insert account;    
        
        Contact landlordContact = new Contact();
        landlordContact.FirstName = firstName;
        landlordContact.LastName = lastName;
        landlordContact.SOA_Vendor_Code__c = '12345';
        landlordContact.Verification_Status__c = 'Verified by Worker';
        landlordContact.Contact_Type__c = 'Household';
        landlordContact.Birthdate = System.today();
        landlordContact.SSN__c = '132465798';
        landlordContact.Contact_Gender__c = 'Man (Boy, if child)';
        landlordContact.Ethnicity__c = 'Hispanic/Latino';
        landlordContact.Relationship__c = 'Spouse';
        landlordContact.Race__c = 'White';
        insert landlordContact;
        
        Contact contact = new Contact();
        contact.FirstName = firstName;
        contact.LastName = lastName;
        contact.SOA_Vendor_Code__c = '12345';
        contact.Contact_Type__c = 'Household';
        contact.Birthdate = System.today();
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        contact.Race__c = 'White';
        insert contact;
        
        
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
        Case cs = new Case();
        cs.Renters_Contact__c = contact.Id;
        cs.Landlord_Contact__c = landlordContact.Id;
        cs.status= 'App Timeout';
        cs.Application_Type__c='Tenant';
        cs.RecordTypeId=caseTypeId;
        cs.Living_situation__c = 'Moving: I need to leave where I am currently staying (i.e., homeless, couch surfing, or living in unsafe conditions).';
        cs.Date_Submitted__c = null;
        
        insert cs;
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<contentDocument> documentList = [
            SELECT Id, Title, LatestPublishedVersionId 
            FROM contentDocument
        ];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = cs.id;
        cdl.ContentDocumentId = documentList[0].Id;
        cdl.shareType = 'V';
        insert cdl;
        
    }
    @isTest
    /*Method to execute BatchDeleteDraftDocuments*/
    public static void batchDeleteDraftDocumentsTestMethod() { //Updated Method names to comply with a naming convention.
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        insert testUser;
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            Test.startTest();
            BatchDeleteDraftDocuments deleteDocuments = new BatchDeleteDraftDocuments();
            Id batchId = Database.executeBatch(deleteDocuments,200);
            Test.stopTest();
            System.assertEquals(0, [SELECT COUNT() FROM ContentDocumentLink where LinkedEntityId IN (SELECT Id FROM Case WHERE Date_Submitted__c = null and Status = 'App Timeout') LIMIT 1]);
        }
    }
    
}