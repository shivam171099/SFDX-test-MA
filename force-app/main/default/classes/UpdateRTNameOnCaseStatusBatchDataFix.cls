/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  UpdateRTNameOnCaseStatusBatchDataFix
* @DESCRIPTION  :  Update Record Type Name on Case Status record
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  01/08/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

public with sharing class UpdateRTNameOnCaseStatusBatchDataFix implements Database.Batchable<SObject> {
    
    //Query Case Status record where Field_1131__c needs to be updated
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,Field_1043__c,Field_1131__c FROM CaseStatus__c WHERE Field_1043__c <> NULL WITH SECURITY_ENFORCED]);
    }
    
    //Update Field_1131__c on Case Status
    public void execute(Database.BatchableContext BC, List<CaseStatus__c> scope) {
        Map<String, Id> caseStatusToCaseMap = new Map<String, Id>();
        for(CaseStatus__c cs: scope){
            caseStatusToCaseMap.put(cs.Field_1043__c,cs.Id);
        }

        Map<Id,CaseStatus__c> caseStatusMapToUpdate = new Map<Id,CaseStatus__c>();
        for(Case caseRec : [SELECT Id,Record_Type_Name__c,CaseNumber FROM Case WHERE CaseNumber IN :caseStatusToCaseMap.keySet() WITH SECURITY_ENFORCED]){
            if(caseStatusToCaseMap.containsKey(caseRec.CaseNumber)){
                caseStatusMapToUpdate.put(caseStatusToCaseMap.get(caseRec.CaseNumber), new CaseStatus__c(Id = caseStatusToCaseMap.get(caseRec.CaseNumber),Field_1131__c = caseRec.Record_Type_Name__c));
            }
        }

        if (!caseStatusMapToUpdate.keySet().isEmpty()) {
            update caseStatusMapToUpdate.values();
        }
    }
    
    //Add any post-processing logic here
    public void finish(Database.BatchableContext BC) {
        // Optional: Add any post-processing logic here
        Boolean isEmptyBlock = true;
    }
}