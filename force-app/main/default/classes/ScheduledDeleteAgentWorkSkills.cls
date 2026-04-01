global class ScheduledDeleteAgentWorkSkills implements Schedulable  {
    global String query;
    global void execute(SchedulableContext ctx) {
        DeleteAgentWorkSkills batchJob = new DeleteAgentWorkSkills();
        batchjob.query = this.query;
        Database.executeBatch(batchJob);
    }
}