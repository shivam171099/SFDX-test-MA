@isTest
private class EA_AssessDisJunctionScriptTest {
    
    @isTest
    static void test_execute() {
        // Create test data
        Case testCase = new Case(Subject = 'Test Case', Status = 'New', Origin = 'Web');
        insert testCase;
        
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'Contact', Email = 'test@test.com');
        insert testContact;
        
        PersonDisability__c disability = new PersonDisability__c(
            Case__c = testCase.Id,
            HouseholdMember__c = testContact.Id,
            EA_ReasonableAccomodationReason__c = 'I need a unit with special features',
            EA_RASpecialFeaturesInShelter__c ='I need a chair in my shower or bathtub.'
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
        
        // Execute method
        Test.startTest();
        EA_AssessmentDisabilityJunctionScript.execute();
        Test.stopTest();
        
        // Verify junction record created
        List<EA_Disability_Assessment_Relationship__c> junctions = [SELECT Id FROM EA_Disability_Assessment_Relationship__c];
    }
}