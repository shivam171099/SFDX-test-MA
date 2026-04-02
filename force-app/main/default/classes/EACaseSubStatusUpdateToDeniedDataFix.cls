/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EACaseSubStatusUpdateToDeniedDataFix 
* @DESCRIPTION  :  This class is for data fix, if case is status Application denied then update Case Sub status to Denied.
* @AUTHOR       :  Sunitha
* @DATE         :  3/17/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
public with sharing class EACaseSubStatusUpdateToDeniedDataFix implements Database.Batchable<sObject>{
    // Start Method to query Data
    public Database.QueryLocator start(Database.BatchableContext batchContext){
        return Database.getQueryLocator([Select Id, Status,EA_Case_Sub_Status__c from Case where RecordType.DeveloperName='EA_Family_Shelter' AND  Status='Application Denied' AND EA_Case_Sub_Status__c!='Denied' WITH SECURITY_ENFORCED]);
    }
    // Execute Method to handle Logic
    public void execute(Database.BatchableContext batchContext, List<Case> scope){
        for(Case cRecord : scope){
            cRecord.EA_Case_Sub_Status__c='Denied';
        }
        if(!scope.isEmpty()){
            update scope;
        }
    }
    // finish Method to handle post execution logic
    public void finish(Database.BatchableContext batchContext){
        
    }
    
}