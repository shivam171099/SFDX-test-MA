@isTest
private class TestScheduledDeleteAgentWorkSkills {
    @isTest
    static void testScheduledDeleteAgentWorkSkills() {
        // Query for an existing AgentWorkSkill record with a closed WorkItem created more than 30 days ago
        AgentWorkSkill existingWorkSkill = null;
        try {
            existingWorkSkill = [
                SELECT Id FROM AgentWorkSkill WHERE AgentWork.WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30 LIMIT 1
            ];
            System.debug('Existing AgentWorkSkill record found: ' + existingWorkSkill.Id);
        } catch (QueryException e) {
            System.debug('No existing AgentWorkSkill record found');
        }

        Test.startTest();
        // Schedule the batch class with the SOQL query as a parameter
        String query = 'SELECT Id FROM AgentWorkSkill WHERE AgentWork.WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30';
        ScheduledDeleteAgentWorkSkills scheduledJob = new ScheduledDeleteAgentWorkSkills();
        scheduledJob.query = query;
        String jobID = System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);

        Test.stopTest();

        // Verify that the AgentWorkSkill record still exists after the batch job is scheduled
        if (existingWorkSkill != null) {
            List<AgentWorkSkill> existingWorkSkills = [SELECT Id FROM AgentWorkSkill WHERE Id = :existingWorkSkill.Id];
            System.debug('Number of existing AgentWorkSkill records found: ' + existingWorkSkills.size());
            System.assertEquals(1, existingWorkSkills.size());
        } else {
            System.debug('No existing AgentWorkSkill record found, no assertion needed');
        }
    }
}