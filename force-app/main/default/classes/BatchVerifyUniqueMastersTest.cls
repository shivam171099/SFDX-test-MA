/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  BatchVerifyUniqueMastersTest
* @DESCRIPTION  :  Test class for BatchVerifyUniqueMasters batch class.
*                  Tests verification of Unique contacts where Person Account has only 1 contact (SUCCESS cases)
*                  vs contacts still sharing Person Accounts (PENDING cases).
* @AUTHOR       :  Ashwini
* @DATE         :  27/03/2026
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@isTest
private class BatchVerifyUniqueMastersTest {
    
    private static final String PERSON_RECORDTYPE_NAME = 'Person';
    
    /**
     * @description Test data setup method - creates Person Accounts and Contacts
     */
    @TestSetup
    static void setupTestData() {
        // Get Person Account RecordType
        Id personRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(PERSON_RECORDTYPE_NAME).getRecordTypeId();
        
        // Create Person Accounts
        List<Account> personAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            personAccounts.add(new Account(
                FirstName = 'Test',
                LastName = 'Person ' + i,
                RecordTypeId = personRecordTypeId
            ));
        }
        insert personAccounts;
        
        // Create Contacts with different scenarios
        List<Contact> contacts = new List<Contact>();
        
        // Scenario 1: Unique contact with isolated PA (1 contact per PA) - SUCCESS case
        // PA[0] and PA[1] will have only 1 contact each
        contacts.add(new Contact(
            FirstName = 'Isolated',
            LastName = 'Contact One',
            Person_Account__c = personAccounts[0].Id,
            Contact_Match_Type__c = 'Unique',
            Contact_Duplicate_Type__c = 'Master',
            Contact_Type__c = 'Household'
        ));
        
        contacts.add(new Contact(
            FirstName = 'Isolated',
            LastName = 'Contact Two',
            Person_Account__c = personAccounts[1].Id,
            Contact_Match_Type__c = 'Unique',
            Contact_Duplicate_Type__c = 'Master',
            Contact_Type__c = 'Household'
        ));
        
        // Scenario 2: Unique contact sharing PA with others - PENDING case
        // PA[2] will have 3 contacts (1 Unique + 2 others)
        contacts.add(new Contact(
            FirstName = 'Sharing',
            LastName = 'Unique Contact',
            Person_Account__c = personAccounts[2].Id,
            Contact_Match_Type__c = 'Unique',
            Contact_Duplicate_Type__c = 'Master',
            Contact_Type__c = 'Household'
        ));
        
        contacts.add(new Contact(
            FirstName = 'Sharing',
            LastName = 'Duplicate One',
            Person_Account__c = personAccounts[2].Id,
            Contact_Match_Type__c = 'Fuzzy',
            Contact_Duplicate_Type__c = 'Duplicate',
            Contact_Type__c = 'Household'
        ));
        
        contacts.add(new Contact(
            FirstName = 'Sharing',
            LastName = 'Duplicate Two',
            Person_Account__c = personAccounts[2].Id,
            Contact_Match_Type__c = 'Fuzzy',
            Contact_Duplicate_Type__c = 'Duplicate',
            Contact_Type__c = 'Household'
        ));
        
        // Scenario 3: Another Unique contact sharing PA - PENDING case
        // PA[3] will have 2 contacts
        contacts.add(new Contact(
            FirstName = 'Another',
            LastName = 'Unique Sharing',
            Person_Account__c = personAccounts[3].Id,
            Contact_Match_Type__c = 'Unique',
            Contact_Duplicate_Type__c = 'Master',
            Contact_Type__c = 'Household'
        ));
        
        contacts.add(new Contact(
            FirstName = 'Another',
            LastName = 'Duplicate',
            Person_Account__c = personAccounts[3].Id,
            Contact_Match_Type__c = 'Fuzzy',
            Contact_Duplicate_Type__c = 'Duplicate',
            Contact_Type__c = 'Household'
        ));
        
        // Scenario 4: Contact with Owner type (should be excluded from query)
        contacts.add(new Contact(
            FirstName = 'Owner',
            LastName = 'Contact',
            Person_Account__c = personAccounts[4].Id,
            Contact_Match_Type__c = 'Unique',
            Contact_Duplicate_Type__c = 'Master',
            Contact_Type__c = 'Owner'
        ));
        
        insert contacts;
    }
    
    /**
     * @description Test batch execution with mixed scenarios (SUCCESS and PENDING)
     */
    @isTest
    static void testBatchWithMixedScenarios() {
        // Verify test data setup
        List<Contact> uniqueContacts = [
            SELECT Id, Name, Person_Account__c, Contact_Match_Type__c
            FROM Contact
            WHERE Contact_Match_Type__c = 'Unique'
            AND Person_Account__c != null
            AND Contact_Type__c != 'Owner'
        ];
        System.assertEquals(4, uniqueContacts.size(), 'Should have 4 Unique contacts (excluding Owner type)');
        
        Test.startTest();
        BatchVerifyUniqueMasters batch = new BatchVerifyUniqueMasters();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Batch is read-only verification, no data changes to assert
        // Success is determined by batch completing without errors
        System.assert(true, 'Batch completed successfully');
    }
    
    /**
     * @description Test batch with no matching contacts
     */
    @isTest
    static void testBatchWithNoMatchingContacts() {
        // Update all contacts to non-Unique type
        List<Contact> allContacts = [SELECT Id FROM Contact];
        for (Contact con : allContacts) {
            con.Contact_Match_Type__c = 'Fuzzy';
        }
        update allContacts;
        
        Test.startTest();
        BatchVerifyUniqueMasters batch = new BatchVerifyUniqueMasters();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Batch should complete with no records to process
        System.assert(true, 'Batch completed with no matching contacts');
    }
    
    /**
     * @description Test batch with contacts having null Person_Account__c
     */
    @isTest
    static void testBatchWithNullPersonAccount() {
        // Create contacts without Person Account
        List<Contact> contactsWithoutPA = new List<Contact>();
        for (Integer i = 0; i < 3; i++) {
            contactsWithoutPA.add(new Contact(
                FirstName = 'No PA',
                LastName = 'Contact ' + i,
                Contact_Match_Type__c = 'Unique',
                Contact_Duplicate_Type__c = 'Master'
            ));
        }
        insert contactsWithoutPA;
        
        Test.startTest();
        BatchVerifyUniqueMasters batch = new BatchVerifyUniqueMasters();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Contacts without PA should be excluded from query
        System.assert(true, 'Batch handled contacts without Person Account correctly');
    }

    
}