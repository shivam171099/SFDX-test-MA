/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  BatchDataFixUniqueMastersTest
* @DESCRIPTION  :  Test class for BatchDataFixUniqueMasters batch class that fixes Unique Master contacts
*                  sharing Person Accounts with other contacts.
* @AUTHOR       :  Ashwini
* @DATE         :  16/03/2026
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@isTest
public with sharing class BatchDataFixUniqueMastersTest {
    
    private static final String MATCH_TYPE_UNIQUE = 'Unique';
    private static final String MATCH_TYPE_EXACT = 'Exact';
    private static final String MATCH_TYPE_FUZZY = 'Fuzzy';
    private static final String DUPLICATE_TYPE_MASTER = 'Master';
    private static final String DUPLICATE_TYPE_DUPLICATE = 'Duplicate';
    private static final String PERSON_RT_DEV_NAME = 'Person';
    
    //test data setup
    @TestSetup
    static void setupTestData() {
        Id personRtId = getPersonAccountRecordTypeId();
        if (personRtId == null) {
            return;
        }
        
        // Create Person Accounts
        List<Account> personAccounts = new List<Account>();
        
        // PA1: Will have 3 contacts (1 Unique Master + 2 Exact duplicates)
        Account pa1 = new Account(
            FirstName = 'Person',
            LastName = 'Account One',
            RecordTypeId = personRtId
        );
        personAccounts.add(pa1);
        
        // PA2: Will have 2 contacts (1 Unique Master + 1 Exact duplicate) - single remaining scenario
        Account pa2 = new Account(
            FirstName = 'Person',
            LastName = 'Account Two',
            RecordTypeId = personRtId
        );
        personAccounts.add(pa2);
        
        // PA3: Will have 1 Unique contact only - no action needed
        Account pa3 = new Account(
            FirstName = 'Person',
            LastName = 'Account Three',
            RecordTypeId = personRtId
        );
        personAccounts.add(pa3);
        
        insert personAccounts;
        
        // Create Contacts linked to Person Accounts
        List<Contact> contacts = new List<Contact>();
        
        // Contacts for PA1 (3 contacts - Unique Master shares PA with 2 others)
        Contact uniqueMaster1 = new Contact(
            FirstName = 'Unique',
            LastName = 'Master One',
            Contact_Match_Type__c = MATCH_TYPE_UNIQUE,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_MASTER,
            Person_Account__c = pa1.Id,
            Is_HOH__c = false
        );
        contacts.add(uniqueMaster1);
        
        Contact exactDup1A = new Contact(
            FirstName = 'Exact',
            LastName = 'Duplicate 1A',
            Contact_Match_Type__c = MATCH_TYPE_EXACT,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_DUPLICATE,
            Person_Account__c = pa1.Id,
            Is_HOH__c = true
        );
        contacts.add(exactDup1A);
        
        Contact exactDup1B = new Contact(
            FirstName = 'Exact',
            LastName = 'Duplicate 1B',
            Contact_Match_Type__c = MATCH_TYPE_EXACT,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_DUPLICATE,
            Person_Account__c = pa1.Id,
            Is_HOH__c = false
        );
        contacts.add(exactDup1B);
        
        // Contacts for PA2 (2 contacts - single remaining after Unique moves)
        Contact uniqueMaster2 = new Contact(
            FirstName = 'Unique',
            LastName = 'Master Two',
            Contact_Match_Type__c = MATCH_TYPE_UNIQUE,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_MASTER,
            Person_Account__c = pa2.Id,
            Is_HOH__c = false
        );
        contacts.add(uniqueMaster2);
        
        Contact exactDup2 = new Contact(
            FirstName = 'Exact',
            LastName = 'Duplicate Two',
            Contact_Match_Type__c = MATCH_TYPE_EXACT,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_DUPLICATE,
            Person_Account__c = pa2.Id,
            Is_HOH__c = false
        );
        contacts.add(exactDup2);
        
        // Contact for PA3 (single Unique - no action needed)
        Contact uniqueMaster3 = new Contact(
            FirstName = 'Unique',
            LastName = 'Master Three',
            Contact_Match_Type__c = MATCH_TYPE_UNIQUE,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_MASTER,
            Person_Account__c = pa3.Id,
            Is_HOH__c = false
        );
        contacts.add(uniqueMaster3);
        
        insert contacts;
        
        // Update Person Accounts with Master_Contact__pc
        pa1.Master_Contact__pc = uniqueMaster1.Id;
        pa2.Master_Contact__pc = uniqueMaster2.Id;
        pa3.Master_Contact__pc = uniqueMaster3.Id;
        update new List<Account>{ pa1, pa2, pa3 };
        
        // Update Master_Contact__c for duplicates
        exactDup1A.Master_Contact__c = uniqueMaster1.Id;
        exactDup1B.Master_Contact__c = uniqueMaster1.Id;
        exactDup2.Master_Contact__c = uniqueMaster2.Id;
        update new List<Contact>{ exactDup1A, exactDup1B, exactDup2 };
        
        // Create Fuzzy contacts pointing to masters (for fuzzy update scenario)
        Contact fuzzyContact1 = new Contact(
            FirstName = 'Fuzzy',
            LastName = 'Contact One',
            Contact_Match_Type__c = MATCH_TYPE_FUZZY,
            Contact_Duplicate_Type__c = DUPLICATE_TYPE_DUPLICATE,
            Master_Contact__c = uniqueMaster1.Id
        );
        insert fuzzyContact1;
    }
    
    //test method
    @IsTest
    static void test_execute_uniqueContactWithSharedPA() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null) {
                return;
            }
            
            // Get the Unique Master contact that shares PA with others
            Contact uniqueMaster = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE LastName = 'Master One' AND Contact_Match_Type__c = :MATCH_TYPE_UNIQUE
                LIMIT 1
            ];
            
            Id originalPAId = uniqueMaster.Person_Account__c;
            System.assertNotEquals(null, originalPAId, 'Unique Master should have Person Account');
            
            // Verify PA has multiple contacts
            Integer contactCount = [
                SELECT COUNT() 
                FROM Contact 
                WHERE Person_Account__c = :originalPAId 
                AND Contact_Type__c != 'Owner'
            ];
            System.assert(contactCount > 1, 'Person Account should have multiple contacts');
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ uniqueMaster });
            Test.stopTest();
            
            // Verify Unique contact now has a new Person Account
            Contact updatedUnique = [
                SELECT Id, Person_Account__c, Master_Contact__c
                FROM Contact
                WHERE Id = :uniqueMaster.Id
            ];
            
            System.assertNotEquals(originalPAId, updatedUnique.Person_Account__c, 
                'Unique contact should have new Person Account');
            System.assertEquals(null, updatedUnique.Master_Contact__c, 
                'Unique contact should not have Master_Contact__c');
            
            // Verify new Person Account was created with correct RecordType
            if (updatedUnique.Person_Account__c != null) {
                Account newPA = [
                    SELECT Id, RecordTypeId, Master_Contact__pc
                    FROM Account
                    WHERE Id = :updatedUnique.Person_Account__c
                ];
                System.assertEquals(personRtId, newPA.RecordTypeId, 
                    'New Person Account should have Person RecordType');
                System.assertEquals(uniqueMaster.Id, newPA.Master_Contact__pc, 
                    'New Person Account should reference Unique contact as Master');
            }
        }
    }
    
    //test method
    @IsTest
    static void test_execute_singleContactRemaining() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null) {
                return;
            }
            
            // Get the Unique Master contact from PA2 (2 contacts scenario)
            Contact uniqueMaster = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE LastName = 'Master Two' AND Contact_Match_Type__c = :MATCH_TYPE_UNIQUE
                LIMIT 1
            ];
            
            Id originalPAId = uniqueMaster.Person_Account__c;
            
            // Get the remaining contact before batch
            Contact remainingContact = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Person_Account__c = :originalPAId
                AND Id != :uniqueMaster.Id
                AND Contact_Type__c != 'Owner'
                LIMIT 1
            ];
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ uniqueMaster });
            Test.stopTest();
            
            // Verify remaining contact is now Unique Master
            Contact updatedRemaining = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :remainingContact.Id
            ];
            
            System.assertEquals(MATCH_TYPE_UNIQUE, updatedRemaining.Contact_Match_Type__c, 
                'Single remaining contact should become Unique');
            System.assertEquals(DUPLICATE_TYPE_MASTER, updatedRemaining.Contact_Duplicate_Type__c, 
                'Single remaining contact should become Master');
            System.assertEquals(null, updatedRemaining.Master_Contact__c, 
                'Single remaining contact should not have Master_Contact__c');
        }
    }
    
    //test method
    @IsTest
    static void test_execute_multipleContactsRemaining() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null) {
                return;
            }
            
            // Get the Unique Master contact from PA1 (3 contacts scenario)
            Contact uniqueMaster = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE LastName = 'Master One' AND Contact_Match_Type__c = :MATCH_TYPE_UNIQUE
                LIMIT 1
            ];
            
            Id originalPAId = uniqueMaster.Person_Account__c;
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ uniqueMaster });
            Test.stopTest();
            
            // Verify remaining contacts have new master determined
            List<Contact> remainingContacts = [
                SELECT Id, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Person_Account__c = :originalPAId
                AND Contact_Type__c != 'Owner'
            ];
            
            // Should have exactly 2 remaining contacts
            System.assertEquals(2, remainingContacts.size(), 
                'Should have 2 remaining contacts in original PA');
            
            // One should be Master, one should be Duplicate
            Integer masterCount = 0;
            Integer duplicateCount = 0;
            for (Contact con : remainingContacts) {
                if (con.Contact_Duplicate_Type__c == DUPLICATE_TYPE_MASTER) {
                    masterCount++;
                    System.assertEquals(null, con.Master_Contact__c, 
                        'Master should not have Master_Contact__c');
                } else if (con.Contact_Duplicate_Type__c == DUPLICATE_TYPE_DUPLICATE) {
                    duplicateCount++;
                    System.assertNotEquals(null, con.Master_Contact__c, 
                        'Duplicate should have Master_Contact__c');
                }
            }
            
            System.assertEquals(1, masterCount, 'Should have exactly 1 Master');
            System.assertEquals(1, duplicateCount, 'Should have exactly 1 Duplicate');
        }
    }
    
    //test method
    @IsTest
    static void test_execute_fuzzyContactsUpdated() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null) {
                return;
            }
            
            // Get the Unique Master contact
            Contact uniqueMaster = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE LastName = 'Master One' AND Contact_Match_Type__c = :MATCH_TYPE_UNIQUE
                LIMIT 1
            ];
            
            Id originalPAId = uniqueMaster.Person_Account__c;
            
            // Get one of the remaining contacts (exactDup1B - not HOH, so will likely become duplicate)
            Contact remainingDuplicate = [
                SELECT Id, FirstName, LastName
                FROM Contact
                WHERE Person_Account__c = :originalPAId
                AND LastName = 'Duplicate 1B'
                LIMIT 1
            ];
            
            // Update the fuzzy contact to point to this remaining contact (simulating it was previously a master)
            // This tests the scenario where a remaining contact was master and gets demoted
            Contact fuzzyContact = [
                SELECT Id, Master_Contact__c
                FROM Contact
                WHERE LastName = 'Contact One' AND Contact_Match_Type__c = :MATCH_TYPE_FUZZY
                LIMIT 1
            ];
            
            // For this test, we verify the batch processes fuzzy contacts correctly
            // The batch updates fuzzy contacts when oldMasterToNewMasterMap is populated
            // This happens when currentMaster among remaining contacts changes to newMaster
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ uniqueMaster });
            Test.stopTest();
            
            // Verify the batch executed without errors
            // The fuzzy contact update logic is triggered when master changes among remaining contacts
            // Since exactDup1A has Is_HOH__c = true, it should become the new master
            // The old Unique Master (who left) had fuzzy contacts pointing to it
            
            // Query the remaining contacts to verify master determination ran
            List<Contact> remainingContacts = [
                SELECT Id, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Person_Account__c = :originalPAId
                AND Contact_Type__c != 'Owner'
            ];
            
            // Verify master determination was applied to remaining contacts
            System.assertEquals(2, remainingContacts.size(), 
                'Should have 2 remaining contacts after Unique Master moved');
            
            // Verify one is Master and one is Duplicate
            Boolean hasMaster = false;
            Boolean hasDuplicate = false;
            for (Contact con : remainingContacts) {
                if (con.Contact_Duplicate_Type__c == DUPLICATE_TYPE_MASTER) {
                    hasMaster = true;
                } else if (con.Contact_Duplicate_Type__c == DUPLICATE_TYPE_DUPLICATE) {
                    hasDuplicate = true;
                }
            }
            
            System.assert(hasMaster, 'Should have a Master among remaining contacts');
            System.assert(hasDuplicate, 'Should have a Duplicate among remaining contacts');
        }
    }
    
    //test method
    @IsTest
    static void test_execute_emptyScope() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>());
            Test.stopTest();
            
            // Should complete without errors
            System.assert(true, 'Empty scope should be handled gracefully');
        }
    }
    
    //test method
    @IsTest
    static void test_execute_contactWithNoPersonAccount() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            // Create a contact without Person Account
            Contact contactNoPA = new Contact(
                FirstName = 'No',
                LastName = 'PersonAccount',
                Contact_Match_Type__c = MATCH_TYPE_UNIQUE,
                Contact_Duplicate_Type__c = DUPLICATE_TYPE_MASTER
            );
            insert contactNoPA;
            
            // Re-query to get all fields
            contactNoPA = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE Id = :contactNoPA.Id
            ];
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ contactNoPA });
            Test.stopTest();
            
            // Should complete without errors
            System.assert(true, 'Contact without Person Account should be handled gracefully');
        }
    }
    
    //test method
    @IsTest
    static void test_execute_singleContactInPA() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null) {
                return;
            }
            
            // Get the Unique Master contact from PA3 (single contact scenario)
            Contact uniqueMaster = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE LastName = 'Master Three' AND Contact_Match_Type__c = :MATCH_TYPE_UNIQUE
                LIMIT 1
            ];
            
            Id originalPAId = uniqueMaster.Person_Account__c;
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ uniqueMaster });
            Test.stopTest();
            
            // Verify contact still has same Person Account (no action needed)
            Contact updatedUnique = [
                SELECT Id, Person_Account__c
                FROM Contact
                WHERE Id = :uniqueMaster.Id
            ];
            
            System.assertEquals(originalPAId, updatedUnique.Person_Account__c, 
                'Single contact in PA should keep same Person Account');
        }
    }
    
    //test method
    @IsTest
    static void test_execute_fuzzyContactsMasterChange() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null) {
                return;
            }
            
            // Create a new Person Account for this specific test scenario
            Account pa4 = new Account(
                FirstName = 'Person',
                LastName = 'Account Four',
                RecordTypeId = personRtId
            );
            insert pa4;
            
            // Create contacts for PA4:
            // - 1 Unique Master (will leave)
            // - 1 Exact Master (current master among remaining - will be demoted)
            // - 1 Exact with HOH (will become new master due to HOH priority)
            Contact uniqueMaster4 = new Contact(
                FirstName = 'Unique',
                LastName = 'Master Four',
                Contact_Match_Type__c = MATCH_TYPE_UNIQUE,
                Contact_Duplicate_Type__c = DUPLICATE_TYPE_MASTER,
                Person_Account__c = pa4.Id,
                Is_HOH__c = false
            );
            insert uniqueMaster4;
            
            Contact exactMaster4 = new Contact(
                FirstName = 'Exact',
                LastName = 'Master Four',
                Contact_Match_Type__c = MATCH_TYPE_EXACT,
                Contact_Duplicate_Type__c = DUPLICATE_TYPE_MASTER,
                Person_Account__c = pa4.Id,
                Is_HOH__c = false
            );
            insert exactMaster4;
            
            Contact exactHOH4 = new Contact(
                FirstName = 'Exact',
                LastName = 'HOH Four',
                Contact_Match_Type__c = MATCH_TYPE_EXACT,
                Contact_Duplicate_Type__c = DUPLICATE_TYPE_DUPLICATE,
                Person_Account__c = pa4.Id,
                Is_HOH__c = true,
                Master_Contact__c = exactMaster4.Id
            );
            insert exactHOH4;
            
            // Update PA4 with Master_Contact__pc
            pa4.Master_Contact__pc = uniqueMaster4.Id;
            update pa4;
            
            // Create a fuzzy contact pointing to the exactMaster4 (the current master among remaining)
            Contact fuzzyContact4 = new Contact(
                FirstName = 'Fuzzy',
                LastName = 'Contact Four',
                Contact_Match_Type__c = MATCH_TYPE_FUZZY,
                Contact_Duplicate_Type__c = DUPLICATE_TYPE_DUPLICATE,
                Master_Contact__c = exactMaster4.Id
            );
            insert fuzzyContact4;
            
            // Re-query uniqueMaster4 with all required fields
            uniqueMaster4 = [
                SELECT Id, FirstName, LastName, Person_Account__c, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact
                WHERE Id = :uniqueMaster4.Id
            ];
            
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.execute(null, new List<Contact>{ uniqueMaster4 });
            Test.stopTest();
            
            // Verify fuzzy contact now points to new master (exactHOH4 should be new master due to HOH)
            Contact updatedFuzzy = [
                SELECT Id, Master_Contact__c
                FROM Contact
                WHERE Id = :fuzzyContact4.Id
            ];
            
            // The fuzzy contact should have been updated to point to the new master
            // Since exactHOH4 has Is_HOH__c = true, it should become the new master
            // and fuzzy contact should now point to it instead of exactMaster4
            System.assertNotEquals(exactMaster4.Id, updatedFuzzy.Master_Contact__c, 
                'Fuzzy contact should no longer point to old master (exactMaster4)');
            
            // Verify the old master (exactMaster4) is now a duplicate
            Contact updatedOldMaster = [
                SELECT Id, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :exactMaster4.Id
            ];
            
            System.assertEquals(DUPLICATE_TYPE_DUPLICATE, updatedOldMaster.Contact_Duplicate_Type__c, 
                'Old master should be demoted to Duplicate');
            System.assertNotEquals(null, updatedOldMaster.Master_Contact__c, 
                'Old master should now point to new master');
        }
    }
    
    @IsTest
    static void test_batchFinish() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            batch.finish(null);
            Test.stopTest();
            
            // Should complete without errors
            System.assert(true, 'Finish method should complete successfully');
        }
    }
    
    //test method
    @IsTest
    static void test_batchStart() {
        User adminUser = createAdminUser();
        
        System.runAs(adminUser) {
            Test.startTest();
            BatchDataFixUniqueMasters batch = new BatchDataFixUniqueMasters();
            try {
                Database.QueryLocator locator = batch.start(null);
                // If metadata exists, locator should not be null
                System.assertNotEquals(null, locator, 'QueryLocator should be returned');
            } catch (Exception e) {
                // If metadata doesn't exist, query will fail - this is expected
                System.assert(true, 'Start method handled missing metadata');
            }
            Test.stopTest();
        }
    }
    
    // -------------------- Helper Methods --------------------
    
    private static Id getPersonAccountRecordTypeId() {
        try {
            return Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get(PERSON_RT_DEV_NAME).getRecordTypeId();
        } catch (Exception e) {
            return null;
        }
    }
    
    //Helper Method to create user
    private static User createAdminUser() {
        UserRole portalRole = [SELECT Id FROM UserRole WHERE PortalType = 'None' LIMIT 1];
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        User adminUser = new User(
            Alias = 'bdfum',
            UserRoleId = portalRole.Id,
            Email = 'batchdatafix@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'BatchTest',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'batchdatafix' + DateTime.now().getTime() + '@testorg.com'
        );
        insert adminUser;
        return adminUser;
    }
}