global class ScheduledBatchTimeoutCases implements Schedulable  {
    global void execute(SchedulableContext ctx) {
        BatchTimeoutCases batchJob = new BatchTimeoutCases();
        Database.executeBatch(batchJob);
    }
}