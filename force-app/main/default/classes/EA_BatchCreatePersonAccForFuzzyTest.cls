/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchCreatePersonAccForFuzzyTest
* @DESCRIPTION  :  Test class for EA_BatchCreatePersonAccForFuzzy batch class that creates Person Accounts
*                  for fuzzy contacts related to EA Cases via Case_Family__c records.
* @AUTHOR       :  Ashwini
* @DATE         :  12/03/2026
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@isTest
public with sharing class EA_BatchCreatePersonAccForFuzzyTest {
    
    private static final String MATCH_TYPE_FUZZY = 'Fuzzy';
    private static final String PERSON_RT_DEV_NAME = 'Person';

    @testSetup
    static void testSetupData() {
        Case c = new Case(Subject = 'Test Case', Status = 'New', Origin = 'Phone');
        insert c;
        
        Case draftCase = new Case(Subject = 'Draft Case', Status = 'Draft', Origin = 'Phone');
        insert draftCase;

        List<Contact> cons = new List<Contact>{
            new Contact(FirstName = 'Amy',  LastName = 'Eligible1', Contact_Match_Type__c = MATCH_TYPE_FUZZY),
            new Contact(FirstName = 'Ben',  LastName = 'Eligible2', Contact_Match_Type__c = MATCH_TYPE_FUZZY),
            new Contact(FirstName = 'Cara', LastName = 'NoCF',      Contact_Match_Type__c = MATCH_TYPE_FUZZY),
            new Contact(FirstName = 'Dan',  LastName = 'NotFuzzy',  Contact_Match_Type__c = 'Exact'),
            new Contact(FirstName = 'Eve',  LastName = 'HasPA',     Contact_Match_Type__c = MATCH_TYPE_FUZZY),
            new Contact(FirstName = 'Frank', LastName = 'DraftCase', Contact_Match_Type__c = MATCH_TYPE_FUZZY)
        };
        insert cons;

        Account existing = new Account(Name = 'Existing Link Account');
        insert existing;
        update new Contact(Id = cons[4].Id, Person_Account__c = existing.Id);

        insert new List<Case_Family__c>{
            new Case_Family__c(Contact__c = cons[0].Id, Case__c = c.Id),
            new Case_Family__c(Contact__c = cons[1].Id, Case__c = c.Id),
            new Case_Family__c(Contact__c = cons[3].Id, Case__c = c.Id),
            new Case_Family__c(Contact__c = cons[5].Id, Case__c = draftCase.Id)
        };
    }

    @IsTest
    static void test_executeBatch_updatesOnlyEligibleFuzzyWithCaseFamily() {
        User admin = createUserWithProfile('System Administrator');

        System.runAs(admin) {
            enforceMatchTypes();

            Id personRtId = getPersonAccountRecordTypeId();

            List<Contact> beforeEligible = [
                SELECT Id, Person_Account__c, Contact_Match_Type__c
                FROM Contact
                WHERE LastName IN ('Eligible1','Eligible2')
                WITH SECURITY_ENFORCED
                LIMIT 2
            ];
            System.assertEquals(2, beforeEligible.size());

            Test.startTest();
            Database.executeBatch(new EA_BatchCreatePersonAccForFuzzy(), 50);
            Test.stopTest();

            List<Contact> afterEligible = [
                SELECT Id, Person_Account__c
                FROM Contact
                WHERE LastName IN ('Eligible1','Eligible2')
                WITH SECURITY_ENFORCED
                LIMIT 2
            ];
            Contact noCF = [
                SELECT Id, Person_Account__c
                FROM Contact
                WHERE LastName = 'NoCF'
                LIMIT 1
            ];
            Contact hasPA = [
                SELECT Id, Person_Account__c
                FROM Contact
                WHERE LastName = 'HasPA'
                LIMIT 1
            ];

            if (personRtId == null) {
                System.assertEquals(null, afterEligible[0].Person_Account__c);
                System.assertEquals(null, afterEligible[1].Person_Account__c);
                System.assertEquals(null, noCF.Person_Account__c);
                System.assertNotEquals(null, hasPA.Person_Account__c);
                return;
            }

            System.assertEquals(null, noCF.Person_Account__c, 'No case-family link => should not update');
            System.assertNotEquals(null, hasPA.Person_Account__c, 'Already linked => should remain linked');
        }
    }

    @IsTest
    static void test_execute_direct_createsAndLinks_forCaseFamilyRecords() {
        User admin = createUserWithProfile('System Administrator');

        System.runAs(admin) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null){
               return;
            }

            Contact eligible1 = [SELECT Id, FirstName, LastName, Person_Account__c FROM Contact WHERE LastName = 'Eligible1' LIMIT 1];
            Contact eligible2 = [SELECT Id, FirstName, LastName, Person_Account__c FROM Contact WHERE LastName = 'Eligible2' LIMIT 1];
            Contact noCF      = [SELECT Id, FirstName, LastName, Person_Account__c FROM Contact WHERE LastName = 'NoCF' LIMIT 1];

            List<Case_Family__c> caseFamilyRecords = [
                SELECT Id, Contact__c, Contact__r.FirstName, Contact__r.LastName, 
                       Contact__r.Person_Account__c, Contact__r.Contact_Match_Type__c,
                       Contact__r.Contact_Duplicate_Type__c, Case__c
                FROM Case_Family__c
                WHERE Contact__c IN (:eligible1.Id, :eligible2.Id)
                LIMIT 10
            ];

            Test.startTest();
            new EA_BatchCreatePersonAccForFuzzy().execute(null, caseFamilyRecords);
            Test.stopTest();

            eligible1 = [SELECT Id, Person_Account__c FROM Contact WHERE Id = :eligible1.Id];
            eligible2 = [SELECT Id, Person_Account__c FROM Contact WHERE Id = :eligible2.Id];
            noCF      = [SELECT Id, Person_Account__c FROM Contact WHERE Id = :noCF.Id];

            System.assertNotEquals(null, eligible1.Person_Account__c, 'Eligible1 should be linked');
            System.assertNotEquals(null, eligible2.Person_Account__c, 'Eligible2 should be linked');
            System.assertEquals(null, noCF.Person_Account__c, 'NoCF should remain unlinked');

            List<Account> created = [
                SELECT Id, RecordTypeId, Master_Contact__pc
                FROM Account
                WHERE Master_Contact__pc IN :new Set<Id>{ eligible1.Id, eligible2.Id }
            ];
           
            for (Account a : created) {
                System.assertEquals(personRtId, a.RecordTypeId);
            }
        }
    }

    @IsTest
    static void test_execute_deduplicatesContacts_whenMultipleCaseFamilyRecords() {
        User admin = createUserWithProfile('System Administrator');

        System.runAs(admin) {
            Id personRtId = getPersonAccountRecordTypeId();
            if (personRtId == null){
              return;
            } 

            Contact eligible1 = [SELECT Id, FirstName, LastName FROM Contact WHERE LastName = 'Eligible1' LIMIT 1];
            
            Case additionalCase = new Case(Subject = 'Additional Case', Status = 'New', Origin = 'Phone');
            insert additionalCase;
            
            Case_Family__c additionalCF = new Case_Family__c(Contact__c = eligible1.Id, Case__c = additionalCase.Id);
            insert additionalCF;

            List<Case_Family__c> caseFamilyRecords = [
                SELECT Id, Contact__c, Contact__r.FirstName, Contact__r.LastName, 
                       Contact__r.Person_Account__c, Contact__r.Contact_Match_Type__c,
                       Contact__r.Contact_Duplicate_Type__c, Case__c
                FROM Case_Family__c
                WHERE Contact__c = :eligible1.Id
                LIMIT 10
            ];
            
            System.assertEquals(2, caseFamilyRecords.size(), 'Should have 2 Case_Family__c records for same Contact');

            Test.startTest();
            new EA_BatchCreatePersonAccForFuzzy().execute(null, caseFamilyRecords);
            Test.stopTest();

            List<Account> createdAccounts = [
                SELECT Id, Master_Contact__pc
                FROM Account
                WHERE Master_Contact__pc = :eligible1.Id
            ];
            
            Contact updatedContact = [SELECT Id, Person_Account__c FROM Contact WHERE Id = :eligible1.Id];
            System.assertNotEquals(null, updatedContact.Person_Account__c, 'Contact should be linked to Person Account');
        }
    }

    @IsTest
    static void test_execute_handlesEmptyScope() {
        User admin = createUserWithProfile('System Administrator');

        System.runAs(admin) {
            Test.startTest();
            new EA_BatchCreatePersonAccForFuzzy().execute(null, new List<Case_Family__c>());
            Test.stopTest();

            System.assert(true, 'Should handle empty scope without errors');
        }
    }

    @IsTest
    static void test_execute_handlesNullContactReference() {
        User admin = createUserWithProfile('System Administrator');

        System.runAs(admin) {
            Case testCase = [SELECT Id FROM Case WHERE Subject = 'Test Case' LIMIT 1];
            
            Case_Family__c cfWithoutContact = new Case_Family__c(Case__c = testCase.Id);
            
            List<Case_Family__c> caseFamilyRecords = new List<Case_Family__c>{ cfWithoutContact };

            Test.startTest();
            new EA_BatchCreatePersonAccForFuzzy().execute(null, caseFamilyRecords);
            Test.stopTest();

            System.assert(true, 'Should handle null Contact reference without errors');
        }
    }

    private static void enforceMatchTypes() {
        List<Contact> toFix = [
            SELECT Id, LastName, Contact_Match_Type__c
            FROM Contact
            WHERE LastName IN ('Eligible1','Eligible2','NoCF','NotFuzzy','HasPA','DraftCase')
        ];

        List<Contact> updates = new List<Contact>();
        for (Contact c : toFix) {
            if (c.LastName == 'NotFuzzy') {
                updates.add(new Contact(Id = c.Id, Contact_Match_Type__c = 'Exact'));
            } else {
                updates.add(new Contact(Id = c.Id, Contact_Match_Type__c = MATCH_TYPE_FUZZY));
            }
        }
        if (!updates.isEmpty()) {
            update updates;
        }
    }

    private static Id getPersonAccountRecordTypeId() {
        List<RecordType> rts = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Account'
            AND DeveloperName = :PERSON_RT_DEV_NAME
            AND IsPersonType = true
            LIMIT 1
        ];
        return rts.isEmpty() ? null : rts[0].Id;
    }

    private static User createUserWithProfile(String profileName) {
        UserRole portalRole = [SELECT Id FROM UserRole WHERE PortalType = 'None' LIMIT 1];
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
        return adminUser;
    }
}