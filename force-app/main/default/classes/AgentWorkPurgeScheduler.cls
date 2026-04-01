/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  AgentWorkPurgeScheduler 
* @DESCRIPTION  :  Schedules the AgentWorkPurgeBatch
* @AUTHOR       :  Salesforce Admin1
* @DATE         :  8/2/2023
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION 
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------Added as part of review now fix:Sunitha 
*/
global class AgentWorkPurgeScheduler  implements Schedulable {
    global String query;
    /*Schedules and run AgentWorkPurgeBatch - Added as part of review now fix:Sunitha*/
    global void execute(SchedulableContext SC){
        AgentWorkPurgeBatch batchAgentWork = new AgentWorkPurgeBatch();
        batchAgentWork.query = this.query;
        Id batchJobIdAgentWork = Database.executeBatch(batchAgentWork, 200);
    }
}