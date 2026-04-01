global class DeleteAgentWorkSkills implements Database.Batchable<sObject> {

    global String query;

    global DeleteAgentWorkSkills() {
      
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<sObject> scope) {
        List<AgentWorkSkill> agentWorkSkillsToDelete = (List<AgentWorkSkill>) scope;
        delete agentWorkSkillsToDelete;
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('Batch Job to delete Agent Work Skills records has completed');
    }
}