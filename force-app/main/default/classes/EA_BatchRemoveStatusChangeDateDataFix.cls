/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchRemoveStatusChangeDateDataFix
* @DESCRIPTION  :  Remove EA_Status_change_date__c date on Submitted Cases
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  08/04/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

public with sharing class EA_BatchRemoveStatusChangeDateDataFix implements Database.Batchable<SObject> {
    /** @description Returns query locator for submitted cases with status change date */
	  public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,EA_Status_change_date__c FROM Case WHERE EA_Status_change_date__c != NULL AND Status = 'Submitted' AND RecordType.DeveloperName = 'EA_Family_Shelter' WITH SECURITY_ENFORCED]);
    }
    
    /** @description Removes status change date for cases not in Missing Documents */
    public void execute(Database.BatchableContext BC, List<Case> scope) {
        // Query CaseHistory to find cases that have been in 'Missing Documents' sub-status
        Map<Id, Boolean> caseIdToMissingDocumentsMap = new Map<Id, Boolean>();
        for (CaseHistory ch : [SELECT Id,NewValue,OldValue,CreatedDate,CaseId FROM CaseHistory WHERE Field = 'EA_Case_Sub_Status__c' AND CaseId IN :scope]) {
            if (ch.OldValue == 'Missing Documents') {
                caseIdToMissingDocumentsMap.put(ch.CaseId, true);
            }
        }

        List<Case> casesToUpdate = new List<Case>();
        for (Case c : scope) {
            if (!caseIdToMissingDocumentsMap.containsKey(c.Id)) {
                c.EA_Status_Change_Date__c = null;
                casesToUpdate.add(c);
            }
        }
         if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
        
    }
    
    /** @description Batch finish callback */
    public void finish(Database.BatchableContext BC) {
        
    }
}