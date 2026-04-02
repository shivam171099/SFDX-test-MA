/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EACaseStatusUpdateDataFixTest 
* @DESCRIPTION  :  This class is to test EACaseStatusUpdateDataFix
* @AUTHOR       :  Sunitha
* @DATE         :  4/2/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
@istest
public class EACaseStatusUpdateDataFixTest {
    // This is a test setup method used to create the records used in testing.
    @testSetUp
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
         List<case> cases= new List<case>{
             new case(status= 'Terminated & Aid Pending',Renters_Contact__c = contact.Id,RecordTypeId=caseTypeId,EA_Status_change_date__c = System.today(), EA_ReasonforTermination__c='Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.'),
             new case(status= 'Terminated & Exited',Renters_Contact__c = contact.Id,RecordTypeId=caseTypeId,EA_Status_change_date__c = System.today(),EA_ReasonforTermination__c='Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.'),
             new case(status= 'Termination Issued',Renters_Contact__c = contact.Id,RecordTypeId=caseTypeId,EA_Status_change_date__c = System.today(),EA_ReasonforTermination__c='Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.')
         };   
        insert cases;
     }
    // This method is used to test the Case Status Update.
     @isTest
    public static void eaCaseStatusUpdateTest(){ //Updated Method names to comply with a naming convention.
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
      System.runAs(testUser) {
            Test.startTest();
            EACaseStatusUpdateDataFix batch = new EACaseStatusUpdateDataFix();
            Id batchId = Database.executeBatch(batch,200);
            Test.stopTest();
       List<Case> updateCases = [Select Id,Status, EA_Case_Sub_Status__c from case];
        for(Case cRecord :updateCases){
            if(cRecord.Status == 'Family Placed'){
                System.assertEquals('Terminated & Aid Pending',cRecord.EA_Case_Sub_Status__c);
            }else if(cRecord.Status == 'Family Exited'){
                System.assertEquals('Terminated & Exited',cRecord.EA_Case_Sub_Status__c);
            }
            
        }
      }
        
    }

}