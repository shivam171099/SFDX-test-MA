//Trigger on account
trigger ERAPAccountTrigger on Account (before delete, after delete) {
    
    //block user from deleting the account records if it is not Person Account
    if (Trigger.isdelete && Trigger.isBefore){
        for(Account acc : Trigger.old){
            if(!acc.IsPersonAccount){
                ERAPApplicationController.DeleteValidation(Trigger.old);
            }
        }
    }else if(Trigger.isdelete && Trigger.isAfter){
        //allow user to merge person accounts which eventually deletes person account
        AccountTriggerHandler.determineNewMasterAfterMerge(Trigger.old);
    }
}