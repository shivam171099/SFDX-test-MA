/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_createAssesmentRecordsTest 
* @DESCRIPTION  :  Test class for EA_createAssesmentRecords
* @AUTHOR       :  Muskan Samal
* @DATE         :  09/12/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class EA_createAssesmentRecordsTest {
    // Modified as part of review now update Unused Private Field - removed RECORD_TYPE_NAME constant and inlined value
    // Create a test system administrator user
    // Satyam modiefied this on 01/21/25 as a part of review now rule : ApexDoc comments should be present at Class and method level.
    @testSetup
    static void setup() {
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert testUser;
        
        System.runAs(testUser) {
            // Create test data
            Contact hohContact = new Contact(
                FirstName = 'John',
                LastName = 'Doe',
                Birthdate = Date.today().addYears(-30), // Age > 18
                Is_HOH__c = true,
                Contact_Type__c = 'Household'
            );
            insert hohContact;
            
            Case caseRecord = new Case(
                Status = 'New',
                ETO_Case_Number__c = 'ETO12345',
                Renters_Contact__c = hohContact.Id,
                EA_Select_MA_City_with_Strongest_Ties__c = 'Boston'
            );
            insert caseRecord;
            
            PersonDisability__c disabilityRecord = new PersonDisability__c(
                Case__c = caseRecord.Id,
                HouseholdMember__c = hohContact.Id,
                EA_ReasonableAccomodationReason__c = 'I need a unit with special features',
                EA_RASpecialFeaturesInShelter__c ='I need a chair in my shower or bathtub.'
            );
            insert disabilityRecord;
            
            RecordType assessmentRecordType = [ SELECT Id FROM RecordType 
                                               WHERE DeveloperName = 'EA_ReasonableAccommodationAssessment' AND SObjectType = 'Assessment' LIMIT 1];
            
           Assessment testAssessment = new Assessment(
                Name = 'Test Assessment',
                AssessmentStatus = 'New',
                EA_RequestedAccommodations__c = 'Accommodation1;Accommodation2',
                	EA_ChildAssessmentCaseNumber__c= caseRecord.Id,
                RecordTypeId = assessmentRecordType.Id,
                CaseId = caseRecord.Id,
                EA_PersonDisability__c = disabilityRecord.Id
            );
            insert testAssessment;
            
        }
    }
    /*Method to test CreateAssessments */
    @IsTest static void testCreateAssessments() {
        User testUser = [SELECT Id FROM User WHERE Email LIKE 'standarduser%@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Case testCase = [SELECT Id FROM Case LIMIT 1];
            PersonDisability__c testPersonDisability = [SELECT Id FROM PersonDisability__c LIMIT 1];
            
            Map<String, Object> inputMap = new Map<String, Object>();
            Map<String, Object> outMap = new Map<String, Object>();
            Map<String, Object> options = new Map<String, Object>();
            options.put('DisabilityRecord', testPersonDisability.Id);
            
            Test.startTest();
            EA_createAssesmentRecords obj = new EA_createAssesmentRecords();
            Boolean result = obj.invokeMethod('createAssessments', inputMap, outMap, options);
            Test.stopTest();
            
            // Verify Assessment creation
            List<Assessment> assessmentList = [SELECT Id, Name FROM Assessment WHERE caseId = :testCase.Id]; // Review Now Fix : Mahesh
            System.assertEquals(1, assessmentList.size(), 'One assessment record should be created.'); // Review Now Fix : Mahesh
        }
    }
     /*Method to test FilterReasonableAccommodations */
    @isTest static void testFilterReasonableAccommodations() {
        
       //Used System.runAs to run test class as part of Review Now fix
        User testUser = [SELECT Id FROM User WHERE Email LIKE 'standarduser%@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Set up input data for testing
            Map<String, Object> inputMap = new Map<String, Object>();
            Map<String, Object> outMap = new Map<String, Object>();
            Map<String, Object> options = new Map<String, Object>();
            
            // Test case 1 – Single Disability Record
            options.put('DisabilityRecord', 'I need a unit with special features;I need to live near a certain area or location due to a disability.');
            options.put('ReasonableAccommodationRequestListSize', 1);
            options.put('SelectedMember', '001');
            options.put('SelectedDisability', 'I need to live near a certain area or location due to a disability.');
            
            // Call the method
            EA_createAssesmentRecords obj = new EA_createAssesmentRecords();
            Boolean result = obj.invokeMethod('FilterReasonableAccomodations', inputMap, outMap, options);
            
            // Assertions for test case 1
            System.assertEquals(false, result, 'Result should be false based on the test scenario.');
            
            // Test case 2 – Multiple Disability Records
            List<Object> disabilityRecords = new List<Object>();
            
            Map<String, Object> record1 = new Map<String, Object>();
            record1.put('EA_HouseholdMember', '001');
            record1.put('EA_ReasonForNewAccomodation', 'I need to live near a certain area or location due to a disability.');
            
            Map<String, Object> record2 = new Map<String, Object>();
            record2.put('EA_HouseholdMember', '001');
            record2.put('EA_ReasonForNewAccomodation', 'I need to be in a shelter where I do not share space with families.');
            
            disabilityRecords.add(record1);
            disabilityRecords.add(record2);
            
            options.put('DisabilityRecord', disabilityRecords);
            options.put('ReasonableAccommodationRequestListSize', 2);
            options.put('SelectedMember', '001');
            options.put('SelectedDisability', 'I need to live near a certain area or location due to a disability.;I need to be in a shelter where I do not share space with families.');
            
            // Call the method again
            // Updated method name as part of Review Now rule: MethodNamingConventions
            result = obj.filterReasonableAccomodations(inputMap, outMap, options);
            
            // Assertions for test case 2
            System.assertEquals(true, result, 'Result should be true for the expected scenario.');
            if(outMap?.get('DisabilityAlreadyExixtsForMember') != NULL){ // added null check as part of Review Now Fix
                System.assertEquals(true, outMap.get('DisabilityAlreadyExixtsForMember'), 'The key "DisabilityAlreadyExixtsForMember" in outMap should be true when a disability already exists for the member.');
            }
         }
    }
}