/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchUpdateVersionOnCase
* @DESCRIPTION  :  Updated signed version on Case
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  17/03/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/


@isTest
public class EA_BatchUpdateVersionOnCaseTest {
	// This is a test setup method used to create records for testing.
    @testSetup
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
        
        System.RunAs(testUser){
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
            cs2.status= 'Termination Issued';
            cs2.EA_ReasonforTermination__c='Other reason and policy citation:';
            cs2.RecordTypeId=caseTypeId;
            insert cs2;
               
     
             //Create test Case Recs
            Case cs3 = new Case();
            cs3.Renters_Contact__c = contact.Id;
            cs3.status= 'Family Placed';
            cs3.EA_Case_Sub_Status__c = 'Presumptive P1';
            cs3.RecordTypeId=caseTypeId;  
            insert cs3;
        }
        
    }
	// This method is used to test the batch execution.
    @isTest
    static void testBatchExecution() {
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            EA_BatchUpdateVersionOnCase batch = new EA_BatchUpdateVersionOnCase();
            Database.executeBatch(batch);
            Test.stopTest();
    
            // Query the updated Case records
            Case updatedCase = [SELECT EA_User_Signed_Consent_Version__c FROM Case LIMIT 1];
    
            // Assert that the EA_User_Signed_Consent_Version__c field has been updated
            System.assertEquals('1', updatedCase.EA_User_Signed_Consent_Version__c);
    	}
    }
}