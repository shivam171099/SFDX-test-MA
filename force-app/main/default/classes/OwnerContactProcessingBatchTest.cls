/**
 * @description Test class for OwnerContactProcessingBatch
 *              Tests the batch class that processes Owner contacts and manages person accounts
 * @date 2026-03-09
 */
@isTest
private class OwnerContactProcessingBatchTest {
  
    /**
     * @description Creates a System Administrator user for System.runAs().
     * @return User inserted test user
     */
    private static User createSysAdminUser() {
        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name = 'System Administrator'
            LIMIT 1
        ];

        User u = new User(
            ProfileId = p.Id,
            Username = 'owner-batch-test+' + String.valueOf(DateTime.now().getTime()) + '@example.com',
            Email = 'owner-batch-test@example.com',
            LastName = 'BatchTester',
            Alias = 'obtt',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert u;
        return u;
    }

    /**
     * @description Gets the Person Account record type Id (org must have Person Accounts enabled).
     * @return Id Person Account RecordTypeId
     */
    private static Id getPersonAccountRecordTypeId() {
        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Account'
              AND IsPersonType = true
            LIMIT 1
        ];
        return rt.Id;
    }

    /**
     * @description Creates a Person Account for testing.
     * @param lastName Person Account last name
     * @return Account inserted Person Account
     */
    private static Account createPersonAccount(String lastName) {
        Account pa = new Account(
            RecordTypeId = getPersonAccountRecordTypeId(),
            LastName = lastName
        );
        insert pa;
        return pa;
    }

    /**
     * @description Creates a Contact with the minimal required fields plus custom fields used by the batch.
     * @param lastName Contact last name
     * @param contactType Value for Contact_Type__c (e.g., 'Owner')
     * @param personAccountId Value for Person_Account__c (nullable)
     * @param dupType Value for Contact_Duplicate_Type__c (nullable)
     * @param matchType Value for Contact_Match_Type__c (nullable)
     * @param masterContactId Value for Master_Contact__c (nullable)
     * @return Contact inserted contact
     */
    private static Contact createTestContact(
        String lastName,
        String contactType,
        Id personAccountId,
        String dupType,
        String matchType,
        Id masterContactId
    ) {
        Contact c = new Contact(
            LastName = lastName,
            Contact_Type__c = contactType,
            Person_Account__c = personAccountId,
            Contact_Duplicate_Type__c = dupType,
            Contact_Match_Type__c = matchType,
            Master_Contact__c = masterContactId
        );
        insert c;
        return c;
    }

    /**
     * @description Verifies: Owner contact without Person_Account__c gets fields cleared.
     * Uses System.runAs() to exercise WITH USER_MODE queries in user context.
     */
    @IsTest
    static void testClearsOwnerWithoutPersonAccount() {
        User admin = createSysAdminUser();

        System.runAs(admin) {
            // Arrange: create a "master" contact to reference, and an Owner contact with fields populated.
            Contact master = createTestContact('MasterRef', 'Household', null, null, null, null);
            Contact ownerNoPA = createTestContact(
                'OwnerNoPA',
                'Owner',
                null,
                'Duplicate',
                'Exact',
                master.Id
            );

            // Act
            Test.startTest();
            Database.executeBatch(new OwnerContactProcessingBatch(), 200);
            Test.stopTest();

            // Assert
            Contact reloaded = [
                SELECT Person_Account__c, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :ownerNoPA.Id
            ];
            System.assertEquals(null, reloaded.Person_Account__c, 'Person_Account__c should be cleared.');
            System.assertEquals(null, reloaded.Contact_Match_Type__c, 'Contact_Match_Type__c should be cleared.');
            System.assertEquals(null, reloaded.Contact_Duplicate_Type__c, 'Contact_Duplicate_Type__c should be cleared.');
            System.assertEquals(null, reloaded.Master_Contact__c, 'Master_Contact__c should be cleared.');
        }
    }

    /**
     * @description Verifies: If a Person Account has only Owner contacts (per Person_Account__c),
     * the batch clears Owner fields and deletes the Person Account.
     * Uses System.runAs() to run the batch.
     */
    @IsTest
    static void testDeletesPersonAccountWhenOnlyOwners() {
        User admin = createSysAdminUser();

        System.runAs(admin) {
            // Arrange: create person account and only Owner contacts referencing it.
            Account pa = createPersonAccount('PA_OnlyOwners');
            Contact owner1 = createTestContact('Owner1', 'Owner', pa.Id, 'Master', 'Unique', null);
            Contact owner2 = createTestContact('Owner2', 'Owner', pa.Id, 'Master', 'Unique', null);

            // Act
            Test.startTest();
            Database.executeBatch(new OwnerContactProcessingBatch(), 200);
            Test.stopTest();

            // Assert: owners cleared
            List<Contact> owners = [
                SELECT Person_Account__c, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id IN :new List<Id>{ owner1.Id, owner2.Id }
            ];
            for (Contact c : owners) {
                System.assertEquals(null, c.Person_Account__c, 'Owner Person_Account__c should be cleared.');
                System.assertEquals(null, c.Contact_Match_Type__c, 'Owner Contact_Match_Type__c should be cleared.');
                System.assertEquals(null, c.Contact_Duplicate_Type__c, 'Owner Contact_Duplicate_Type__c should be cleared.');
                System.assertEquals(null, c.Master_Contact__c, 'Owner Master_Contact__c should be cleared.');
            }

            // Assert: person account deleted (ALL ROWS to see soft-deleted record)
            Account deletedPA = [
                SELECT IsDeleted
                FROM Account
                WHERE Id = :pa.Id
                ALL ROWS
            ];
            System.assertEquals(true, deletedPA.IsDeleted, 'Person Account should be deleted.');
        }
    }

    /**
     * @description Verifies: If a Person Account has at least one non-Owner contact,
     * and the Owner is NOT marked as 'Master', the batch clears only the Owner fields
     * and does not delete the Person Account or modify the non-Owner contact.
     * Uses System.runAs() to run the batch.
     */
    @IsTest
    static void testNonOwnerExistsOwnerNotMasterDoesNotDeletePA() {
        User admin = createSysAdminUser();

        System.runAs(admin) {
            // Arrange
            Account pa = createPersonAccount('PA_WithNonOwner');
            Contact ownerA = createTestContact('OwnerA', 'Owner', pa.Id, 'Duplicate', 'Exact', null);
            Contact ownerB = createTestContact('OwnerB', 'Owner', pa.Id, 'Master', 'Exact', null);
            Contact nonOwner = createTestContact('NonOwner1', 'Household', pa.Id, 'Duplicate', 'Exact', null);

            // Act
            Test.startTest();
            Database.executeBatch(new OwnerContactProcessingBatch(), 200);
            Test.stopTest();

            // Assert: owners cleared
            List<Contact> owners = [
                SELECT Person_Account__c, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id IN :new List<Id>{ ownerA.Id, ownerB.Id }
            ];
            for (Contact c : owners) {
                System.assertEquals(null, c.Person_Account__c, 'Owner Person_Account__c should be cleared.');
                System.assertEquals(null, c.Contact_Match_Type__c, 'Owner Contact_Match_Type__c should be cleared.');
                System.assertEquals(null, c.Contact_Duplicate_Type__c, 'Owner Contact_Duplicate_Type__c should be cleared.');
                System.assertEquals(null, c.Master_Contact__c, 'Owner Master_Contact__c should be cleared.');
            }

            // Assert: non-owner unchanged (batch should not update it in this branch)
            Contact nonOwnerReloaded = [
                SELECT Person_Account__c, Contact_Type__c, Contact_Duplicate_Type__c, Contact_Match_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :nonOwner.Id
            ];
            System.assertEquals(pa.Id, nonOwnerReloaded.Person_Account__c, 'Non-owner should keep Person_Account__c.');
            System.assertEquals('Household', nonOwnerReloaded.Contact_Type__c, 'Non-owner type should be unchanged.');

            // Assert: person account not deleted
            Account paReloaded = [
                SELECT IsDeleted
                FROM Account
                WHERE Id = :pa.Id
                ALL ROWS
            ];
            System.assertEquals(false, paReloaded.IsDeleted, 'Person Account should not be deleted.');
        }
        
    }
    
    /**
     * @description Verifies: When the Owner contact is the Master and exactly one non-Owner exists,
     * the batch transfers the person account master to the non-Owner and marks it as Unique/Master.
     * Uses System.runAs() to run the batch.
     */
    @IsTest
    static void testTransfersPersonAccountToNewMaster_SingleNonOwner() {
        User admin = createSysAdminUser();

        System.runAs(admin) {
            // Arrange
            Account pa = createPersonAccount('PA_Transfer_Single');

            // Owner is the master (must be the only Owner for this PA to guarantee this branch is hit)
            Contact ownerMaster = createTestContact('OwnerMaster', 'Owner', pa.Id, 'Master', 'Exact', null);

            // Exactly one non-owner contact on the same person account
            Contact nonOwner = createTestContact('NonOwnerOnly', 'Household', pa.Id, 'Duplicate', 'Exact', null);

            // Act
            Test.startTest();
            Database.executeBatch(new OwnerContactProcessingBatch(), 200);
            Test.stopTest();

            // Assert: Owner cleared
            Contact ownerReloaded = [
                SELECT Person_Account__c, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :ownerMaster.Id
            ];
            System.assertEquals(null, ownerReloaded.Person_Account__c);
            System.assertEquals(null, ownerReloaded.Contact_Match_Type__c);
            System.assertEquals(null, ownerReloaded.Contact_Duplicate_Type__c);
            System.assertEquals(null, ownerReloaded.Master_Contact__c);

            // Assert: non-owner becomes Master + Unique, with no Master_Contact__c
            Contact nonOwnerReloaded = [
                SELECT Person_Account__c, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :nonOwner.Id
            ];
            System.assertEquals(pa.Id, nonOwnerReloaded.Person_Account__c, 'Non-owner should remain tied to PA.');
            System.assertEquals('Master', nonOwnerReloaded.Contact_Duplicate_Type__c, 'Non-owner should become Master.');
            System.assertEquals('Unique', nonOwnerReloaded.Contact_Match_Type__c, 'Non-owner should become Unique.');
            System.assertEquals(null, nonOwnerReloaded.Master_Contact__c, 'Master contact should not point to itself.');

            // Assert: Person Account master contact updated
            Account paReloaded = [
                SELECT Master_Contact__pc, IsDeleted
                FROM Account
                WHERE Id = :pa.Id
                ALL ROWS
            ];
            System.assertEquals(false, paReloaded.IsDeleted, 'PA should not be deleted in this branch.');
            System.assertEquals(nonOwner.Id, paReloaded.Master_Contact__pc, 'PA should point to new master contact.');
        }
    }

    /**
     * @description Verifies: When the Owner contact is the Master and multiple non-Owners exist,
     * the batch sets one non-Owner as Master and the rest as Duplicates pointing to it, and updates
     * the person account Master_Contact__pc accordingly.
     * Uses System.runAs() to run the batch.
     */
    @IsTest
    static void testTransfersPersonAccountToNewMaster_MultipleNonOwners() {
        User admin = createSysAdminUser();

        System.runAs(admin) {
            // Arrange
            Account pa = createPersonAccount('PA_Transfer_Multi');

            // Single Owner master to guarantee this branch is evaluated before processedPersonAccounts skips it
            Contact ownerMaster = createTestContact('OwnerMaster2', 'Owner', pa.Id, 'Master', 'Exact', null);

            // Multiple non-owners on the same PA
            Contact nonOwner1 = createTestContact('NonOwnerA', 'Household', pa.Id, 'Duplicate', 'Exact', null);
            Contact nonOwner2 = createTestContact('NonOwnerB', 'Household', pa.Id, 'Duplicate', 'Exact', null);
            Contact nonOwner3 = createTestContact('NonOwnerC', 'Household', pa.Id, 'Duplicate', 'Exact', null);

            // Act
            Test.startTest();
            Database.executeBatch(new OwnerContactProcessingBatch(), 200);
            Test.stopTest();

            // Assert: Owner cleared
            Contact ownerReloaded = [
                SELECT Person_Account__c, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id = :ownerMaster.Id
            ];
            System.assertEquals(null, ownerReloaded.Person_Account__c);
            System.assertEquals(null, ownerReloaded.Contact_Match_Type__c);
            System.assertEquals(null, ownerReloaded.Contact_Duplicate_Type__c);
            System.assertEquals(null, ownerReloaded.Master_Contact__c);

            // Reload non-owners and identify which one was selected as new master
            List<Contact> reloadedNonOwners = [
                SELECT Id, Person_Account__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact
                WHERE Id IN :new List<Id>{ nonOwner1.Id, nonOwner2.Id, nonOwner3.Id }
            ];

            Id newMasterId;
            Integer masterCount = 0;
            for (Contact c : reloadedNonOwners) {
                System.assertEquals(pa.Id, c.Person_Account__c, 'Non-owner should remain tied to PA.');
                if (c.Contact_Duplicate_Type__c == 'Master') {
                    masterCount++;
                    newMasterId = c.Id;
                    System.assertEquals(null, c.Master_Contact__c, 'Master should not have Master_Contact__c set.');
                }
            }
            System.assertEquals(1, masterCount, 'Exactly one non-owner should be the Master.');
            System.assertNotEquals(null, newMasterId, 'A new master should be chosen.');

            // All others should be duplicates pointing to the new master
            for (Contact c : reloadedNonOwners) {
                if (c.Id != newMasterId) {
                    System.assertEquals('Duplicate', c.Contact_Duplicate_Type__c, 'Non-master should be Duplicate.');
                    System.assertEquals(newMasterId, c.Master_Contact__c, 'Duplicate should point to new master.');
                }
            }

            // Person Account master contact updated to selected master
            Account paReloaded = [
                SELECT Master_Contact__pc, IsDeleted
                FROM Account
                WHERE Id = :pa.Id
                ALL ROWS
            ];
            System.assertEquals(false, paReloaded.IsDeleted, 'PA should not be deleted in this branch.');
            System.assertEquals(newMasterId, paReloaded.Master_Contact__pc, 'PA should point to selected master.');
        }
    }

}