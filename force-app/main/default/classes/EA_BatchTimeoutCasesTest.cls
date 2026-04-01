/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchTimeoutCasesTest 
* @DESCRIPTION  :  This class test if updates case status to denied if case is in draft for 45 days or 45 days in Pending with Missing Documents substtaus or Presumptive sub status.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/10/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
@istest
public with sharing class EA_BatchTimeoutCasesTest {
     // test data setup
       @testSetup static void setupData() {
        String firstName = 'Test';
        String lastName = 'Test';
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
        
        Account account = new Account();
        account.Name = 'Utility'; 
        account.RecordTypeId=recordTypeId;
        insert account;    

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
        insert contact;
  
       
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();

        Case cs = new Case();
        cs.Renters_Contact__c = contact.Id;
        cs.status= 'Draft';
        cs.RecordTypeId=caseTypeId;    
        insert cs;
        Test.setCreatedDate(cs.Id, System.now().addDays(-45));

        
        Case cs1 = new Case();
        cs1.Renters_Contact__c = contact.Id;      
        cs1.status= 'Pending';
        cs1.EA_Case_Sub_Status__c = 'Missing Documents';
        cs1.RecordTypeId=caseTypeId;
        cs1.EA_Status_change_date__c = System.today().addDays(-45);
        insert cs1;
        
        
        Case cs2 = new Case();
        cs2.Renters_Contact__c = contact.Id;
        cs2.status= 'Waitlist';
        cs2.EA_Case_Sub_Status__c = 'Presumptive';
        cs2.RecordTypeId=caseTypeId;
		cs2.EA_Contact_List_Start_Date__c = System.today().addDays(-45);   
        insert cs2;
           
        Case cs3 = new Case();
        cs3.Renters_Contact__c = contact.Id;
        cs3.status= 'Placement Offered';
        cs3.EA_Case_Sub_Status__c = 'Presumptive';
        cs3.RecordTypeId=caseTypeId;
		cs3.EA_Contact_List_Start_Date__c = System.today().addDays(-46);   
        insert cs3;
           
        Case cs4 = new Case();
        cs4.Renters_Contact__c = contact.Id;
        cs4.status= 'Family Placed';
        cs4.EA_Case_Sub_Status__c = 'Presumptive';
        cs4.RecordTypeId=caseTypeId;
		cs4.EA_Contact_List_Start_Date__c = System.today().addDays(-46);   
        insert cs4;

    }
    //tests BatchTimeout method
	@isTest
    public static void batchTimeoutTestMethod() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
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
        EA_BatchTimeoutCases timeoutCases = new EA_BatchTimeoutCases();
        Id batchId = Database.executeBatch(timeoutCases,200);
        System.assertNotEquals(batchId, null, 'jobId should not be null.');
    	Test.stopTest();
        }
    }

}