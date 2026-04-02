trigger ERAPCaseTrigger on Case (before update, before delete,after update) {
    
    if (Trigger.isupdate){
        ERAPApplicationController.caseReadyforPaymentValidation(Trigger.oldMap, Trigger.newMap);
        if(Trigger.isAfter){
            EA_CaseTriggerController.getLatitudeAndLongitude(Trigger.oldMap, Trigger.new);
            EA_CaseEmailHandler.sendAppealEmail(Trigger.oldMap, Trigger.new);
            // Fetch duplicate contacts when case status changes from Draft to any other status
            CaseTriggerHandler.fetchDuplicateContactsOnStatusChange(Trigger.oldMap, Trigger.newMap);
        } 
    }
    else if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
    }
    
    
}