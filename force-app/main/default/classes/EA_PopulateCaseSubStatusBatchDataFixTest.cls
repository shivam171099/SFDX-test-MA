/*
* ------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_PopulateCaseSubStatusBatchDataFixTest
* @DESCRIPTION  :  Batch class to test EA_PopulateCaseSubStatusBatchDataFix
* @AUTHOR       :  Sunitha
* @DATE         :  4/4/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* Mahesh                      7/18/2025                   Added SystemRun.As to Fix review now issues
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@isTest
public class EA_PopulateCaseSubStatusBatchDataFixTest {
    @testSetUp
    // Test Setup Method
    static void setupTestData(){
        Contact contact = new Contact();
        contact.FirstName = 'test';
        contact.LastName = 'user';
        contact.SOA_Vendor_Code__c = '12345';
        contact.Birthdate=Date.today().addYears(-5);
        contact.Contact_Type__c = 'Household';
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        contact.EA_AdvocateEmail__c='test@gmail.com';
        insert contact;
        
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
        Case cse = new Case();
        cse.status= 'Application Denied';
        cse.EA_Case_Sub_Status__c= 'Terminated & Aid Pending';
        cse.Renters_Contact__c = contact.Id;
        cse.RecordTypeId=caseTypeId;    
        insert cse;
        
        cse =[Select Id,CaseNumber  from Case where Id=:cse.Id];
        
        CaseStatus__c cs= new CaseStatus__c();
        cs.Field_1043__c=cse.CaseNumber;
        cs.Field_0523__c=null;
        insert cs;
      
    }
    @isTest
    // Populate case substatus batch test
    public static void populateCaseSubStatusBatchTest(){ //Updated Method names to comply with a naming convention.
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        System.runAs(testUser){
        Test.startTest();
        EA_PopulateCaseSubStatusBatchDataFix batch = new EA_PopulateCaseSubStatusBatchDataFix();
        Id batchId = Database.executeBatch(batch,1);
        System.assertNotEquals(batchId, null);
        Test.stopTest();
        }
      
        
    }
}