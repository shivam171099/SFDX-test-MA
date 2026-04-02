trigger ERAPExpenseDetailsTrigger on Expense_Detail__c (before delete) {

    if (Trigger.isdelete){
        ERAPApplicationController.DeleteValidation(Trigger.old);
   }
}