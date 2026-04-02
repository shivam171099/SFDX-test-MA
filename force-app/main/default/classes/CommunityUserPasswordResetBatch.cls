/** @description Batch class to reset passwords for community users */
global class CommunityUserPasswordResetBatch implements Database.Batchable<SObject>{
    /** @description Returns query locator for community users */
     global Database.QueryLocator start(Database.BatchableContext bc) {
        // Change filters as needed for your community user definition
        return Database.getQueryLocator([SELECT Id, Email, Username FROM User WHERE Username LIKE '%.hhh' AND IsPartner = true AND Profile.Name = 'MA Partner Delegate Minimum Access' AND Email = 'debrg@yopmail.com']);
    }
    /** @description Resets password for each user in scope */
    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<User> usersToReset = (List<User>) scope;
        for (User usr : usersToReset) {
            try {
                System.resetPassword(usr.Id, true);
                System.debug('Password reset email sent to: ' + usr.Username);
            } catch (Exception e) {
                System.debug('Failed for ' + usr.Username + ': ' + e.getMessage());
            }
        }
    }
    /** @description Batch finish callback */
    global void finish(Database.BatchableContext bc) {
        System.debug('Batch finished.');
    }

}