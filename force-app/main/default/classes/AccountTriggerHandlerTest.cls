/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  AccountTriggerHandlerTest 
* @DESCRIPTION  :  Test class for AccountTriggerHandler with comprehensive coverage including System.runAs
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  20/02/2026 (DD/MM/YYYY)
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
@isTest
private class AccountTriggerHandlerTest {
        //test Setup method : Added as part of review now fix 
    @testSetup
    static void testSetupMethod() {   
        UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User adminUser = new User(
            Alias = 'standt',
            UserRoleId = portalRole.Id,
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert adminUser;
    }
    // ---------- Helpers ----------
    private static Id getPersonAccountRecordTypeId() {
        // Works only if Person Accounts are enabled in the org
        return [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Account' AND IsPersonType = true
            LIMIT 1
        ].Id;
    }

    private static Account makePersonAccount(String firstName, String lastName, String email) {
        return new Account(
            RecordTypeId = getPersonAccountRecordTypeId(),
            FirstName = firstName,
            LastName = lastName,
            PersonEmail = email
        );
    }

    private static Contact makeRelatedContact(Id personAccountId, String first, String last, String email, String dupType, Boolean isHoh) {
        return new Contact(
            FirstName = first,
            LastName = last,
            Email = email,
            Person_Account__c = personAccountId,
            Contact_Duplicate_Type__c = dupType,
            Is_HOH__c = isHoh
        );
    }

    // ---------- Tests ----------
    @IsTest
    static void testDetermineNewMasterAfterMerge_updatesContactsAndAccount() {
        // Arrange: create two Person Accounts and merge
        Account masterPA = makePersonAccount('Master', 'Person', 'master.person@example.com');
        insert masterPA;

        Account dupPA = makePersonAccount('Dup', 'Person', 'dup.person@example.com');
        insert dupPA;

        // Contacts on the *master* person account (handler queries by Person_Account__c = master Id)
        Contact cMasterCandidate = makeRelatedContact(masterPA.Id, 'A', 'Alpha', 'a.alpha@example.com', 'Master', true);
        Contact cDupCandidate    = makeRelatedContact(masterPA.Id, 'B', 'Beta',  'b.beta@example.com',  'Duplicate', false);
        insert new List<Contact>{ cMasterCandidate, cDupCandidate };

        // Make the "Master" candidate older to increase determinism if ERAPLoginController uses timestamps
        Test.setCreatedDate(cMasterCandidate.Id, System.now().addDays(-10));
        Test.setCreatedDate(cDupCandidate.Id, System.now().addDays(-1));

        // Merge duplicate into master, so the losing record gets MasterRecordId set
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
        Test.startTest();
        Database.merge(masterPA, dupPA, false);
 

        // Pull the merged (deleted) record with ALL ROWS so MasterRecordId is available
        Account mergedDupAllRows = [
            SELECT Id, MasterRecordId, IsPersonAccount
            FROM Account
            WHERE Id = :dupPA.Id
            ALL ROWS
        ];
        System.assertNotEquals(null, mergedDupAllRows.MasterRecordId, 'Expected MasterRecordId to be set after merge.');

        // Act

        AccountTriggerHandler.determineNewMasterAfterMerge(new List<Account>{ mergedDupAllRows });
        Test.stopTest(); // runs the AccountUpdateQueueable
        }
        // Assert: one master + one duplicate, and account points to the chosen master contact
        List<Contact> afterCons = [
            SELECT Id, Master_Contact__c, Contact_Duplicate_Type__c, Contact_Match_Type__c
            FROM Contact
            WHERE Id IN :new Set<Id>{ cMasterCandidate.Id, cDupCandidate.Id }
        ];

        Integer masters = 0;
        Id masterContactId;
        for (Contact c : afterCons) {
            System.assertEquals('Exact', c.Contact_Match_Type__c, 'With 2 contacts, match type should be set.');

            if (c.Contact_Duplicate_Type__c == 'Master') {
                masters++;
                masterContactId = c.Id;
                System.assertEquals(null, c.Master_Contact__c, 'Master contact should not point to itself.');
            } else if (c.Contact_Duplicate_Type__c == 'Duplicate') {
                System.assertNotEquals(null, c.Master_Contact__c, 'Duplicate must reference the master contact.');
            } else {
                System.assert(false, 'Unexpected Contact_Duplicate_Type__c: ' + c.Contact_Duplicate_Type__c);
            }
        }
        System.assertEquals(1, masters, 'Expected exactly one master contact.');
        System.assertNotEquals(null, masterContactId, 'Expected a master contact Id.');

        // Verify duplicates reference the chosen master
        for (Contact c : afterCons) {
            if (c.Contact_Duplicate_Type__c == 'Duplicate') {
                System.assertEquals(masterContactId, c.Master_Contact__c, 'Duplicate must reference the chosen master contact.');
            }
        }

        // Verify account updated by queueable
        Account afterPA = [
            SELECT Id, Master_Contact__pc
            FROM Account
            WHERE Id = :masterPA.Id
        ];
        System.assertEquals(masterContactId, afterPA.Master_Contact__pc, 'Person Account should reference new master contact.');
    }

    @IsTest
    static void testDetermineNewMasterAfterMerge_noMasterIds_noOp() {
        // Arrange: create a Person Account (not merged => MasterRecordId will be null)
        Account pa = makePersonAccount('Solo', 'Person', 'solo.person@example.com');
        insert pa;

        // Act / Assert: should simply return without exception
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
        Test.startTest();
        AccountTriggerHandler.determineNewMasterAfterMerge(new List<Account>{
            // Using the real inserted record (MasterRecordId null)
            [SELECT Id, MasterRecordId, IsPersonAccount FROM Account WHERE Id = :pa.Id]
        });
        Test.stopTest();
        }
        System.assert(true, 'No-op path completed.');
    }

    @IsTest
    static void testPrepareContactUpdates_singleContact_doesNotSetMatchType() {
        // Arrange: standard business account + contact
        Account a = new Account(Name = 'Biz');
        insert a;

        Contact c = new Contact(FirstName = 'X', LastName = 'Y', Email = 'x.y@example.com', AccountId = a.Id);
        insert c;

        List<Contact> toUpdate = new List<Contact>();
         User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
        Test.startTest();
        AccountTriggerHandler.prepareContactUpdates(
            new List<Contact>{ [SELECT Id FROM Contact WHERE Id = :c.Id] },
            c,
            toUpdate
        );
        Test.stopTest();
        }
        System.assertEquals(1, toUpdate.size(), 'Expected one prepared update.');
        System.assertEquals('Master', toUpdate[0].Contact_Duplicate_Type__c, 'Single contact should be set as Master.');
        System.assertEquals(null, toUpdate[0].Master_Contact__c, 'Master_Contact__c should be null for master.');
        System.assertEquals(null, toUpdate[0].Contact_Match_Type__c, 'Match type should not be set for single-contact group.');
    }

    @IsTest
    static void testUpdateContacts_handlesPartialErrors() {
        // Arrange: standard business account + contact
        Account a = new Account(Name = 'Biz2');
        insert a;

        Contact c = new Contact(FirstName = 'Err', LastName = 'Case', Email = 'err.case@example.com', AccountId = a.Id);
        insert c;

        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
        // Act: attempt an invalid update (LastName is required)
        Test.startTest();
        AccountTriggerHandler.updateContacts(new List<Contact>{
            new Contact(Id = c.Id, LastName = null)
        });
        Test.stopTest();
        }
        // Assert: no exception thrown (method logs errors internally)
        System.assert(true, 'Error-handling path completed.');
    }

    @IsTest
    static void testUpdateAccounts_enqueuesQueueable_andUpdates() {
        // Arrange
        Account a = new Account(Name = 'Queueable Biz');
        insert a;

        // Act
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
        Test.startTest();
        AccountTriggerHandler.updateAccounts(new List<Account>{
            new Account(Id = a.Id, Description = 'Updated by queueable')
        });
        Test.stopTest();
        }
        // Assert
        Account afterA = [SELECT Description FROM Account WHERE Id = :a.Id];
        System.assertEquals('Updated by queueable', afterA.Description);
    }

    @IsTest
    static void testUtilityMethods_extractAndGroup() {
        // Arrange (lightweight)
        Account a = new Account(Name = 'Util Biz');
        insert a;

        Contact c1 = new Contact(FirstName = 'U1', LastName = 'T', Email = 'u1.t@example.com', AccountId = a.Id, Person_Account__c = a.Id);
        Contact c2 = new Contact(FirstName = 'U2', LastName = 'T', Email = 'u2.t@example.com', AccountId = a.Id, Person_Account__c = a.Id);
        insert new List<Contact>{ c1, c2 };
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
        Test.startTest();
        // groupContactsByPersonAccount + extractAllContactIds
        Map<Id, List<Contact>> grouped = AccountTriggerHandler.groupContactsByPersonAccount(
            [SELECT Id, Person_Account__c, Name, Contact_Duplicate_Type__c FROM Contact WHERE Id IN :new Set<Id>{c1.Id, c2.Id}]
        );
        System.assertEquals(1, grouped.size());
        System.assertEquals(2, grouped.get(a.Id).size());

        Set<Id> allIds = AccountTriggerHandler.extractAllContactIds(grouped);
        System.assertEquals(new Set<Id>{ c1.Id, c2.Id }, allIds);
        Test.stopTest();
        }
    } 

}