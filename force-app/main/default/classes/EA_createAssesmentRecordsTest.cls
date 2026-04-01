/*
------------------------------------------------------------------------------------------------------------------------------
 
* @NAME         :  createAssesmentRecordsTest 
* @DESCRIPTION  :  Test class for createAssesmentRecords
* @AUTHOR       :  Muskan Samal
* @DATE         :  09/12/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class EA_createAssesmentRecordsTest {
    @testSetup
    static void setup() {
        // Create a test system administrator user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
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
        List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Staff','EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
        for(PermissionSet perm:psg){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = u.id));
        }
        insert lisPerm;
        System.runAs(u) {
            // Create a test Case
            Case testCase = new Case(
                Status = 'Submitted'
            );
            insert testCase;

            // Create a test Contact
            Contact testContact = new Contact(
                LastName = 'Doe'
            );
            insert testContact;

            // Create a test Person Disability record
            PersonDisability__c testPersonDisability = new PersonDisability__c(
                HouseholdMember__c = testContact.Id
            );
            insert testPersonDisability;

            // Create a test Assessment record
            RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Reasonable_Accommodation_Request' AND SObjectType = 'Assessment' LIMIT 1];
            Assessment testAssessment = new Assessment(
                Name = 'Test Assessment',
                AssessmentStatus = 'In Progress',
                EA_PersonDisability__c = testPersonDisability.Id,
                EA_RequestedAccommodations__c = 'Accommodation1;Accommodation2',
                EA_ETOCaseNumber__c = 'ETO12345',
                RecordTypeId = rt.Id,
                EA_FirstName__c = 'John',
                EA_LastName__c = 'Doe',
                EA_PartythatsubmittedRArequest__c = 'Applicant',
                EA_HouseholdMember__c = 'Applicant',
                CaseId = testCase.Id,
                EA_CaseNumberInfo__c = 'CaseInfo123',
                ContactId = testContact.Id,
                EA_PersonDisabilityChild__c = testPersonDisability.Id,
                EA_DesiredPlacementRegion__c = 'Region1'
            );
            insert testAssessment;

            // Create a test Group (Queue)
            Group testGroup = new Group(
                Name = 'ADAC',
                Type = 'Queue'
            );
            insert testGroup;
        }
    }

    @isTest
    static void testCreateChildAssesmentRecords() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.debug('Test User Retrieved: ' + usr);

        System.runAs(usr) {
            // Query the test Case
            Case testCase = [SELECT Id FROM Case LIMIT 1];

            // Query the test Assessment
            Assessment testAssessment = [SELECT Id, Name, EA_PersonDisability__c, EA_RequestedAccommodations__c, AssessmentStatus, EA_ETOCaseNumber__c, RecordTypeId, EA_FirstName__c, EA_LastName__c, EA_PartythatsubmittedRArequest__c, EA_HouseholdMember__c, CaseId, EA_CaseNumberInfo__c, ContactId, EA_PersonDisabilityChild__c, EA_DesiredPlacementRegion__c FROM Assessment LIMIT 1];

            EA_createAssesmentRecords.AssesmentRequest request = new EA_createAssesmentRecords.AssesmentRequest();
            request.Assessments = new List<Assessment>{ testAssessment };
            request.CaseId = testCase.Id;

            // Invoke the method to be tested
            Test.startTest();
            EA_createAssesmentRecords.createChildAssesmentRecords(new List<EA_createAssesmentRecords.AssesmentRequest>{ request });
            Test.stopTest();

            // Verify the new Assessment records
            List<Assessment> newAssessments = [SELECT Id, EA_RequestedAccommodation__c, AssessmentStatus, EA_ETOCaseNumber__c, RecordTypeId, EA_FirstName__c, EA_LastName__c, EA_PartythatsubmittedRArequest__c, EA_HouseholdMember__c, EA_ChildAssessmentCaseNumber__c, EA_CaseNumberInfo__c, EA_ChildAssessmentContactNumber__c, EA_PersonDisabilityChild__c, EA_DesiredPlacementRegion__c, OwnerId FROM Assessment WHERE ParentId = :testAssessment.Id];
            System.assertEquals(2, newAssessments.size(), 'Expected two new assessment records to be created');
        }
    }
}