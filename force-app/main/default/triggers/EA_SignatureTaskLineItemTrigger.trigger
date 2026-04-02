//Trigger to block Additional Signature if Visit status is completed 
trigger EA_SignatureTaskLineItemTrigger on SignatureTaskLineItem (before insert) {
    if (Trigger.isBefore && Trigger.isInsert) {
        EA_SignatureTaskLineItemTriggerHandler.validateAssessmentTaskVisitStatus(Trigger.new);
    }
}