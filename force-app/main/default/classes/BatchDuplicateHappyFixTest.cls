@isTest
/*Class to test BatchDuplicateHappyFix*/
public class BatchDuplicateHappyFixTest{
 
    @testSetup
    /*Setup method to validate BatchDuplicateHappyFix*/
    static void setup() {
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        
        System.RunAs(testUser){
            List<contact> contactList = new List<contact>(); // Review Now Fix:Mahesh
            contactList.add(new Contact(
                LastName = 'Test1',
                MailingState = 'CA',
                MailingCity = 'San Francisco',
                MailingCountry = 'USA',
                MailingPostalCode = '94105',
                MailingStreet = '123 Market St',
                OtherState = null,
                Contact_Type__c = 'Household'
            ));
            contactList.add(new Contact(
                LastName = 'Test2',
                MailingState = 'NY',
                MailingCity = 'New York',
                MailingCountry = 'USA',
                MailingPostalCode = '10001',
                MailingStreet = '456 Broadway',
                OtherState = null,
                Contact_Type__c = ''
            ));
            insert contactList;
        }
    }
 
    @isTest
    /*Method to execute BatchDuplicateHappyFix*/
    static void testBatchExecution() {
        user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
            Test.startTest();
            BatchDuplicateHappyFix batch = new BatchDuplicateHappyFix();
            Database.executeBatch(batch);
            Test.stopTest();
            
            // Verify Assersation Review Now Fix:Mahesh
            List<contact> contactList = [SELECT Id, MailingState, MailingCity, MailingCountry, MailingPostalCode, MailingStreet, OtherState, OtherCity, OtherCountry, OtherPostalCode, OtherStreet FROM contact];
            for (contact contact : contactList) {
                System.assertEquals(contact.MailingState, contact.OtherState, 'MailingState and OtherState should be equal.');
                System.assertEquals(contact.MailingCity, contact.OtherCity, 'MailingCity and OtherCity should be equal.');
                System.assertEquals(contact.MailingCountry, contact.OtherCountry, 'MailingCountry and OtherCountry should be equal.');
                System.assertEquals(contact.MailingPostalCode, contact.OtherPostalCode, 'MailingPostalCode and OtherPostalCode should be equal.');
                System.assertEquals(contact.MailingStreet, contact.OtherStreet, 'MailingStreet and OtherStreet should be equal.');
            }
        }
    }
}