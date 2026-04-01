global class DowngradeMemberUsersToLoginsScheduler  implements Schedulable {
    global String query='select id, profileId, user_type__c, lastlogindate from user where IsActive = true AND profile.name = \'MA Housing Customer Community Member\' and lastlogindate < LAST_N_Days:30 ORDER by lastlogindate  ASC';

    global void execute(SchedulableContext SC){
        DowngradeMemberUsersToLoginsBatch batchUsers = new DowngradeMemberUsersToLoginsBatch();
        batchUsers.query = this.query;
        Id batchJobIdAgentWork = Database.executeBatch(batchUsers, 1);
    }
}