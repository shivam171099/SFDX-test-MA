@isTest
/*class is to test CreateLogMessage*/
public class CreateLogMessageTest {
    @testSetup
    // Method to set Data : Added Mahesh to fix review now violation
    static void setupTestData(){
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
        
        System.debug('testUser  '+testUser.DigestFrequency);
        insert testUser;
    }
    /*Method to validate logMessageRecord */
     @isTest 
    static void logMessageRecordTest() {
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        CreateLogMessage.logMessageRecord('Test','Test','Test','Error');
         List<LOG_LogMessage__c> logMessages = [SELECT Id FROM LOG_LogMessage__c];
        System.assert(!logMessages.isEmpty(), 'logMessages should not be empty.');
        }
    }
}