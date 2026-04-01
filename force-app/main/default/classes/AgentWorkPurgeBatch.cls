global class AgentWorkPurgeBatch implements Database.Batchable<SObject>{

    global String query;
    
    global AgentWorkPurgeBatch(){

    }

    global Database.QueryLocator start(Database.BatchableContext context){
        System.debug('query >> ' + query);
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext context, List<sObject> scope){
        List<AgentWork> agentWorkToDelete = (List<AgentWork>) scope;
        if(!agentWorkToDelete.isEmpty()){
            System.debug('agentWorkToDelete >> ' + agentWorkToDelete);
            delete agentWorkToDelete;
        }

    }
    global void finish(Database.BatchableContext context) {
        System.debug('Batch Job to delete Agent Work records has completed');
    }
}