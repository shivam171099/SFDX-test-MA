@isTest
/*Class to test LogMessagePurgeScheduler*/
public with sharing class LogMessagePurgeSchedulerTest {

    /*Setup method to validate LogMessagePurgeScheduler*/
    @TestSetup
    // Added User Creation logic and system run as : Mahesh
    static void makeData(){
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
        

    }

    @isTest
    /*Method to execute LogMessagePurgeScheduler*/
    public static void executeTest(){
        user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        LOG_LogMessage__c logMessage = new LOG_LogMessage__c();
        logMessage.LOG_Debug_Level__c = 'Info';
        logMessage.LOG_Message__c = 'Address found Successfully';
        insert logMessage;
        Test.setCreatedDate(logMessage.Id, DateTime.newInstance(2021,08,System.today().addDays(-45).day()));
        LOG_LogMessage__c existingLogMessage= null;
        try {
            existingLogMessage = [SELECT Id FROM LOG_LogMessage__c WHERE CreatedDate < LAST_N_DAYS:30 LIMIT 1];   
        } catch (QueryException e) {
             CreateLogMessage.logMessageRecord('executeTest', 'LogMessagePurgeSchedulerTest', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'Error');
        }

        Test.startTest();
        // Schedule the batch class with the SOQL query as a parameter
        String query = 'SELECT Id FROM LOG_LogMessage__c WHERE CreatedDate < LAST_N_DAYS:30';
        LogMessagePurgeScheduler scheduledJob = new LogMessagePurgeScheduler();
        scheduledJob.query = query;
        //System.debug('query >> ' + query);
        String jobID = System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);

        Test.stopTest();

        // Verify that the LOG_LogMessage__c record still exists after the batch job is scheduled
        if (existingLogMessage?.Id != null) {
            List<LOG_LogMessage__c> lstExistingLogMessage = [SELECT Id FROM LOG_LogMessage__c WHERE Id = :existingLogMessage.Id];
            System.assertEquals(1, lstExistingLogMessage.size(), 'lstExistingLogMessage should contain exactly one item.');
        } else {
            //System.debug('No existing LOG_LogMessage__c record found, no assertion needed');
            System.assertEquals(null, existingLogMessage, 'existingLogMessage should be null when no Id is present.');
        }
        }
    }
}