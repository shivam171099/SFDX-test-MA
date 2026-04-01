@isTest
/*Class to test testUpdateTotalBenefit*/
private class UpdateTotalBenefitBatchTest {
    @testSetup
    /*Setup method to validate testUpdateTotalBenefit */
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
            Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('HomeBASE_Application').getRecordTypeId();// Pooja : Modified as part of Review now rule : getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Case c = new Case(RecordTypeId=devRecordTypeId, Status='Draft', Total_Benefit_Award__c =0);
            insert c;
            Payment__c p = new Payment__c(Case__c=c.Id, Actual_Amount__c=100, Status__c='Verified By Worker');
            insert p;
        }
    }
    
    @isTest
    /*Method to execute UpdateTotalBenefitBatch */
    static void testUpdateTotalBenefit() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            // Start the batch
            UpdateTotalBenefitBatch batch = new UpdateTotalBenefitBatch();
            Database.executeBatch(batch);
            // Query the Case record and check if the Total Benefit field was updated
            Case c = [SELECT Id, Total_Benefit_Award__c FROM Case limit 1];
            Test.stopTest();
            // Mahesh: ReviewNow: Assertion to check if the Total Benefit Award field is updated correctly
            System.assertEquals(100, c.Total_Benefit_Award__c, 'Total Benefit Award should be updated to 100');
        }
    }
}