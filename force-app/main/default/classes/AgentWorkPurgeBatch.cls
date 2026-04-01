/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  AgentWorkPurgeBatch 
* @DESCRIPTION  :  
* @AUTHOR       :  Salesforce Admin1
* @DATE         :  8/2/2023
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION 
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------Added as part of review now fix:Sunitha 
*/
global class AgentWorkPurgeBatch implements Database.Batchable<SObject>{

    global String query;
    /*Constructor for AgentWorkPurgeBatch - Added as part of review now fix:Sunitha */
    global AgentWorkPurgeBatch(){

    }
   /*Returns the records to process - Added as part of review now fix:Sunitha */
    global Database.QueryLocator start(Database.BatchableContext context){
       
        return Database.getQueryLocator(query);
    }
    /*executes the AgentWork - Added as part of review now fix:Sunitha */
    global void execute(Database.BatchableContext context, List<sObject> scope){
        List<AgentWork> agentWorkToDelete = (List<AgentWork>) scope;
        if(!agentWorkToDelete.isEmpty()){
           
            delete agentWorkToDelete;
        }

    }
    /*finsh method - Added as part of review now fix:Sunitha */
    global void finish(Database.BatchableContext context) {
        
    }
}