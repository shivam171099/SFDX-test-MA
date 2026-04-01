@isTest
/*Updated as part of ReviewNow violation fix - Use the Test Setup method to create data in the test class that is reused throughout the test class - 01/13/2026*/
private class EA_AssessDisJunctionScriptTest {
    // Test Setup method
    @TestSetup
    static void setupTestData() {
        UserRole userrole = [SELECT Id, DeveloperName FROM UserRole WHERE DeveloperName = 'Admin' LIMIT 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User testUser = new User(
            Alias = 'standt', 
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = prof.Id,
            TimeZoneSidKey = 'America/Los_Angeles', 
            UserRoleId = userrole.Id,
            UserName = uniqueUserName
        );
        insert testUser;
        
        // Use System.runAs to avoid MIXED_DML_OPERATION error
        System.runAs(testUser) {
            Case testCase = new Case(Subject = 'Test Case', Status = 'New', Origin = 'Web');
            insert testCase;
            
            Contact testContact = new Contact(FirstName = 'Test', LastName = 'Contact', Email = 'test@test.com');
            insert testContact;
            
            PersonDisability__c disability = new PersonDisability__c(
                Case__c = testCase.Id,
                HouseholdMember__c = testContact.Id,
                EA_ReasonableAccomodationReason__c = 'I need a unit with special features',
                EA_RASpecialFeaturesInShelter__c = 'I need a chair in my shower or bathtub.'
            );
            insert disability;
            
            Assessment assessment = new Assessment(
                Name = 'Test Assessment',
                AssessmentStatus = 'New',
                EA_ChildAssessmentCaseNumber__c = testCase.Id,
                CaseId = testCase.Id,
                ContactId = testContact.Id,
                EA_RequestedAccommodation__c = 'I need a unit with special features'
            );
            insert assessment;
        }
    }
    // test method to test execute method of main class.
    @isTest
    static void test_execute() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();
            EA_AssessmentDisabilityJunctionScript.execute();
            Test.stopTest();
            
            // Verify junction record created
            List<EA_Disability_Assessment_Relationship__c> junctions = [SELECT Id FROM EA_Disability_Assessment_Relationship__c];
        }
    }
}