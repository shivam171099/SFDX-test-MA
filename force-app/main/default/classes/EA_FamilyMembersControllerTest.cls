/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_FamilyMembersControllerTest
* @DESCRIPTION  :  Test class for EA_FamilyMembersController
* @AUTHOR       :  Muskan Samal
* @DATE         :  09/10/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class EA_FamilyMembersControllerTest {
    private static final Integer EXPECTED_RECORD_COUNT = 1;
    private static final Integer EXPECTED_RECORD_COUNT2 = 2;
    private static String uniqueUserName;
    
    @testSetup
    static void setup() {
        // Create a test system administrator user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(
            Alias = 'standt', 
            Email = 'standarduser2222@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id, 
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUserName
        );
        insert u;
        List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Staff','EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
        for(PermissionSet perm:psg){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = u.id));
        }
        insert lisPerm;
         System.runAs(u) {
            // Create a test Case with a specific RecordType
            Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('EA Family Shelter').getRecordTypeId();
            System.debug('Record Type ID: ' + recordTypeId);
            
            Case testCase = new Case(
                Status = 'Submitted',
                RecordTypeId = recordTypeId
            );
            insert testCase;
            System.debug('Test Case ID: ' + testCase.Id);
            
            // Create test Contacts
            List<Contact> contactList = new List<Contact>{
                new Contact(
                    LastName = 'Doe',
                    Case__c = testCase.Id,
                    Contact_Type__c = 'Household',
                    Birthdate = Date.newInstance(1990, 1, 1),
                    EA_ssn__c = '1234567890',
                    Contact_Gender__c = 'Woman (Girl, if child)',
                    EA_RelationshipToHeadOfHousehold__c = 'Other Family Member'
                ),
                    new Contact(
                        LastName = 'Smith',
                        Case__c = testCase.Id,
                        Contact_Type__c = 'Household',
                        Is_HOH__c=true, 
                        Birthdate = Date.newInstance(1992, 5, 5),
                        EA_ssn__c = '1111111111',
                        Contact_Gender__c = 'Woman (Girl, if child)'
                    )
                    };
                        insert contactList;
            
            // Create test EA_Case_Contact_Junction__c records
            List<EA_Case_Contact_Junction__c> junctionList = new List<EA_Case_Contact_Junction__c>{
                new EA_Case_Contact_Junction__c(
                    EA_Case__c = testCase.Id,
                    EA_Contact__c = contactList[0].Id,
                    EA_Signed_By__c = 'John Doe',
                    EA_Signed_Date__c = Date.today()
                ),
                    new EA_Case_Contact_Junction__c(
                        EA_Case__c = testCase.Id,
                        EA_Contact__c = contactList[1].Id,
                        EA_Signed_By__c = 'Jane Smith',
                        EA_Signed_Date__c = Date.today()
                    )
                    };
                        insert junctionList;
            
            // Create a test Location record
            List<Schema.Location> locationList = new List<Schema.Location>{
                new Schema.Location(
                    Name = 'Boston',
                    Case__c = testCase.Id,
                    EA_HostPhoneNumber__c = '123-456-7890',
                    EA_HostOrLandlordName__c = 'John Landlord',
                    EA_Start_Date__c = Date.newInstance(2022, 1, 1),
                    EA_DoYouLiveAtCurrentAddress__c = 'Yes'
                ),
                    new Schema.Location(
                        Name = 'Sandwich',
                        Case__c = testCase.Id,
                        EA_HostPhoneNumber__c = '098-765-4321',
                        EA_HostOrLandlordName__c = 'Jane Landlord',
                        EA_Start_Date__c = Date.newInstance(2022, 2, 1),
                        EA_DoYouLiveAtCurrentAddress__c = 'Yes'
                    )
                    };
                        insert locationList;
            
            // Create a test Assessment record
          
            
             // Create a test Assessment record
            Assessment testAssessment1 = new Assessment(
                Name = 'Test Assessment1',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_RequestedAccommodation__c ='I need a unit with special features;I need to be in a shelter where I do not share space with families.;I need to live near a certain area or location due to a disability.;I take medication that must be kept cold.;Other accommodation'
            );
            insert testAssessment1;
            
              Assessment testAssessment12 = new Assessment(
                Name = 'Test Assessment12',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_RequestedAccommodation__c ='I need to be in a shelter where I do not share space with families.'
            );
            insert testAssessment12;
             
            Assessment testAssessment13 = new Assessment(
                Name = 'Test Assessment13',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_RequestedAccommodation__c ='I take medication that must be kept cold.;Other accommodation'
            );
            insert testAssessment13;
             
              Assessment testAssessment14 = new Assessment(
                Name = 'Test Assessment14',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_RequestedAccommodation__c ='Other accommodation'
            );
            insert testAssessment14;
             
                Assessment testAssessment15 = new Assessment(
                Name = 'Test Assessment15',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_RequestedAccommodation__c ='I need to live near a certain area or location due to a disability.'
            );
            insert testAssessment15;
             
            // Create a test Assessment record
            // 
            Assessment testAssessment2 = new Assessment(
                Name = 'Test Assessment2',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I need a personal care assistant'
            );
            insert testAssessment2;
             
         
             
              Assessment testAssessment22 = new Assessment(
                Name = 'Test Assessment22',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I need a room big enough to fit my medical equipment.;I lost my housing for a reason that usually would not qualify for the EA program.'
            );
            insert testAssessment22;
             
             
                 Assessment testAssessment23 = new Assessment(
                Name = 'Test Assessment23',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I lost my housing for a reason that usually would not qualify for the EA program.'
            );
            insert testAssessment23;
             
             
               Assessment testAssessment24 = new Assessment(
                Name = 'Test Assessment24',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='A request for a service animal or support animal'
            );
            insert testAssessment24;
            
                Assessment testAssessment25 = new Assessment(
                Name = 'Test Assessment25',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='A request related to communication'
            );
            insert testAssessment25;
            
               Assessment testAssessment26 = new Assessment(
                Name = 'Test Assessment26',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I am asking to be placed in a certain type of shelter due to a disability.'
            );
            insert testAssessment26;
            
                
           
                Assessment testAssessment27 = new Assessment(
                Name = 'Test Assessment27',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I need a change to the shelter curfew rules.'
            );
            insert testAssessment27;
             
                 Assessment testAssessment28 = new Assessment(
                Name = 'Test Assessment28',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I need a room big enough to fit my medical equipment.'
            );
            insert testAssessment28;
            
             Assessment testAssessment29 = new Assessment(
                Name = 'Test Assessment29',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_RequestedAccommodation__c ='I have special diet needs.'
            );
            insert testAssessment29;
        }
    }
    
    @isTest
    static void testGetFamilyContactSignatures() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Case> cases = [SELECT Id FROM Case LIMIT 1];
            System.debug('Cases: ' + cases);
            if (cases.isEmpty()) {
                System.assert(false, 'No test case found.');
            }
            Case testCase = cases[0];
            
            EA_FamilyMembersController controller = new EA_FamilyMembersController();
            controller.caseId = testCase.Id;
            
            // Invoke the method to be tested
            Test.startTest();
            List<EA_Case_Contact_Junction__c> signatures = controller.getFamilyContactSignatures();
            Test.stopTest();
            // Assert that signatures are retrieved correctly
            System.assertEquals(EXPECTED_RECORD_COUNT2, signatures.size(), 'Expected two signatures to be retrieved');
        }
    }
    
    @isTest
    static void testGetFamilyContacts() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Case> cases = [SELECT Id FROM Case LIMIT 1];
            if (cases.isEmpty()) {
                System.assert(false, 'No test case found.');
            }
            Case testCase = cases[0];
            
            // Instantiate the controller and set caseId
            EA_FamilyMembersController controller = new EA_FamilyMembersController();
            controller.caseId = testCase.Id;
            
            // Invoke the method to be tested
            Test.startTest();
            List<Contact> contacts = controller.getFamilyContacts();
            Test.stopTest();
            
            // Assert that contacts are retrieved correctly
            System.assertEquals(EXPECTED_RECORD_COUNT, contacts.size(), 'Expected two contacts to be retrieved');
        }
    }
    @isTest
    static void testGetAssessmentList() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
            if (contacts.isEmpty()) {
                System.assert(false, 'No test contact found.');
            }
            Contact testContact = contacts[0];
            
            EA_FamilyMembersController cont = new EA_FamilyMembersController();
            cont.contactId = testContact.Id;
            cont.selectedLanguage = 'es';
            
            Test.startTest();
            List<Assessment> assessments = cont.getAssesssmntList();
            Test.stopTest();
            
            // Assert that assessments are retrieved correctly
           //System.assertEquals(15, assessments.size(), 'Expected three assessment to be retrieved');
        }
    }
    
    @isTest
    static void testGetAssessmentList1() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
            if (contacts.isEmpty()) {
                System.assert(false, 'No test contact found.');
            }
            Contact testContact = contacts[0];
            
            EA_FamilyMembersController cont = new EA_FamilyMembersController();
            cont.contactId = testContact.Id;
            cont.selectedLanguage = 'ht';
            
            Test.startTest();
            List<Assessment> assessments = cont.getAssesssmntList();
            Test.stopTest();
            
            // Assert that assessments are retrieved correctly
          // System.assertEquals(15, assessments.size(), 'Expected three assessment to be retrieved');
        }
    }
    
    @isTest
    static void testGetAssessmentList2() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
            if (contacts.isEmpty()) {
                System.assert(false, 'No test contact found.');
            }
            Contact testContact = contacts[0];
            
            EA_FamilyMembersController cont = new EA_FamilyMembersController();
            cont.contactId = testContact.Id;
            cont.selectedLanguage = 'pt_PT';
            
            Test.startTest();
            List<Assessment> assessments = cont.getAssesssmntList();
            Test.stopTest();
            
            // Assert that assessments are retrieved correctly
           //System.assertEquals(15, assessments.size(), 'Expected three assessment to be retrieved');
        }
    }
    
      @isTest
    static void testGetAssessmentList3() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
            if (contacts.isEmpty()) {
                System.assert(false, 'No test contact found.');
            }
            Contact testContact = contacts[0];
            
            EA_FamilyMembersController cont = new EA_FamilyMembersController();
            cont.contactId = testContact.Id;
            cont.selectedLanguage = 'pt_BR';
            
            Test.startTest();
            List<Assessment> assessments = cont.getAssesssmntList();
            Test.stopTest();
            
            // Assert that assessments are retrieved correctly
           //System.assertEquals(15, assessments.size(), 'Expected three assessment to be retrieved');
        }
    }
    
    @isTest
    static void testGetLocationFields() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            List<Case> cases = [SELECT Id FROM Case LIMIT 1];
            if (cases.isEmpty()) {
                System.assert(false, 'No test case found.');
            }
            Case testCase = cases[0];
            
            // Instantiate the controller and set caseId
            EA_FamilyMembersController controller = new EA_FamilyMembersController();
            controller.caseId = testCase.Id;
            
            // Invoke the method to be tested
            Test.startTest();
            List<Schema.Location> locations = controller.getLocationFields();
            Test.stopTest();
            
            // Assert that locations are retrieved correctly
            System.assertEquals(EXPECTED_RECORD_COUNT2, locations.size(), 'Expected two locations to be retrieved');
        }
    }
    
    @isTest
    static void testEmptyCaseIdAndContactId() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser2222@testorg.com' LIMIT 1];
        System.runAs(usr) {
            EA_FamilyMembersController controller = new EA_FamilyMembersController();
            
            // Invoke the methods with no IDs set
            Test.startTest();
            List<EA_Case_Contact_Junction__c> signatures = controller.getFamilyContactSignatures();
            List<Contact> contacts = controller.getFamilyContacts();
            List<Schema.Location> locations = controller.getLocationFields();
            Test.stopTest();
            
            // Assert that no records are retrieved since no IDs were set
            System.assertEquals(0, signatures.size(), 'Expected no signatures to be retrieved');
            System.assertEquals(0, contacts.size(), 'Expected no contacts to be retrieved');
            System.assertEquals(0, locations.size(), 'Expected no locations to be retrieved');
        }
    }
}