/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  LogMessagePurgeBatch
* @DESCRIPTION  :  Class to delete LOG_LogMessage__c records
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/

global class LogMessagePurgeBatch implements Database.Batchable<SObject>{

    global String query;

    //Empty Constructor
    global LogMessagePurgeBatch() {

    }

    //Queries all the LOG_LogMessage__c records that needs to be deleted
    global Database.QueryLocator start(Database.BatchableContext context){
        return Database.getQueryLocator(query);
    }
    
    //Deletes queried LOG_LogMessage__c records
    global void execute(Database.BatchableContext context, List<sObject> scope){
        List<LOG_LogMessage__c> logMessageToDelete = (List<LOG_LogMessage__c>) scope;
        if(!logMessageToDelete.isEmpty()){
            delete logMessageToDelete;
        }

    }
    
    //post processing logic
    global void finish(Database.BatchableContext context) {
    
    }
}