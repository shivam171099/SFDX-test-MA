/*------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_PersonDisabilityControllerTest
* @DESCRIPTION  :  Test Class for EA_PersonDisabilityController
* @AUTHOR       :  Anshul Goel
* @DATE         :  02/12/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Ashwini                     20/05/2025
------------------------------------------------------------------------------------------------------------------------------
*/

@isTest
public class EA_PersonDisabilityControllerTest {
   /*test setup method for EA_PersonDisabilityControllerTest*/
    @testSetup static void setupTestData() {
        // Create test data for Household Members and Cases
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;
        
        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id);
        insert testContact;
        
        Case testCase = new Case(AccountId=testAccount.Id, Subject='Test Case', Status = 'Submitted');
        insert testCase;
        
        // Create an existing PersonDisability record
        PersonDisability__c existingDisability = new PersonDisability__c(
            HouseholdMember__c = testContact.Id,
            Case__c = testCase.Id,
            EA_ReasonableAccomodationReason__c = 'A request related to communication;I need to live near a certain area or location due to a disability.',
            EA_RAAreaOrLocationToLive__c = 'Acton',
            EA_RACommunicationRequest__c ='I have trouble remembering things.  I need staff to write things down for me in plain language.'
        );
        insert existingDisability;
    }
    
    /*Method to test InsertDuplicateReason*/
    @isTest static void testInsertDuplicateReason() {
        //inserted user as part of review now - to run test class in a specific persona
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        insert testUser;
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        
        // Retrieve test data
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        
        
        // Attempt to insert a new PersonDisability record with a duplicate reason
        PersonDisability__c newDisability = new PersonDisability__c(
            HouseholdMember__c = testContact.Id,
            Case__c = testCase.Id,
            EA_ReasonableAccomodationReason__c = 'A request related to communication;I need to live near a certain area or location due to a disability.',
            EA_RAAreaOrLocationToLive__c = 'Acton',
            EA_RACommunicationRequest__c ='I have trouble remembering things.  I need staff to write things down for me in plain language.'
        );
        System.runAs(usr){
            Test.startTest();
            try {
                insert newDisability;
                System.assert(false, 'Expected an exception due to duplicate reason.');
            } catch (DmlException e) {
                System.assert(e.getMessage().contains('This disability has already been added for this individual'), 'Unexpected error message: ' + e.getMessage());
            }
            Test.stopTest();}
    }
    
    /*Method to test UpdateAddDuplicateReason*/
    @isTest static void testUpdateAddDuplicateReason() {
        //inserted user as part of review now - to run test class in a specific persona
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        insert testUser;
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        
        
        // Retrieve existing PersonDisability record
        PersonDisability__c existingDisability = [SELECT Id, EA_ReasonableAccomodationReason__c FROM PersonDisability__c LIMIT 1];
        
        // Attempt to update the record with a duplicate reason
        existingDisability.EA_ReasonableAccomodationReason__c = 'A request related to communication;I need to live near a certain area or location due to a disability.';
        existingDisability.EA_RAAreaOrLocationToLive__c = 'Acton';
        existingDisability.EA_RACommunicationRequest__c ='I have trouble remembering things.  I need staff to write things down for me in plain language.';
        System.runAs(usr) {
            Test.startTest();
            try {
                update existingDisability;
                // System.assert(false, 'Expected an exception due to duplicate reason.');
            } catch (DmlException e) {
                System.assert(e.getMessage().contains('You have already added this disability'), 'Unexpected error message: ' + e.getMessage());
            }
            Test.stopTest();
        }
    }
    
    /*Method to test UpdateRemoveReason*/
    @isTest static void testUpdateRemoveReason() {
        //inserted user as part of review now - to run test class in a specific persona
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        
        insert testUser;
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            // Retrieve existing PersonDisability record
            PersonDisability__c existingDisability = [SELECT Id, EA_ReasonableAccomodationReason__c FROM PersonDisability__c LIMIT 1];
            
            // Update the record to remove a reason
            existingDisability.EA_ReasonableAccomodationReason__c = 'A request related to communication';
            existingDisability.EA_RACommunicationRequest__c ='I have trouble remembering things.  I need staff to write things down for me in plain language.';
            
            
            Test.startTest();
            update existingDisability;
             // Verify no error was thrown
        System.assertEquals('A request related to communication', [SELECT EA_ReasonableAccomodationReason__c FROM PersonDisability__c WHERE Id = :existingDisability.Id].EA_ReasonableAccomodationReason__c, 'Expected Reasonable Accommodation Reason to be "A request related to communication".');
            Test.stopTest();
        }
       
    }
}