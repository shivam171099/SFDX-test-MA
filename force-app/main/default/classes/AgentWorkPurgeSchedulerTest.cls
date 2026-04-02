@isTest
/*Class to test AgentWorkPurgeScheduler*/
public with sharing class AgentWorkPurgeSchedulerTest {
    
    //test Setup method : Added as part of review now fix
    @testSetup static void setupTestData(){
        // Create an Account
        Account accToInsert = new Account(Name = 'Test Account');
        insert accToInsert;
    }
    
    @isTest
    /*Method to execute AgentWorkPurgeScheduler*/
    public static void executeTest(){
        //inserted user as part of review now - to run test class in a specific persona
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
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            AgentWork existingAgentWork = null;
            try {
                existingAgentWork = [SELECT Id FROM AgentWork WHERE WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30 LIMIT 1];
                //System.debug('Existing AgentWork record found: ' + existingAgentWork.Id);
            } catch (QueryException e) {
                CreateLogMessage.logMessageRecord('executeTest', 'AgentWorkPurgeSchedulerTest', 'No existing AgentWork record found>>Line No.' + e.getLineNumber(), 'INFO');
            }
            
            Test.startTest();
            // Schedule the batch class with the SOQL query as a parameter
            String query = 'SELECT Id FROM AgentWork WHERE WorkItem.IsClosed = true AND CreatedDate < LAST_N_DAYS:30';
            AgentWorkPurgeScheduler scheduledJob = new AgentWorkPurgeScheduler();
            scheduledJob.query = query;
            
            System.schedule('Test Batch Job', '0 0 23 * * ?', scheduledJob);
            
            Test.stopTest();
            
            // Verify that the AgentWork record still exists after the batch job is scheduled
            if (existingAgentWork != null) {
                List<AgentWork> lstExistingAgentWork = [SELECT Id FROM AgentWork WHERE Id = :existingAgentWork.Id];
                CreateLogMessage.logMessageRecord('executeTest', 'AgentWorkPurgeSchedulerTest', 'Number of existing AgentWork records found: ' + lstExistingAgentWork.size(), 'INFO');
                System.assertEquals(1, lstExistingAgentWork.size(), 'Expected lstExistingAgentWork to contain exactly one item.');
            } else {
                CreateLogMessage.logMessageRecord('executeTest', 'AgentWorkPurgeSchedulerTest', 'No existing AgentWork record found, no assertion needed', 'INFO');
            }
        }
        }
    }