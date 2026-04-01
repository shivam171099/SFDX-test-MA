/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  UpdateSSNOnContactBatchDataFixTest
* @DESCRIPTION  :  Update formatted SSN(XXX-XX-XXXX) on Contact
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  18/06/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/


@isTest
public class UpdateSSNOnContactBatchDataFixTest {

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
        System.runAs(testUser){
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
        
        contact.Formatted_SSN__c = null;
        
        update contact;
        
        //Create test account
        account accountOne = new account();
        accountOne.Name = 'Utility Test'; 
        accountOne.RecordTypeId=recordTypeId;
        insert accountOne;  
        
        //Create test contact
        contact contactOne = new contact();
        contactOne.FirstName = 'Test Contat1';
        contactOne.LastName = 'lastName';
        contactOne.SOA_Vendor_Code__c = '12345';
        contactOne.Birthdate=Date.today().addYears(-5);
        contactOne.Contact_Type__c = 'Household';
        contactOne.EA_ssn__c = '132465798';
        contactOne.Contact_Gender__c = 'Man (Boy, if child)';
        contactOne.Ethnicity__c = 'Hispanic/Latino';
        contactOne.Relationship__c = 'Spouse';
        contactOne.Is_HOH__c = true;
        insert contactOne;
            
        contactOne.Formatted_SSN__c = null;
        update contactOne;
        }
      
     
    }

    @isTest
    // Test Batch Execution
    static void testBatchExecution() {
       
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            UpdateSSNOnContactBatchDataFix batch = new UpdateSSNOnContactBatchDataFix();
            Database.executeBatch(batch);
            Test.stopTest();
    
            // Query the updated Contact records
            Contact updatedContact = [SELECT Formatted_SSN__c FROM Contact LIMIT 1];
            System.debug('updatedContact-->'+updatedContact);
            // Assert that the Formatted_SSN__c field has been updated
            System.assertEquals(false, updatedContact.Formatted_SSN__c  == null);
        }
    }
}