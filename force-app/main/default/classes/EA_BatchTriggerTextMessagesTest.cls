/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchTriggerTextMessagesTest 
* @DESCRIPTION  :  This class updates EA_Send_Text_Message__c to true if case is in 45 days in Pending with Missing Documents substtaus or Waitwith List Presumptive sub status.Updation of EA_Send_Text_Message__c field invokes EA Text Messages flow to send text messages.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/24/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------    
*/
@istest
public with sharing class EA_BatchTriggerTextMessagesTest {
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
        contact.Consent_to_receiving_text_messages__c = 'Yes';
        insert contact;
  
       
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();

        
        Case cs1 = new Case();
        cs1.Renters_Contact__c = contact.Id;      
        cs1.status= 'Pending';
        cs1.EA_Case_Sub_Status__c = 'Missing Documents';
        cs1.RecordTypeId=caseTypeId;
        cs1.EA_Status_change_date__c = System.today().addDays(-40);
        insert cs1;
        
        
        Case cs2 = new Case();
        cs2.Renters_Contact__c = contact.Id;
        cs2.status= 'Waitlist';
        cs2.EA_Case_Sub_Status__c = 'Presumptive';
        cs2.RecordTypeId=caseTypeId;
		cs2.EA_Contact_List_Start_Date__c = System.today().addDays(-40);   
        insert cs2;
           

    }
    //tests BatchTriggerMessages method
	@isTest
    public static void batchTriggerMessagesTestMethod() { //Updated Method names to comply with a naming convention.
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
        EA_BatchTriggerTextMessages timeoutCases = new EA_BatchTriggerTextMessages();
        Id batchId = Database.executeBatch(timeoutCases,200);
        System.assertNotEquals(batchId, null, 'Expected batchId to be not null.');
    	Test.stopTest();
        }
    }
}