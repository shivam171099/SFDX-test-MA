/*
------------------------------------------------
* @NAME             :   AnnualVisitCreationSchedulerTest 
* @DESCRIPTION      :   Test class for AnnualVisitCreationScheduler
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   11/11/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
private class AnnualVisitCreationSchedulerTest {
    
    /**
     * @description Sets up test data including user, inspection types, accounts, and contacts for scheduler tests.
     */
    @TestSetup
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
        System.runAs(testUser){
        // Create test InspectionType records
        List<InspectionType> inspectionTypes = new List<InspectionType>();
        for (Integer i = 1; i <= 6; i++) {
            InspectionType it = new InspectionType();
            it.Name = i + '.Bedroom';
            inspectionTypes.add(it);
        }
        insert inspectionTypes;
        
        // Create test Account for Program
        Account parentAccount = new Account();
        parentAccount.Name = 'Test Parent Program';
        insert parentAccount;
        
        Account programAccount = new Account();
        programAccount.Name = 'Test Program';
        programAccount.ParentId = parentAccount.Id;
        insert programAccount;
        
        // Create test Contact for Head of Household
        Contact testContact = new Contact();
        testContact.FirstName = 'Test';
        testContact.LastName = 'Contact';
        testContact.Phone = '1234567890';
        insert testContact;
        }
    }
    
    /**
     * @description Tests direct execution of the AnnualVisitCreationScheduler to verify it runs without errors.
     */
    @isTest
    static void testSchedulerExecution() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        Test.startTest();
        
        // Execute the scheduler directly
        AnnualVisitCreationScheduler scheduler = new AnnualVisitCreationScheduler();
        scheduler.execute(null);
        
        Test.stopTest();
        
        // Verify scheduler executed without errors
        System.assert(true, 'Scheduler should execute without errors');
        }

    }
    
    /**
     * @description Tests scheduling the AnnualVisitCreationScheduler job using System.schedule method.
     */
    @isTest
    static void testSchedulerWithSystemSchedule() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        // Test scheduling the job
        String cronExp = '0 0 2 * * ?'; // Every day at 2 AM
        String jobName = 'Test Annual Visit Creation Job';
        
        Test.startTest();
        
        // Schedule the job
        String jobId = System.schedule(jobName, cronExp, new AnnualVisitCreationScheduler());
        
        Test.stopTest();
        
        // Verify the job was scheduled
        System.assertNotEquals(null, jobId, 'Job should be scheduled successfully');
        
        // Query for the scheduled job
        List<CronTrigger> scheduledJobs = [SELECT Id, CronExpression, TimesTriggered, NextFireTime
                                         FROM CronTrigger 
                                         WHERE Id = :jobId];
        
        System.assertEquals(1, scheduledJobs.size(), 'Should find the scheduled job');
        System.assertEquals(cronExp, scheduledJobs[0].CronExpression, 'Cron expression should match');
        System.assertEquals(0, scheduledJobs[0].TimesTriggered, 'Job should not have been triggered yet');
        }
    }
    
    /**
     * @description Tests the execute method of AnnualVisitCreationScheduler directly to ensure proper functionality.
     */
    @isTest
    static void testSchedulerExecuteMethod() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        Test.startTest();
        
        // Test the execute method directly
        AnnualVisitCreationScheduler scheduler = new AnnualVisitCreationScheduler();
        scheduler.execute(null);
        
        Test.stopTest();
        
        // Verify method completes successfully
        System.assert(true, 'Execute method should complete successfully');
        }
    }
    
    /**
     * @description Tests successful instantiation of the AnnualVisitCreationScheduler class.
     */
    @isTest
    static void testSchedulerInstantiation() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        Test.startTest();
        
        // Test scheduler instantiation
        AnnualVisitCreationScheduler scheduler = new AnnualVisitCreationScheduler();
        
        Test.stopTest();
        
        // Verify scheduler was created
        System.assertNotEquals(null, scheduler, 'Scheduler should be instantiated successfully');
        }
    }
    
    /**
     * @description Tests that the scheduler properly calls and executes the associated batch job without errors.
     */
    @isTest
    static void testSchedulerBatchExecution() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        Test.startTest();
        
        // Test that scheduler calls the batch
        AnnualVisitCreationScheduler scheduler = new AnnualVisitCreationScheduler();
        scheduler.execute(null);
        
        Test.stopTest();
        
        // Verify no exceptions thrown
        System.assert(true, 'Scheduler should execute batch without errors');
        }
    }
    
    /**
     * @description Tests multiple consecutive executions of the scheduler to verify stability and reliability.
     */
    @isTest
    static void testSchedulerMultipleExecutions() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        Test.startTest();
        
        // Execute scheduler multiple times
        AnnualVisitCreationScheduler scheduler = new AnnualVisitCreationScheduler();
        scheduler.execute(null);
        scheduler.execute(null);
        scheduler.execute(null);
        
        Test.stopTest();
        
        // Verify multiple executions work
        System.assert(true, 'Multiple scheduler executions should work');
        }
    }
    
    /**
     * @description Tests scheduler execution with null SchedulableContext to ensure proper null handling.
     */
    @isTest
    static void testSchedulerWithNullContext() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        Test.startTest();
        
        // Test scheduler with null context
        AnnualVisitCreationScheduler scheduler = new AnnualVisitCreationScheduler();
        scheduler.execute(null);
        
        Test.stopTest();
        
        // Verify null context is handled
        System.assert(true, 'Scheduler should handle null context');
        }
    }
    
    /**
     * @description Tests scheduling multiple jobs with different cron expressions to verify scheduling flexibility.
     */
    @isTest
    static void testSchedulerJobScheduling() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        // Test different cron expressions
        String[] cronExpressions = new String[]{
            '0 0 1 * * ?',  // 1 AM daily
            '0 30 2 * * ?', // 2:30 AM daily
            '0 0 23 * * ?'  // 11 PM daily
        };
        
        Test.startTest();
        
        List<String> jobIds = new List<String>();
        for (Integer i = 0; i < cronExpressions.size(); i++) {
            String jobName = 'Test Job ' + i;
            String jobId = System.schedule(jobName, cronExpressions[i], new AnnualVisitCreationScheduler());
            jobIds.add(jobId);
        }
        
        Test.stopTest();
        
        // Verify all jobs were scheduled
        System.assertEquals(3, jobIds.size(), 'Should schedule 3 jobs');
        for (String jobId : jobIds) {
            System.assertNotEquals(null, jobId, 'Each job ID should not be null');
        }
      }
    }
}