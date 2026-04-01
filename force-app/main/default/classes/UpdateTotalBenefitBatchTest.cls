@isTest
private class UpdateTotalBenefitBatchTest {
    @testSetup
    static void setup() {
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('HomeBASE Application').getRecordTypeId();
        Case c = new Case(RecordTypeId=devRecordTypeId, Status='Draft', Total_Benefit_Award__c =0);
        insert c;
        Payment__c p = new Payment__c(Case__c=c.Id, Actual_Amount__c=100, Status__c='Verified By Worker');
        insert p;
    }
    
    @isTest
    static void testUpdateTotalBenefit() {
        Test.startTest();
        // Start the batch
        UpdateTotalBenefitBatch batch = new UpdateTotalBenefitBatch();
        Database.executeBatch(batch);
        // Query the Case record and check if the Total Benefit field was updated
        Case c = [SELECT Id, Total_Benefit_Award__c FROM Case limit 1];
        Test.stopTest();
    }
}