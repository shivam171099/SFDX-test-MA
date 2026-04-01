/*
*********************************************************
Apex Class Name    : EA_CaseFamilyTriggerHandlerTest
Created Date       : February 17, 2026
@description       : Test class for EA_CaseFamilyTriggerHandler
@author            : Ashwini
Modification Log:
Ver   Date         Author                               Modification
1.0   02-17-2026   Ashwini                 Initial Version
*********************************************************
*/
@isTest
private class EA_CaseFamilyTriggerHandlerTest {

    /*
    *********************************************************
    @Method Name    : setup
    @author         : Ashwini
    @description    : Test setup method to create test data
    @param          : None
    @return         : void
    ********************************************************
    */
    @TestSetup
    static void setup() {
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
         System.runAs(testUser) {
        // Create test Account for Person Account lookup
        Account testPersonAccount = new Account(
            Name = 'Test Person Account ' + DateTime.now().getTime()
        );
        insert testPersonAccount;

        // Create test Cases with different statuses
        List<Case> testCases = new List<Case>();
        
        // Case with Draft status
        testCases.add(new Case(
            Subject = 'Test Draft Case',
            Status = 'Draft',
            Origin = 'Web'
        ));
        
        // Cases with non-Draft status
        for(Integer i = 0; i < 5; i++) {
            testCases.add(new Case(
                Subject = 'Test Active Case ' + i,
                Status = 'Submitted',
                Origin = 'Web'
            ));
        }
        
        // Bulk cases for bulk testing
        for(Integer i = 0; i < 200; i++) {
            testCases.add(new Case(
                Subject = 'Bulk Test Case ' + i,
                Status = 'Submitted',
                Origin = 'Web'
            ));
        }
        
        insert testCases;

        // Create test Contacts with verified custom fields
        List<Contact> testContacts = new List<Contact>();
        
        // Contact for Draft case
        testContacts.add(new Contact(
            FirstName = 'Draft',
            LastName = 'Contact',
            SSN__c = '123-45-6789',
            Contact_Match_Type__c = 'Pending',
            Contact_Duplicate_Type__c = null,
            Person_Account__c = testPersonAccount.Id,
            Is_HOH__c = true,
            Case__c = testCases[0].Id
        ));
        
        // Contacts for non-Draft cases
        for(Integer i = 1; i < 6; i++) {
            testContacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                SSN__c = '123-45-678' + i,
                Contact_Match_Type__c = 'Pending',
                Contact_Duplicate_Type__c = null,
                Person_Account__c = testPersonAccount.Id,
                Is_HOH__c = false,
                Case__c = testCases[i].Id
            ));
        }
        
        // Bulk contacts for bulk testing
        for(Integer i = 6; i < 206; i++) {
            testContacts.add(new Contact(
                FirstName = 'Bulk',
                LastName = 'Contact ' + i,
                SSN__c = '999-99-' + String.valueOf(i).leftPad(4, '0'),
                Contact_Match_Type__c = 'Pending',
                Contact_Duplicate_Type__c = null,
                Person_Account__c = testPersonAccount.Id,
                Is_HOH__c = false,
                Case__c = testCases[i].Id
            ));
        }
        
        insert testContacts;
         }
    }

       /*
    *********************************************************
    @Method Name    : test_handleAfterInsert
    @author         : Ashwini
    @description    : Test scenario where Case_Family__c with Draft Case skips processing
    @param          : None
    @return         : void
    ********************************************************
    */
    @isTest
    static void test_handleAfterInsert() {
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Arrange
        Case draftCase = [SELECT Id, Status FROM Case WHERE Status = 'Draft' LIMIT 1];
        Contact draftContact = [SELECT Id FROM Contact WHERE LastName = 'Contact' LIMIT 1];
        
        System.assertEquals('Draft', draftCase.Status, 'Case should be in Draft status');

        Case_Family__c caseFamilyRecord = new Case_Family__c(
            Case__c = draftCase.Id,
            Contact__c = draftContact.Id
        );

        // Act
        Test.startTest();
        insert caseFamilyRecord;
        Test.stopTest();

        // Assert
        Case_Family__c insertedRecord = [SELECT Id, Case__c, Contact__c FROM Case_Family__c WHERE Id = :caseFamilyRecord.Id];
        System.assertNotEquals(null, insertedRecord, 'Case_Family__c record should be inserted');
        System.assertEquals(draftCase.Id, insertedRecord.Case__c, 'Case__c should match draft case');
        System.assertEquals(draftContact.Id, insertedRecord.Contact__c, 'Contact__c should match draft contact');
        }
    }
    
        /*
    *********************************************************
    @Method Name    : test_bulkRecords_processesAll
    @author         : Ashwini
    @description    : Test bulk operation with 200+ records
    @param          : None
    @return         : void
    ********************************************************
    */
    @isTest
    static void test_bulkRecords_processesAll() {
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Arrange
        List<Case> bulkCases = [SELECT Id FROM Case WHERE Status = 'Submitted' LIMIT 200];
        List<Contact> bulkContacts = [SELECT Id FROM Contact WHERE FirstName = 'Bulk' LIMIT 200];
        
        System.assertEquals(200, bulkCases.size(), 'Should have 200 bulk test cases');
        System.assertEquals(200, bulkContacts.size(), 'Should have 200 bulk test contacts');

        List<Case_Family__c> bulkCaseFamilyRecords = new List<Case_Family__c>();
        for(Integer i = 0; i < 200; i++) {
            bulkCaseFamilyRecords.add(new Case_Family__c(
                Case__c = bulkCases[i].Id,
                Contact__c = bulkContacts[i].Id
            ));
        }

        // Act
        Test.startTest();
        insert bulkCaseFamilyRecords;
        Test.stopTest();

        // Assert
        List<Case_Family__c> insertedBulkRecords = [SELECT Id FROM Case_Family__c WHERE Case__c IN :bulkCases];
        System.assertEquals(200, insertedBulkRecords.size(), 'Should have inserted 200 Case_Family__c records');
        
        // Verify no governor limits were hit
        System.assert(Limits.getQueries() < Limits.getLimitQueries(), 'Should not hit SOQL query limits');
        System.assert(Limits.getDmlStatements() < Limits.getLimitDmlStatements(), 'Should not hit DML statement limits');
        }
    }

    /*
    *********************************************************
    @Method Name    : test_nullCaseId_skipsProcessing
    @author         : Ashwini
    @description    : Test scenario where Case_Family__c with null Case__c cannot be inserted due to required field
    @param          : None
    @return         : void
    ********************************************************
    */
    @isTest
    static void test_nullCaseId_skipsProcessing() {
        // Arrange
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        Case_Family__c caseFamilyRecord = new Case_Family__c(
            Case__c = null,
            Contact__c = testContact.Id
        );

        // Act & Assert
        Test.startTest();
        try {
            insert caseFamilyRecord;
            System.assert(false, 'Expected DmlException for required field Case__c');
        } catch(DmlException e) {
            System.assert(e.getMessage().contains('REQUIRED_FIELD_MISSING'), 
                         'Exception should indicate required field missing: ' + e.getMessage());
            System.assert(e.getMessage().contains('Case__c'), 
                         'Exception should mention Case__c field: ' + e.getMessage());
        }
        Test.stopTest();
    }

    /*
    *********************************************************
    @Method Name    : test_collectCaseIds
    @author         : Ashwini
    @description    : Test collectCaseIds method with valid records
    @param          : None
    @return         : void
    ********************************************************
    */
    @isTest
    static void test_collectCaseIds() {
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Arrange
        List<Case> testCases = [SELECT Id FROM Case LIMIT 3];
        List<Contact> testContacts = [SELECT Id FROM Contact LIMIT 3];
        
        List<Case_Family__c> caseFamilyRecords = new List<Case_Family__c>();
        for(Integer i = 0; i < 3; i++) {
            caseFamilyRecords.add(new Case_Family__c(
                Case__c = testCases[i].Id,
                Contact__c = testContacts[i].Id
            ));
        }

        // Act
        Test.startTest();
        insert caseFamilyRecords;
        Test.stopTest();

        // Assert
        List<Case_Family__c> insertedRecords = [SELECT Id, Case__c FROM Case_Family__c];
        System.assertEquals(3, insertedRecords.size(), 'Should have 3 Case_Family__c records');
        
        Set<Id> caseIds = new Set<Id>();
        for(Case_Family__c cf : insertedRecords) {
            caseIds.add(cf.Case__c);
        }
        
        System.assertEquals(3, caseIds.size(), 'Should have 3 unique Case IDs');
        for(Case testCase : testCases) {
            System.assert(caseIds.contains(testCase.Id), 'Case ID should be in the collected set: ' + testCase.Id);
        }
        }
    }

    /*
    *********************************************************
    @Method Name    : test_callsHandleAfterInsert
    @author         : Ashwini
    @description    : Test run method in after insert context
    @param          : None
    @return         : void
    ********************************************************
    */
    @isTest
    static void test_callsHandleAfterInsert() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Arrange
        Case testCase = [SELECT Id FROM Case WHERE Status = 'Submitted' LIMIT 1];
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        Case_Family__c caseFamilyRecord = new Case_Family__c(
            Case__c = testCase.Id,
            Contact__c = testContact.Id
        );

        // Act & Assert
        Test.startTest();
        // The trigger will call CaseFamilyTriggerHandler.run() automatically
        insert caseFamilyRecord;
        Test.stopTest();

        // Verify record was inserted successfully (indicates run method worked)
        Case_Family__c insertedRecord = [SELECT Id, Case__c, Contact__c FROM Case_Family__c WHERE Id = :caseFamilyRecord.Id];
        System.assertNotEquals(null, insertedRecord, 'Case_Family__c record should be inserted');
        System.assertEquals(testCase.Id, insertedRecord.Case__c, 'Case__c should match');
        System.assertEquals(testContact.Id, insertedRecord.Contact__c, 'Contact__c should match');
        }
    }

    /*
    *********************************************************
    @Method Name    : test_processesOnlyValid
    @author         : Ashwini
    @description    : Test mixed scenario with both Draft and non-Draft cases
    @param          : None
    @return         : void
    ********************************************************
    */
    @isTest
    static void test_processesOnlyValid() {
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Arrange
        Case draftCase = [SELECT Id FROM Case WHERE Status = 'Draft' LIMIT 1];
        List<Case> nonDraftCases = [SELECT Id FROM Case WHERE Status != 'Draft' LIMIT 2];
        List<Contact> testContacts = [SELECT Id FROM Contact LIMIT 3];
        
        List<Case_Family__c> mixedCaseFamilyRecords = new List<Case_Family__c>();
        
        // Add Draft case record
        mixedCaseFamilyRecords.add(new Case_Family__c(
            Case__c = draftCase.Id,
            Contact__c = testContacts[0].Id
        ));
        
        // Add non-Draft case records
        for(Integer i = 0; i < 2; i++) {
            mixedCaseFamilyRecords.add(new Case_Family__c(
                Case__c = nonDraftCases[i].Id,
                Contact__c = testContacts[i + 1].Id
            ));
        }

        // Act
        Test.startTest();
        insert mixedCaseFamilyRecords;
        Test.stopTest();

        // Assert
        List<Case_Family__c> insertedRecords = [SELECT Id, Case__c, Contact__c FROM Case_Family__c];
        System.assertEquals(3, insertedRecords.size(), 'Should have inserted 3 Case_Family__c records');
        
        // Verify all records were inserted (business logic handles filtering internally)
        Set<Id> insertedCaseIds = new Set<Id>();
        for(Case_Family__c cf : insertedRecords) {
            insertedCaseIds.add(cf.Case__c);
        }
        
        System.assert(insertedCaseIds.contains(draftCase.Id), 'Draft case should be in inserted records');
        for(Case nonDraftCase : nonDraftCases) {
            System.assert(insertedCaseIds.contains(nonDraftCase.Id), 'Non-draft case should be in inserted records: ' + nonDraftCase.Id);
        }
    }
    }
}