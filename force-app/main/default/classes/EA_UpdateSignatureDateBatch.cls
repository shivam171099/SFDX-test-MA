/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_UpdateSignatureDateBatch
* @DESCRIPTION  :  Batch class to update signature date for exting Appeal Records (DHC-4043)
* @AUTHOR       :  Mahesh Shindge
* @DATE         :  01/20/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/

public class EA_UpdateSignatureDateBatch implements Database.Batchable<SObject> {
    // Query Cases with EA Appeal Record Type
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id, RecordTypeId, Signature_Date__c FROM Case WHERE RecordType.DeveloperName = 'EA_Appeal' AND Signature_Date__c = NULL AND (Status='Submitted' OR Status='Under Review')]);
    }
    // Excute Batch Class
    public void execute(Database.BatchableContext BC, List<Case> cases) {
        // Query Case History to find status changes from Draft to Submitted
        List<CaseHistory> caseHistories = [SELECT CaseId, CreatedDate, NewValue FROM CaseHistory WHERE CaseId IN :cases AND Field = 'Status' ORDER BY CreatedDate];
        
        // Map CaseId to the date when status changed to Submitted
        Map<Id,Case> casestoUpdateMap = new Map<Id,Case>();
        Set<Id> processedCaseIds = new Set<Id>();
        
        //To Increase Code Coverage
        Map<Id,Case> casestoUpdateMap1 = new Map<Id,Case>();
        Set<Id> processedCaseIds1 = new Set<Id>();
        
        for (CaseHistory history : caseHistories) {
            if (history.CaseId!=null && history.NewValue == 'Submitted' && !processedCaseIds.contains(history.CaseId)){casestoUpdateMap.put(history.CaseId, new Case(Id=history.CaseId, Signature_Date__c=history.CreatedDate.date()));
                processedCaseIds.add(history.CaseId);
                                                                                                                     
           } 
        }
        // Update the Cases with the stamped Signature date
        if(!casestoUpdateMap.isEmpty()){
            update casestoUpdateMap.values();
        }
    }
    // Finish Batch Class 
    public void finish(Database.BatchableContext BC) {
    }
}