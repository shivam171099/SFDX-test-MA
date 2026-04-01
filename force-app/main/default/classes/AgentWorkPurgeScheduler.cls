global class AgentWorkPurgeScheduler  implements Schedulable {
    global String query;
    global void execute(SchedulableContext SC){
        AgentWorkPurgeBatch batchAgentWork = new AgentWorkPurgeBatch();
        batchAgentWork.query = this.query;
        Id batchJobIdAgentWork = Database.executeBatch(batchAgentWork, 200);
    }
}