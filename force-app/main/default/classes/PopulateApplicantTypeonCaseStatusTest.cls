@isTest
/*Class to test PopulateApplicantTypeonCaseStatus*/
private class PopulateApplicantTypeonCaseStatusTest {
    @testSetup
    /*Setup method to validate PopulateApplicantTypeonCaseStatusBatch*/
    static void setup() {
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        
        System.runAs(testUser) {
            CaseStatus__c cs = new CaseStatus__c(Name = 'Test', Field_2420__c = 'Not Submitted',Field_1131__c = '');
            insert cs;
        }
    }
    
    @isTest
    /*Method to execute PopulateApplicantTypeonCaseStatusBatch*/
    static void testPopulateApplicantTypeonCaseStatusBatch() {
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            CaseStatus__c cs1 = [SELECT Field_1131__c FROM CaseStatus__c Limit 1];
            PopulateApplicantTypeonCaseStatusBatch batch = new PopulateApplicantTypeonCaseStatusBatch();
            Database.executeBatch(batch);
            Test.stopTest();
            System.assert(cs1.Field_1131__c == null, 'Field_1131__c should be null on cs1.');
        }
    }
}