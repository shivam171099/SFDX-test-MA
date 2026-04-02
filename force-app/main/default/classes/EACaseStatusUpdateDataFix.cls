/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EACaseStatusUpdateDataFix 
* @DESCRIPTION  :  This class is for data fix. If case status is in 'Terminated & Aid Pending','Terminated & Exited' then update status with new status values
* @AUTHOR       :  Sunitha
* @DATE         :  4/2/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
public with sharing class EACaseStatusUpdateDataFix implements Database.Batchable<sObject>{
  
    /** @description Returns query locator for cases with terminated status */
    public Database.QueryLocator start(Database.BatchableContext batchContext){
        return Database.getQueryLocator([Select id, status, EA_Case_Sub_Status__c from Case where RecordType.DeveloperName='EA_Family_Shelter'AND Status IN ('Terminated & Aid Pending','Terminated & Exited') WITH SECURITY_ENFORCED ]);
    }
    /** @description Updates case status and sub-status values */
    public void execute(Database.BatchableContext batchContext,List<Case> scope){
        List<Case> casesToUpdate = new List<Case>();
        for(Case cRecord : scope){
            if(cRecord.Status == 'Terminated & Aid Pending'){
                cRecord.status='Family Placed';
                cRecord.EA_Case_Sub_Status__c ='Terminated & Aid Pending';
            } else if(cRecord.Status == 'Terminated & Exited'){
                 cRecord.status='Family Exited';
                cRecord.EA_Case_Sub_Status__c ='Terminated & Exited';
            }
             casesToUpdate.add(cRecord);
        }
        if(!casesToUpdate.isEmpty()){
            update casesToUpdate;
        }
    }
    
    /** @description Batch finish callback */
    public void finish(Database.BatchableContext batchContext){
        
    }
    
}