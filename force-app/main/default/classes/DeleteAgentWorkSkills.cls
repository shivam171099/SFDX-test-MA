/**
 * Batch class responsible for deleting AgentWorkSkill records that meet specific criteria.
 * This class implements Database.Batchable interface to process large volumes of AgentWorkSkill
 * records in batches, typically used to clean up closed work items that are older than a specified timeframe.
 */
global class DeleteAgentWorkSkills implements Database.Batchable<sObject> {

    global String query;

    /**
     * Default constructor for DeleteAgentWorkSkills batch class.
     * Initializes the batch job instance. The query string should be set externally
     * before executing the batch job to define which AgentWorkSkill records to process.
     */
    global DeleteAgentWorkSkills() {
      
    }

    /**
     * Start method of the Database.Batchable interface.
     * Returns a QueryLocator that defines the records to be processed by the batch job.
     * 
     * @param bc The BatchableContext containing information about the batch job
     * @return Database.QueryLocator containing the query results for AgentWorkSkill records to process
     */
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }

    /**
     * Execute method of the Database.Batchable interface.
     * Processes each batch of AgentWorkSkill records by deleting them from the database.
     * This method is called for each batch of records returned by the start method.
     * 
     * @param bc The BatchableContext containing information about the current batch execution
     * @param scope List of sObject records (AgentWorkSkill) to be processed in this batch
     */
    global void execute(Database.BatchableContext bc, List<sObject> scope) {
        List<AgentWorkSkill> agentWorkSkillsToDelete = (List<AgentWorkSkill>) scope;
        delete agentWorkSkillsToDelete;
    }

    /**
     * Finish method of the Database.Batchable interface.
     * Called after all batches have been processed. Logs completion message for monitoring purposes.
     * This method can be used for post-processing activities or cleanup operations.
     * 
     * @param bc The BatchableContext containing information about the completed batch job
     */
    global void finish(Database.BatchableContext bc) {
        CreateLogMessage.logMessageRecord('DeleteAgentWorkSkills', 'finish', 'Batch Job to delete Agent Work Skills records has completed', 'INFO');
    }
}