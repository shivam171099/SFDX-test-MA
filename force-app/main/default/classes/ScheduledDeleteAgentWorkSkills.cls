// Scheduler class for Scheduled Delete Agent Work Skills
global class ScheduledDeleteAgentWorkSkills implements Schedulable  {
    global String query;
    // Execute method to handle logic
    global void execute(SchedulableContext ctx) {
        DeleteAgentWorkSkills batchJob = new DeleteAgentWorkSkills();
        batchjob.query = this.query;
        Database.executeBatch(batchJob);
    }
}