/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchRemoveStatusChangeDateDataTest
* @DESCRIPTION  :  Remove EA_Status_change_date__c date on Submitted Cases
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  22/04/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* Mahesh                      7/18/2025                   Added Test Setup Method 
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

@isTest
public class EA_BatchRemoveStatusChangeDateDataTest {
     @testSetup
    // Test Setup Method
    static void setup() {
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert testUser;
        
        String firstName = 'Test';
        String lastName = 'Test';
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
        
        //Create test account
        Account account = new Account();
        account.Name = 'Utility'; 
        account.RecordTypeId=recordTypeId;
        insert account;    

        //Create test contact
        Contact contact = new Contact();
        contact.FirstName = firstName;
        contact.LastName = lastName;
        contact.SOA_Vendor_Code__c = '12345';
        contact.Birthdate=Date.today().addYears(-5);
        contact.Contact_Type__c = 'Household';
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        contact.Is_HOH__c = false;
        insert contact;
       
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
        
         //Create test Case
        Case cs2 = new Case();
        cs2.Renters_Contact__c = contact.Id;
        cs2.status= 'Submitted';
        cs2.RecordTypeId=caseTypeId;
        cs2.EA_Status_change_date__c = System.Today();
        insert cs2;
           
 
         //Create test Case Recs
        Case cs3 = new Case();
        cs3.Renters_Contact__c = contact.Id;
        cs3.status= 'Pending';
        cs3.EA_Case_Sub_Status__c = 'Missing Documents';
        cs2.EA_Status_change_date__c = System.Today();
        cs3.RecordTypeId=caseTypeId;  
        insert cs3;
        
        cs3.status = 'Submitted';
        cs3.EA_Case_Sub_Status__c = '';
        update cs3;
        
        
    }

    @isTest
    // Execution Method
    static void testBatchExecution() {
         user usr = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(usr){
        //List<CaseHistory> caseHistories = [SELECT Id, Field, OldValue, NewValue, CaseId 
                                          // FROM CaseHistory 
                                          //WHERE Field = 'EA_Case_Sub_Status__c'];
        Test.startTest();
        EA_BatchRemoveStatusChangeDateDataFix batch = new EA_BatchRemoveStatusChangeDateDataFix();
        Database.executeBatch(batch);
        Test.stopTest();
        }
    }

}