trigger ERAPPaymentMethodsTrigger on Payment_Method__c (before delete) {

    if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }

}