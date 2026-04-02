/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ScheduledBatchTimeoutCases
* @DESCRIPTION  :  This class invokes BatchTimeoutCases batch class
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
global class ScheduledBatchTimeoutCases implements Schedulable  {
    
    //Invokes BatchTimeoutCases batch class
    global void execute(SchedulableContext ctx) {
        BatchTimeoutCases batchJob = new BatchTimeoutCases();
        Database.executeBatch(batchJob);
    }
}