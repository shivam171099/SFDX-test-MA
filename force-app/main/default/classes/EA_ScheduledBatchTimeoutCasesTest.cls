/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_ScheduledBatchTimeoutCasesTest 
* @DESCRIPTION  :  Test class to schedule EA_ScheduledBatchTimeoutCases
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/24/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Mahesh                       7/17/2025                    Added Test setup method to fix Review Now Violation
----------------------------------------------------------------------------------------------------------------------------------    
*/

@isTest
public class EA_ScheduledBatchTimeoutCasesTest {
     /*testSetup method for EA_ScheduledBatchTimeoutCases */
    @testSetup static void setupTestData() {
        // Test Setup Method Added: Mahesh
        // Ensure Admin UserRole exists for test context
        if ([SELECT COUNT() FROM UserRole WHERE Name = 'Admin'] == 0) {
            UserRole adminRole = new UserRole(Name = 'Admin');
            insert adminRole;
        }
    }
// Test Excuter Method
    @isTest static void testExecute() {
        UserRole adminRole = [SELECT Id FROM UserRole WHERE Name = 'Admin' LIMIT 1];
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];

        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';

        User testUser = new User(
            Alias = 'standt',
            Email = 'standardusr@testorg.com',
            UserRoleId = adminRole.Id,
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = prof.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUserName
        );
        insert testUser;

        System.runAs(testUser) {
            Test.startTest();
            // Schedule the job
            String scheduleTime  = '0 0 0 3 9 ? 2042';
            String jobId = System.schedule('Test Scheduled Batch', scheduleTime, new EA_ScheduledBatchTimeoutCases());
            Test.stopTest();

            // Verify the batch job executed
            System.assertNotEquals(jobId, NULL, 'Job Id Should not be Null');
        }
    }
}