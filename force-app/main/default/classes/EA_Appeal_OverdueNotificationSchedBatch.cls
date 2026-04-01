global class EA_Appeal_OverdueNotificationSchedBatch implements Schedulable {
    // Schedules the batch daily (callable with parameter). The scheduled job will run the non-backlog version.
    global void execute(SchedulableContext sc) {
    // Standard daily run (only cases where EA_Appeal_Received__c == today-28)
    EA_Appeal_OverdueNotificationBatch b = new EA_Appeal_OverdueNotificationBatch();
        Database.executeBatch(b, 200);
    }

    // Helper method to schedule from anonymous:
    // String cronExp = '0 0 2 * * ?'; // daily at 02:00 AM
    // System.schedule('Daily EA Appeal Overdue Notification', cronExp, new EA_Appeal_OverdueNotificationScheduler());
}