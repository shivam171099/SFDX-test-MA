/*------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  LogMessagePurgeScheduler
* @DESCRIPTION  :  Class to Schedule LogMessagePurgeBatch
* @AUTHOR       :  Salesforce Admin1 
* @DATE         :  8/2/2023
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
 - Addes as part of review now - Sunitha
------------------------------------------------------------------------------------------------------------------------------
*/
global class LogMessagePurgeScheduler  implements Schedulable {
    global String query;
    /*Scheduled LogMessagePurgeBatch - Added as part of review now fix:Sunitha*/
    global void execute(SchedulableContext SC){
        LogMessagePurgeBatch batchLogMessage = new LogMessagePurgeBatch();
        batchLogMessage.query = this.query;
        Id batchJobIdbatchLogMessage = Database.executeBatch(batchLogMessage, 200);
    }
}