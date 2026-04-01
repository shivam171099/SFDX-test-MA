@isTest
public with sharing class AgentWorkPurgeSchedulerTest {
    @isTest
    public static void executeTest(){
        AgentWork existingAgentWork = null;
        try {
            existingAgentWork = [SELECT Id FROM AgentWork WHERE WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30 LIMIT 1];
            System.debug('Existing AgentWork record found: ' + existingAgentWork.Id);
        } catch (QueryException e) {
            System.debug('No existing AgentWork record found');
        }

        Test.startTest();
        // Schedule the batch class with the SOQL query as a parameter
        String query = 'SELECT Id FROM AgentWork WHERE WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30';
        AgentWorkPurgeScheduler scheduledJob = new AgentWorkPurgeScheduler();
        scheduledJob.query = query;
        System.debug('query >> ' + query);
        String jobID = System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);

        Test.stopTest();

        // Verify that the AgentWork record still exists after the batch job is scheduled
        if (existingAgentWork != null) {
            List<AgentWork> lstExistingAgentWork = [SELECT Id FROM AgentWork WHERE Id = :existingAgentWork.Id];
            System.debug('Number of existing AgentWork records found: ' + lstExistingAgentWork.size());
            System.assertEquals(1, lstExistingAgentWork.size());
        } else {
            System.debug('No existing AgentWork record found, no assertion needed');
        }

    }
}