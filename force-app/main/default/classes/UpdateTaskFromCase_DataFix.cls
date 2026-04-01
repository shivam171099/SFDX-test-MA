/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  UpdateTaskFromCase_DataFix
* @DESCRIPTION  :  Update Task Status,SubStatus, Reason for Termination and Denial from Related Case(DHC-4720)
* @AUTHOR       :  Anshul Goel
* @DATE         :  10/07/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/


public with sharing class UpdateTaskFromCase_DataFix implements Database.Batchable<SObject> {
    public Database.QueryLocator start(Database.BatchableContext BC) {
        DateTime myDateTime = DateTime.newInstance(2025, 06, 25, 00, 00, 00);
        return Database.getQueryLocator([SELECT Id,WhatId,CreatedDate, Subject,EA_Status__c, EA_Case_Sub_Status__c,EA_Reason_for_Denial__c,EA_Reason_for_Termination__c FROM Task WHERE WhatId != '' and  What.type = 'Case' and CreatedDate <=: myDateTime]);
    }
    
    public void execute(Database.BatchableContext BC, List<Task> scope) {
        Set<String> CaseIDSet = new Set<String>();
        if(!scope.isEmpty()){
            for(Task tsk: scope){
                CaseIDSet.add(tsk.WhatId);
            }
        }
        if(!scope.isEmpty()){
            Map<String,Case> mapWhatIdVsCase = new Map<String,Case>([SELECT ID,EA_Reason_for_Denial__c,EA_ReasonforTermination__c,Status,EA_Case_Sub_Status__c From Case WHERE ID IN : CaseIDSet AND RecordType.DeveloperName = 'EA_Family_Shelter' WITH SECURITY_ENFORCED]);
            List<Task> taskList = new List<Task>();
            if(mapWhatIdVsCase != null){
                for(Task t: scope){
                    if(t.Subject == 'Email: Notice of Denial for EA Shelter' && mapWhatIdVsCase.get(t.WhatId).EA_Reason_for_Denial__c != ''){
                        t.EA_Reason_for_Denial__c = mapWhatIdVsCase.get(t.WhatId).EA_Reason_for_Denial__c;
                    }
                    else if(t.Subject == 'Email: Notice of Termination of Emergency Assistance (EA) Family Shelter Benefit' && mapWhatIdVsCase.get(t.WhatId).EA_ReasonforTermination__c != ''){
                        t.EA_Reason_for_Termination__c  = mapWhatIdVsCase.get(t.WhatId).EA_ReasonforTermination__c;
                    }
                    else if(t.Subject == 'Email: Notice of EA Family Shelter Application Denied for Missing Documents' && mapWhatIdVsCase.get(t.WhatId).Status != ''){
                        t.EA_Status__c = mapWhatIdVsCase.get(t.WhatId).Status;
                    }
                    else if(t.Subject == 'Email: Notice of Approval for EA Family Shelter' && mapWhatIdVsCase.get(t.WhatId).EA_Case_Sub_Status__c != ''){
                        t.EA_Case_Sub_Status__c = mapWhatIdVsCase.get(t.WhatId).EA_Case_Sub_Status__c;
                    }
                    taskList.add(t);
                }
                Update taskList;
            }
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        system.debug('Batch Finished Successfully');
    }
}