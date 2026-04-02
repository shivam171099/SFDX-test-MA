trigger ERAPUnitDetailsTrigger on Unit_Details__c (before delete) {
   if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }
}