trigger ERAPPalliumListItemTrigger on Pallium_List_Item__c (before delete) {

    if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }

}