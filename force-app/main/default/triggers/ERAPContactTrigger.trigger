trigger ERAPContactTrigger on Contact (before delete, before insert, before update, after insert, after update) {

   

    if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }
   if(Trigger.isBefore){
    if(Trigger.isInsert || Trigger.isUpdate){
        ContactTriggerHandler.populateOtherAddress(Trigger.oldMap, Trigger.new);
        }
    }
    
     // Skip trigger execution for Housing Help MA Site Guest User to prevent permission issues
    // After trigger logic for duplicate detection and account creation
    if (UserInfo.getName() == 'Apply Housing Help MA Site Guest User') { return;
    }else if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate) && !Test.isRunningTest()){
            // Call duplicate detection with field change filtering and recursion prevention
           ERAPLoginController.fetchDulplicateContacts(Trigger.new, Trigger.oldMap);
        }
}