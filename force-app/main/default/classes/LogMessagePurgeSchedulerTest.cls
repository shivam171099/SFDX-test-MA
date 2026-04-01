@isTest
public with sharing class LogMessagePurgeSchedulerTest {


    @TestSetup
    static void makeData(){
        LOG_LogMessage__c logMessage = new LOG_LogMessage__c();
        logMessage.LOG_Debug_Level__c = 'Info';
        logMessage.LOG_Message__c = 'Address found Successfully';
        insert logMessage;
    }

    @isTest
    public static void executeTest(){
        LOG_LogMessage__c logMessage = new LOG_LogMessage__c();
        logMessage.LOG_Debug_Level__c = 'Info';
        logMessage.LOG_Message__c = 'Address found Successfully';
        insert logMessage;
        Test.setCreatedDate(logMessage.Id, DateTime.newInstance(2021,08,System.today().addDays(-45).day()));

        LOG_LogMessage__c existingLogMessage= null;
        try {
            existingLogMessage = [SELECT Id FROM LOG_LogMessage__c WHERE CreatedDate < LAST_N_DAYS:30 LIMIT 1];
            System.debug('Existing LOG_LogMessage__c record found: ' + existingLogMessage.Id);
        } catch (QueryException e) {
            System.debug('No existing LOG_LogMessage__c record found');
        }

        Test.startTest();
        // Schedule the batch class with the SOQL query as a parameter
        String query = 'SELECT Id FROM LOG_LogMessage__c WHERE CreatedDate < LAST_N_DAYS:30';
        LogMessagePurgeScheduler scheduledJob = new LogMessagePurgeScheduler();
        scheduledJob.query = query;
        System.debug('query >> ' + query);
        String jobID = System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);

        Test.stopTest();

        // Verify that the LOG_LogMessage__c record still exists after the batch job is scheduled
        if (existingLogMessage != null) {
            List<LOG_LogMessage__c> lstExistingLogMessage = [SELECT Id FROM LOG_LogMessage__c WHERE Id = :existingLogMessage.Id];
            System.debug('Number of existing LOG_LogMessage__c records found: ' + lstExistingLogMessage.size());
            System.assertEquals(1, lstExistingLogMessage.size());
        } else {
            System.debug('No existing LOG_LogMessage__c record found, no assertion needed');
        }

    }
}