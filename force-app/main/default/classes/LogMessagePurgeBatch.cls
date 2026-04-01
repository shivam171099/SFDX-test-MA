global class LogMessagePurgeBatch implements Database.Batchable<SObject>{

    global String query;

    global LogMessagePurgeBatch() {

    }

    global Database.QueryLocator start(Database.BatchableContext context){
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext context, List<sObject> scope){
        List<LOG_LogMessage__c> logMessageToDelete = (List<LOG_LogMessage__c>) scope;
        if(!logMessageToDelete.isEmpty()){
            System.debug('logMessageToDelete >> ' + logMessageToDelete);
            delete logMessageToDelete;
        }

    }
    global void finish(Database.BatchableContext context) {
        System.debug('Batch Job to delete Log Messages records has completed');
    }
}