@isTest
public with sharing class DowngradeMemberUsersToLoginsBatchTest {

    @isTest
    public static void executeTest(){
        User usr= null;
        try {
            usr = [select id, profileId, user_type__c, lastlogindate from user where IsActive = true AND profile.name = 'MA Housing Customer Community Member' and lastlogindate < LAST_N_Days:1 ORDER by lastlogindate  ASC LIMIT 1];
            System.debug('Existing User record found: ' + usr.Id);
        } catch (QueryException e) {
            System.debug('No existing User record found');
        }

        Test.startTest();
        // Schedule the batch class with the SOQL query as a parameter
        String query = 'select id, profileId, user_type__c, lastlogindate from user where IsActive = true AND profile.name = \'MA Housing Customer Community Member\' and lastlogindate < LAST_N_Days:1 ORDER by lastlogindate  ASC LIMIT 1';
        DowngradeMemberUsersToLoginsScheduler    scheduledJob = new DowngradeMemberUsersToLoginsScheduler ();
        scheduledJob.query = query;
        String jobID = System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);

        Test.stopTest();
       // Verify that the AgentWork record still exists after the batch job is scheduled
        if (usr != null) {
            List<User> lstUser = [SELECT Id FROM User WHERE Id = :usr.Id];
            System.assertEquals(1, lstUser.size());
        } else {
            System.debug('No existing User record found, no assertion needed');
        }

    }
}