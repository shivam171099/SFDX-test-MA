trigger ERAPIncomeTrigger on Income__c (before delete) {
   if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }
}