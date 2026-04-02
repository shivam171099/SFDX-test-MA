trigger ERAPProviderTrigger on ERAP_Provider__c (before delete) {

    if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }

}