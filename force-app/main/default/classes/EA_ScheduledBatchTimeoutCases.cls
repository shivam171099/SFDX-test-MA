/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_ScheduledBatchTimeoutCases 
* @DESCRIPTION  :  This is Schedulable class which executes EA_BatchTimeoutCases, allowing it to be scheduled for execution at specific times within Salesforce.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/9/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
/* This is Schedulable class which executes EA_BatchTimeoutCases, allowing it to be scheduled for execution at specific times within Salesforce.
*/
global with sharing class EA_ScheduledBatchTimeoutCases implements Schedulable  {
    
    //executes EA_BatchTimeoutCases
    global void execute(SchedulableContext ctx) {
        EA_BatchTimeoutCases batchJob = new EA_BatchTimeoutCases();
        Database.executeBatch(batchJob);
    }
}