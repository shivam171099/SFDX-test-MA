/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_AssignPSGroupTest 
* @DESCRIPTION  :  This class is to test EA_AssignPSGroup
* @AUTHOR       :  
* @DATE         :  
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
* Mahesh                     7/18/2025                    Updated System as run method in test class
--------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public with sharing class EA_AssignPSGroupTest {
    @testSetup
    // Test Setup Method
    static void setupTestData() {
        // Create a test system administrator user
        UserRole adminRole = [SELECT Id FROM UserRole WHERE Name = 'Admin' LIMIT 1];
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        //Used as a local variable since it is used in only one method: Review Now changes
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(
            Alias = 'standt', 
            Email = 'standarduser2222@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id, 
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUserName,
            UserRoleId = adminRole.Id
        );
        insert u;
        System.runAs(u) {
            // Create an Account
            String firstName = 'Test';
            String lastName = 'Test';
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
            
            Account account = new Account();
            account.Name = 'Utility'; 
            account.RecordTypeId = recordTypeId;
            insert account;  

            // Create Contacts
            List<Contact> contactList = new List<Contact>();
            for (Integer i = 0; i < 5; i++) {
                contactList.add(new Contact(
                    FirstName = 'Test',
                    LastName = 'Contact' + i,
                    AccountId = account.Id
                ));
            }
            insert contactList;

            // Create Profiles
            Profile profileMaHousing = [SELECT Id FROM Profile WHERE Name = 'MA Housing Customer Community' LIMIT 1];
           
            // Create Users
            List<User> users = new List<User>();
            Integer i = 0;
            for (Contact contact : contactList) {
                users.add(new User(
                    FirstName = 'Test',
                    LastName = 'User' + i,
                    Email = 'testuser' + i + '@example.com',
                    Username = 'testuser' + i + '@example.com',
                    Alias = 'tuser' + i,
                    TimeZoneSidKey = 'America/Los_Angeles',
                    LocaleSidKey = 'en_US',
                    EmailEncodingKey = 'UTF-8',
                    LanguageLocaleKey = 'en_US',
                    ProfileId = profileMaHousing.Id,
                    IsActive = true,
                    ContactId = contact.Id
                ));
                i++;
            }
            insert users;
        }
    }

    @isTest
    // Test Batch Excution Method
    static void testBatchExecution() {
         user usr = [select id,UserRoleId,Email from user where Email='standarduser2222@testorg.com' Limit 1 ];
        System.runAs(usr){
        // Start the test
        Test.startTest();
        // Instantiate the batch class
        EA_AssignPSGroup batch = new EA_AssignPSGroup();
        Id batchId = Database.executeBatch(batch);
		System.assertNotEquals(batchId, null, 'batchId should not be null after operation');
        // End the test
        Test.stopTest();
        }

    }
}