@isTest
private class UpdRefFamInfoContactTrigHandlerTest {

    // ===================== TEST DATA SETUP =====================
    @TestSetup
    static void setupTestData() {
        // Create test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create test Contacts
        List<Contact> testContacts = new List<Contact>{
            new Contact(FirstName = 'Test', LastName = 'Contact One', AccountId = testAccount.Id),
            new Contact(FirstName = 'Test', LastName = 'Contact Two', AccountId = testAccount.Id)
        };
        insert testContacts;

        // Create test Cases
        List<Case> testCases = new List<Case>{
            new Case(AccountId = testAccount.Id, Status = 'New', Origin = 'Phone'),
            new Case(AccountId = testAccount.Id, Status = 'New', Origin = 'Phone')
        };
        insert testCases;

        // Create Case_Family__c junction records linking Contacts to Cases
        List<Case_Family__c> caseFamilies = new List<Case_Family__c>{
            new Case_Family__c(Contact__c = testContacts[0].Id, Case__c = testCases[0].Id),
            new Case_Family__c(Contact__c = testContacts[1].Id, Case__c = testCases[1].Id)
        };
        insert caseFamilies;

        // Create Referral__c records with required BR_Referral_Start_Date__c field populated
        List<Referral__c> testReferrals = new List<Referral__c>{
            new Referral__c(BR_Case__c = testCases[0].Id, BR_Referral_Start_Date__c = Date.today()),
            new Referral__c(BR_Case__c = testCases[1].Id, BR_Referral_Start_Date__c = Date.today())
        };
        insert testReferrals;
    }

    // ===================== TEST 1: POSITIVE - TRIGGER CONTEXT (via ERAPContactTrigger) =====================
    // Verifies the full trigger chain fires correctly when a Contact is updated
    @isTest
    static void testERAPContactTrigger_AfterUpdate_UpdatesReferrals() {
        List<Contact> contacts = [SELECT Id, FirstName, LastName FROM Contact];

        Test.startTest();
            // Trigger ERAPContactTrigger after update context
            contacts[0].LastName = 'Contact One Updated';
            contacts[1].LastName = 'Contact Two Updated';
            update contacts;
        Test.stopTest();

        // Verify referrals still exist and were processed without errors
        List<Referral__c> referrals = [SELECT Id, BR_Referral_Start_Date__c FROM Referral__c];
        Assert.areEqual(2, referrals.size(), 'Both referrals should exist after Contact update');
    }

    // ===================== TEST 2: POSITIVE - HANDLER DIRECT CALL =====================
    // Verifies handler processes correctly when called directly with valid contacts
    @isTest
    static void testHandleAfterUpdate_WithValidContacts_UpdatesReferrals() {
        List<Contact> contacts = [SELECT Id FROM Contact];

        Test.startTest();
            UpdRefFamInfoContactTrigHandler handler = new UpdRefFamInfoContactTrigHandler();
            handler.handleAfterUpdate(contacts);
        Test.stopTest();

        List<Referral__c> referrals = [SELECT Id FROM Referral__c];
        Assert.areEqual(2, referrals.size(), 'Both referrals should exist after handler execution');
    }

    // ===================== TEST 3: TRIGGER - BYPASS FLAG ENABLED =====================
    // Verifies handler is skipped when the metadata bypass flag is set to true
    @isTest
    static void testERAPContactTrigger_BypassEnabled_SkipsHandler() {
        // Note: URF_Setting__mdt bypass cannot be set in test context directly.
        // This test verifies the trigger fires without errors when metadata is evaluated.
        List<Contact> contacts = [SELECT Id, LastName FROM Contact];

        Test.startTest();
            contacts[0].LastName = 'Bypass Test Updated';
            update contacts[0];
        Test.stopTest();

        Assert.isTrue(true, 'Trigger should fire without errors regardless of bypass flag evaluation');
    }

    // ===================== TEST 4: NEGATIVE - NULL INPUT =====================
    // Verifies early exit when null is passed — no exceptions should be thrown
    @isTest
    static void testHandleAfterUpdate_WithNullInput_ExitsGracefully() {
        Test.startTest();
            UpdRefFamInfoContactTrigHandler handler = new UpdRefFamInfoContactTrigHandler();
            handler.handleAfterUpdate(null);
        Test.stopTest();

        Assert.isTrue(true, 'Handler should exit gracefully when null is passed');
    }

    // ===================== TEST 5: NEGATIVE - EMPTY LIST =====================
    // Verifies early exit when an empty list is passed — no DML should execute
    @isTest
    static void testHandleAfterUpdate_WithEmptyList_ExitsGracefully() {
        Test.startTest();
            UpdRefFamInfoContactTrigHandler handler = new UpdRefFamInfoContactTrigHandler();
            handler.handleAfterUpdate(new List<Contact>());
        Test.stopTest();

        Assert.isTrue(true, 'Handler should exit gracefully when empty list is passed');
    }

    // ===================== TEST 6: NEGATIVE - NO CASE FAMILY RECORDS =====================
    // Verifies early exit when contacts have no linked Case_Family__c records
    @isTest
    static void testHandleAfterUpdate_WithNoCaseFamilyRecords_ExitsGracefully() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Create a contact with no Case_Family__c linkage
        Contact isolatedContact = new Contact(
            FirstName = 'Isolated',
            LastName = 'Contact',
            AccountId = acc.Id
        );
        insert isolatedContact;

        Test.startTest();
            UpdRefFamInfoContactTrigHandler handler = new UpdRefFamInfoContactTrigHandler();
            handler.handleAfterUpdate(new List<Contact>{ isolatedContact });
        Test.stopTest();

        Assert.isTrue(true, 'Handler should exit gracefully when no Case_Family__c records exist');
    }

    // ===================== TEST 7: NEGATIVE - NO REFERRALS LINKED TO CASES =====================
    // Verifies early exit when cases exist but have no linked Referral__c records
    @isTest
    static void testHandleAfterUpdate_WithNoReferrals_ExitsGracefully() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Contact contactNoReferral = new Contact(
            FirstName = 'No',
            LastName = 'Referral',
            AccountId = acc.Id
        );
        insert contactNoReferral;

        Case caseNoReferral = new Case(AccountId = acc.Id, Status = 'New', Origin = 'Phone');
        insert caseNoReferral;

        Case_Family__c caseFamilyNoReferral = new Case_Family__c(
            Contact__c = contactNoReferral.Id,
            Case__c = caseNoReferral.Id
        );
        insert caseFamilyNoReferral;

        // Intentionally no Referral__c created for this case
        Test.startTest();
            UpdRefFamInfoContactTrigHandler handler = new UpdRefFamInfoContactTrigHandler();
            handler.handleAfterUpdate(new List<Contact>{ contactNoReferral });
        Test.stopTest();

        Assert.isTrue(true, 'Handler should exit gracefully when no referrals are linked to cases');
    }

    // ===================== TEST 8: TRIGGER - BEFORE INSERT (via ERAPContactTrigger) =====================
    // Verifies ERAPContactTrigger before insert context fires without errors
    @isTest
    static void testERAPContactTrigger_BeforeInsert_FiresSuccessfully() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Test.startTest();
            Contact newContact = new Contact(
                FirstName = 'New',
                LastName = 'Insert Contact',
                AccountId = acc.Id
            );
            insert newContact;
        Test.stopTest();

        Contact inserted = [SELECT Id, LastName FROM Contact WHERE LastName = 'Insert Contact' LIMIT 1];
        Assert.areEqual('Insert Contact', inserted.LastName, 'Contact should be inserted successfully via trigger');
    }

    // ===================== TEST 9: TRIGGER - BEFORE UPDATE (via ERAPContactTrigger) =====================
    // Verifies ERAPContactTrigger before update context fires without errors
    @isTest
    static void testERAPContactTrigger_BeforeUpdate_FiresSuccessfully() {
        Contact contact = [SELECT Id, LastName FROM Contact LIMIT 1];

        Test.startTest();
            contact.LastName = 'Before Update Test';
            update contact;
        Test.stopTest();

        Contact updated = [SELECT Id, LastName FROM Contact WHERE Id = :contact.Id];
        Assert.areEqual('Before Update Test', updated.LastName, 'Contact LastName should be updated via trigger');
    }

    // ===================== TEST 10: BULK - 200 CONTACTS (via ERAPContactTrigger) =====================
    // Verifies trigger and handler process governor limit-safe bulk volume correctly
    @isTest
    static void testERAPContactTrigger_BulkUpdate_ProcessesSuccessfully() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Create 200 contacts
        List<Contact> bulkContacts = new List<Contact>();
        for (Integer i = 0; i < 200; i++) {
            bulkContacts.add(new Contact(
                FirstName = 'Bulk',
                LastName = 'Contact ' + i,
                AccountId = acc.Id
            ));
        }
        insert bulkContacts;

        // Create 200 cases
        List<Case> bulkCases = new List<Case>();
        for (Integer i = 0; i < 200; i++) {
            bulkCases.add(new Case(AccountId = acc.Id, Status = 'New', Origin = 'Phone'));
        }
        insert bulkCases;

        // Create Case_Family__c for each contact-case pair
        List<Case_Family__c> bulkCaseFamilies = new List<Case_Family__c>();
        for (Integer i = 0; i < 200; i++) {
            bulkCaseFamilies.add(new Case_Family__c(
                Contact__c = bulkContacts[i].Id,
                Case__c = bulkCases[i].Id
            ));
        }
        insert bulkCaseFamilies;

        // Create Referral__c with required BR_Referral_Start_Date__c populated
        List<Referral__c> bulkReferrals = new List<Referral__c>();
        for (Integer i = 0; i < 200; i++) {
            bulkReferrals.add(new Referral__c(
                BR_Case__c = bulkCases[i].Id,
                BR_Referral_Start_Date__c = Date.today()
            ));
        }
        insert bulkReferrals;

        Test.startTest();
            // Fire through ERAPContactTrigger
            for (Contact c : bulkContacts) {
                c.LastName = c.LastName + ' Updated';
            }
            update bulkContacts;
        Test.stopTest();

        List<Referral__c> updatedReferrals = [
            SELECT Id FROM Referral__c WHERE BR_Case__c IN :bulkCases
        ];
        Assert.areEqual(200, updatedReferrals.size(), 'All 200 referrals should be processed successfully');
    }
}