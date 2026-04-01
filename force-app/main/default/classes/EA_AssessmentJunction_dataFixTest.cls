/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME             :   EA_AssessmentJunction_dataFixTest 
* @DESCRIPTION      :   Test class for EA_AssessmentJunction_DataFix
* @AUTHOR           :   Anshul Goel
* @DATE             :   08/10/2025(DD/MM/YYYY)
* MODIFICATION LOG:
* DEVELOPER         :   DATE                    DESCRIPTION
* Anshul Goel		:   08/10/2025              Test class for EA_AssessmentJunction_DataFix(One time Use)
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
*/
@isTest
private class EA_AssessmentJunction_dataFixTest {
    
    @TestSetup
    static void setup() {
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
            AssessmentStatus = 'In Progress',
            EA_RequestedAccommodation__c = 'I need a unit with special features',
            EA_ChildAssessmentCaseNumber__c = testCase.Id,
            CaseId = testCase.Id,
            ContactId = testContact.Id,
            EA_PersonDisabilityChild__c = disability.Id
        );
        insert assessment;
    }
    
    @isTest
    static void testBatchExecution() {
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        System.runAs(currentUser) {
            Test.startTest();
            Database.executeBatch(new EA_AssessmentJunction_DataFix(), 200);
            Test.stopTest();
        }
        
        List<EA_Disability_Assessment_Relationship__c> junctions = [SELECT Id FROM EA_Disability_Assessment_Relationship__c];
        System.assert(junctions.size() > 0, true);
    }
    
    @isTest
    static void testBatchWithNoData() {
        delete [SELECT Id FROM Assessment];
        delete [SELECT Id FROM PersonDisability__c];
        
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        System.runAs(currentUser) {
            Test.startTest();
            Database.executeBatch(new EA_AssessmentJunction_DataFix(), 200);
            Test.stopTest();
        }
        
        List<EA_Disability_Assessment_Relationship__c> junctions = [SELECT Id FROM EA_Disability_Assessment_Relationship__c];
        System.assertEquals(0, junctions.size(), 'No junction records should be created');
    }
}