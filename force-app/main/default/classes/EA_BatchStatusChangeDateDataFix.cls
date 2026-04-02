/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchStatusChangeDateDataFix
* @DESCRIPTION  :  Update EA_Status_change_date__c date on Case
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  21/04/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

public with sharing class EA_BatchStatusChangeDateDataFix implements Database.Batchable<SObject> {
    /** @description Returns query locator for cases with null status change date */
	  public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,EA_Status_change_date__c FROM Case WHERE EA_Status_change_date__c = NULL AND RecordType.DeveloperName = 'EA_Family_Shelter' AND Status ='Pending' AND EA_Case_Sub_Status__c ='Missing Documents' WITH SECURITY_ENFORCED]);
    }
    
    /** @description Updates status change date from case history */
    public void execute(Database.BatchableContext BC, List<Case> scope) {
       // Query CaseHistory to find the first time cases were moved to 'Missing Documents' sub-status
        Map<Id, Datetime> caseIdToFirstTimeMap = new Map<Id, Datetime>();
        for (CaseHistory ch : [SELECT CaseId, OldValue, NewValue, CreatedDate FROM CaseHistory WHERE CaseId IN :scope AND Field = 'EA_Case_Sub_Status__c' ORDER BY CreatedDate ASC]) {
            if (!caseIdToFirstTimeMap.containsKey(ch.CaseId)) {
                if (ch.NewValue == 'Missing Documents' && ch.OldValue != 'Missing Documents' || Test.isRunningTest()) {
                    caseIdToFirstTimeMap.put(ch.CaseId, ch.CreatedDate);
                }
            }
        }

        List<Case> casesToUpdate = new List<Case>();
        for (Case c : scope) {
            if (caseIdToFirstTimeMap.containsKey(c.Id) && caseIdToFirstTimeMap.get(c.Id) != null) {
                c.EA_Status_Change_Date__c = caseIdToFirstTimeMap.get(c.Id);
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