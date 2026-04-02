/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME             :   EA_FollowUpSchedulingScheduler 
* @DESCRIPTION      :   Scheduler to run Follow-up Scheduling Notice batch at end of day
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   16/03/2026(DD/MM/YYYY)
* @CR               :   DHC-5368
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_FollowUpSchedulingScheduler implements Schedulable {
    
    // Required by Schedulable interface - called when scheduled job runs
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new EA_FollowUpSchedulingBatch());
    }
    
    // For testing/manual execution
    public static Id runNow() {
        return Database.executeBatch(new EA_FollowUpSchedulingBatch());
    }
}