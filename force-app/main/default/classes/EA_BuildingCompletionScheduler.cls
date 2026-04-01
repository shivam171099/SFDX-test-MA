/*
------------------------------------------------
* @NAME             :   EA_BuildingCompletionScheduler 
* @DESCRIPTION      :   Scheduler to run Building Completion Report batch at end of day
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   11/03/2026(DD/MM/YYYY)
* @CR               :   DHC-5368
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_BuildingCompletionScheduler implements Schedulable {
    
    // Required by Schedulable interface - called when scheduled job runs
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new EA_BuildingCompletionBatch());
    }
    
    // For testing/manual execution
    public static Id runNow() {
        return Database.executeBatch(new EA_BuildingCompletionBatch());
    }
}