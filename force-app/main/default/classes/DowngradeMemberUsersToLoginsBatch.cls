// Batch to downgrade profile for users who have not logged to system from last 30 days.
global class DowngradeMemberUsersToLoginsBatch implements Database.Batchable<SObject>{

    global String query='select id, profileId, user_type__c, lastlogindate from user where IsActive = true AND profile.name = \'MA Housing Customer Community Member\' and lastlogindate < LAST_N_Days:30 ORDER by lastlogindate  ASC';
    // Constructor method
    global DowngradeMemberUsersToLoginsBatch(){

    }
	// Start method to query reocrds.
    global Database.QueryLocator start(Database.BatchableContext context){
        return Database.getQueryLocator(query);
    }
    //Execute method to handle the logic.
    global void execute(Database.BatchableContext context, List<sObject> scope){
        List<User> usrs = (List<User>) scope;
        if(!usrs.isEmpty()){
            Id profileId = [Select id, name from profile where name = 'MA Housing Customer Community' LIMIT 1].Id;

            for(User usr: usrs)
            {
                usr.profileId = profileId;
            }
            
            update usrs;
        }
      
      
    }
    // Finish method to hangle post executions logic.
    global void finish(Database.BatchableContext context) {
  
    }
}