trigger HousingCaseCommentTrigger on CaseComment (before update,before delete) {
    string action = null;
    if (trigger.isBefore && Trigger.isupdate){
        action = 'Update';
        ERAPApplicationController.restrictCaseManagerToModifyCaseComment(trigger.new,action);
    }
    else if (trigger.isbefore && Trigger.isdelete){
         action = 'Delete';
         ERAPApplicationController.restrictCaseManagerToModifyCaseComment(Trigger.old,action);
    }
}