/*
*********************************************************
Apex Class Name    : EA_SignatureTaskLineItemTriggerHandler
Created Date       : November 4, 2025
@description       : Handler class for SignatureTaskLineItem trigger
@author            : Ashwini
Modification Log:
Ver   Date         Author                               Modification
*********************************************************
*/
public with sharing class EA_SignatureTaskLineItemTriggerHandler {
    
    /*
    *********************************************************
    @Method Name    : validateAssessmentTaskVisitStatus
    @author         : Ashwini
    @description    : Validates that SignatureTaskLineItem cannot be created if 
                      related AssessmentTask's Visit status is completed
    @param          : List<SignatureTaskLineItem> newSignatureTaskLineItems
    @return         : void
    ********************************************************
    */
    public static void validateAssessmentTaskVisitStatus(List<SignatureTaskLineItem> newSignatureTaskLineItems) {
        try {
            // Collect SignatureTask IDs from the new SignatureTaskLineItems
            Set<Id> signatureTaskIds = new Set<Id>();
            for (SignatureTaskLineItem lineItem : newSignatureTaskLineItems) {
                if (lineItem.ParentId != null) {
                    signatureTaskIds.add(lineItem.ParentId);
                }
            }
            
            if (signatureTaskIds.isEmpty()) {
                return;
            }
            
            // Query SignatureTask records and their related AssessmentTask records
            Map<Id, SignatureTask> signatureTaskMap = new Map<Id, SignatureTask>([
                SELECT Id, ParentTaskId, ParentTask.Parent.Status
                FROM SignatureTask 
                WHERE Id IN :signatureTaskIds 
                AND ParentTaskId != null WITH SECURITY_ENFORCED
                LIMIT 10000 
            ]);
            
            for (SignatureTaskLineItem lineItem : newSignatureTaskLineItems) {
                SignatureTask signatureTask = signatureTaskMap.get(lineItem.ParentId);
                
                if (lineItem.ParentId != null && 
                    signatureTaskMap.containsKey(lineItem.ParentId) && 
                    signatureTask.ParentTaskId != null && 
                    signatureTask.ParentTask?.Parent?.Status != null &&
                    signatureTask.ParentTask.Parent.Status.equalsIgnoreCase('Completed')) {
                    
                    lineItem.addError(System.Label.EA_AddSignatureError);
                }
            }
            
        } catch (Exception e) {
            // Log the error and add a generic error message
           CreateLogMessage.logMessageRecord('validateAssessmentTaskVisitStatus', 'EA_SignatureTaskLineItemTriggerHandler', 
                        'Error in validateAssessmentTaskVisitStatus: ' + e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
}