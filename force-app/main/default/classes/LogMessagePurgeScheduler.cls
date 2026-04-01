global class LogMessagePurgeScheduler  implements Schedulable {
    global String query;
    global void execute(SchedulableContext SC){
        LogMessagePurgeBatch batchLogMessage = new LogMessagePurgeBatch();
        batchLogMessage.query = this.query;
        Id batchJobIdbatchLogMessage = Database.executeBatch(batchLogMessage, 200);
    }
}