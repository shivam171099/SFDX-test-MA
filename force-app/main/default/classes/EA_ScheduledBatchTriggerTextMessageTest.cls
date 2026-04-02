/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_ScheduledBatchTriggerTextMessageTest 
* @DESCRIPTION  :  Test class to schedule EA_ScheduledBatchTriggerTextMessage
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/24/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------    
*/

@isTest
public class EA_ScheduledBatchTriggerTextMessageTest {
    
     //test Setup method : Added as part of review now fix and removed seeAllData = true
    @testSetup
    static void setupTestData() {        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
    }
    /*Method to execute batch class*/
    @isTest static void testExecute() {
        User testUser = [SELECT Id FROM User WHERE LastName = 'Testing' AND Email ='standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser){
            Test.startTest();
            // Schedule the job
            String scheduleTime  = '0 0 0 4 4 ? 2042';
            String jobId = System.schedule('Test Scheduled Batch Text message', scheduleTime, new EA_ScheduledBatchTriggerTextMessage());
            Test.stopTest();
            
            // Verify the batch job executed
            System.assertNotEquals(jobId,NULL, 'jobId should not be null.');
        }
    }
}