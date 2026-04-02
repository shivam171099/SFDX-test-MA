/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_ScheduledBatchTriggerTextMessage 
* @DESCRIPTION  :  This is Schedulable class which executes EA_BatchTriggerTextMessages, allowing it to be scheduled for execution at specific times within Salesforce.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/9/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
/* This is Schedulable class which executes EA_BatchTriggerTextMessages, allowing it to be scheduled for execution at specific times within Salesforce.
*/
global with sharing class EA_ScheduledBatchTriggerTextMessage implements Schedulable  {
    //Executes EA_BatchTriggerTextMessages batch class
    global void execute(SchedulableContext ctx) {
        EA_BatchTriggerTextMessages batchJob = new EA_BatchTriggerTextMessages();
        Database.executeBatch(batchJob);
    }
}