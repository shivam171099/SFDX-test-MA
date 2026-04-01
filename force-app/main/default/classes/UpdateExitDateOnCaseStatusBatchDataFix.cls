/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  UpdateExitDateOnCaseStatusBatchDataFix
* @DESCRIPTION  :  Update Shelter Exit Date on Case Status record
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  19/11/2025(DD/MM/YYYY)
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

public with sharing class UpdateExitDateOnCaseStatusBatchDataFix implements Database.Batchable<SObject> {
    
    //Query Case Status record where Field_0406__c needs to be updated
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,Field_1043__c,Field_1131__c,Field_0406__c FROM CaseStatus__c WHERE Field_1043__c <> NULL]);
    }
    
    //Update Field_0406__c on Case Status
    public void execute(Database.BatchableContext BC, List<CaseStatus__c> scope) {
        Map<String, Id> caseStatusToCaseMap = new Map<String, Id>();
        for(CaseStatus__c cs: scope){
            caseStatusToCaseMap.put(cs.Field_1043__c,cs.Id);
        }

        Map<Id,CaseStatus__c> caseStatusMapToUpdate = new Map<Id,CaseStatus__c>();
        for(Case caseRec : [SELECT Id,Extended_LOS_Date_to_Exit__c,CaseNumber,LOS_Cohort__c FROM Case WHERE CaseNumber IN :caseStatusToCaseMap.keySet() AND RecordType.DeveloperName ='EA_Family_Shelter' WITH SECURITY_ENFORCED]){
            if(caseStatusToCaseMap.containsKey(caseRec.CaseNumber) && caseRec.Extended_LOS_Date_to_Exit__c <> NULL){
                caseStatusMapToUpdate.put(caseStatusToCaseMap.get(caseRec.CaseNumber), new CaseStatus__c(Id = caseStatusToCaseMap.get(caseRec.CaseNumber),Field_0406__c = caseRec.Extended_LOS_Date_to_Exit__c));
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