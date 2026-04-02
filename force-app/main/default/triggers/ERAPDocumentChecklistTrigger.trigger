trigger ERAPDocumentChecklistTrigger on Case_Checklist_Item__c (before delete) {

    if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }
}