@isTest
/*Class to test ScheduledDeleteAgentWorkSkills*/
private class TestScheduledDeleteAgentWorkSkills {
    
    @testSetup
    //test Setup method : Added as part of review now fix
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
        
       
        insert testUser;
    }
    
    @isTest
    /*Method to Validate if AgentWorkSkill record exist on schedule job*/
    static void testScheduledDeleteAgentWorkSkills() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Query for an existing AgentWorkSkill record with a closed WorkItem created more than 30 days ago
        AgentWorkSkill existingWorkSkill = null;
        try {
            existingWorkSkill = [
                SELECT Id FROM AgentWorkSkill WHERE AgentWork.WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30 LIMIT 1
            ];
           
        } catch (QueryException e) {
          CreateLogMessage.logMessageRecord('testScheduledDeleteAgentWorkSkills', 'TestScheduledDeleteAgentWorkSkills', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }

        Test.startTest();
        // Schedule the batch class with the SOQL query as a parameter
        String query = 'SELECT Id FROM AgentWorkSkill WHERE AgentWork.WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30';
        ScheduledDeleteAgentWorkSkills scheduledJob = new ScheduledDeleteAgentWorkSkills();
        scheduledJob.query = query;
        System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);

        Test.stopTest();

        // Verify that the AgentWorkSkill record still exists after the batch job is scheduled
        if (existingWorkSkill?.Id != null) {
            List<AgentWorkSkill> existingWorkSkills = [SELECT Id FROM AgentWorkSkill WHERE Id = :existingWorkSkill.Id];
            
            System.assertEquals(1, existingWorkSkills.size(), 'Expected existingWorkSkills to contain exactly one item.');
        } 
        }
    }
}