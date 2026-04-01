@isTest
private class PopulateApplicantTypeonCaseStatusTest {
    @testSetup
    static void setup() {
        CaseStatus__c cs = new CaseStatus__c(Name = 'Test', Field_2420__c = 'Not Submitted',Field_1131__c = '');
        insert cs;
    }
    
    @isTest
    static void testPopulateApplicantTypeonCaseStatusBatch() {
        Test.startTest();
        PopulateApplicantTypeonCaseStatusBatch batch = new PopulateApplicantTypeonCaseStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();
    }
}