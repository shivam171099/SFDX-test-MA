@isTest
public with sharing class BatchDuplicateHappyFixTest {
    @TestSetup
    static void makeData(){
        Id landlordRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Landlord Application').getRecordTypeId();
        Id raftRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
        List <Case> lstCasesToInsert = new List<Case>();
        Contact contact = new Contact();
        contact.FirstName = 'firstName';
        contact.LastName = 'lastname';
        contact.SOA_Vendor_Code__c = '12345';
        contact.Email = 'firstName@123.com';
        contact.MailingState = 'MA';
        contact.MailingCity = 'Boston';
        contact.MailingCountry = 'US';
        contact.MailingPostalCode = '12345';
        contact.MailingStreet = '200 Berkeley st';
        contact.Birthdate=Date.today().addYears(-5);
        contact.Contact_Type__c = 'Household';
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        insert contact;
    }

    @isTest
    public static void executeTest(){
        Test.startTest();
            BatchDuplicateHappyFix batchObj = new BatchDuplicateHappyFix();
            DataBase.executeBatch(batchObj); 
        Test.stopTest();
    }
}