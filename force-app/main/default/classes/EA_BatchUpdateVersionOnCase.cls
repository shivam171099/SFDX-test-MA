/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchUpdateVersionOnCase
* @DESCRIPTION  :  Updated signed version on Case
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  17/03/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/
public with sharing class EA_BatchUpdateVersionOnCase implements Database.Batchable<SObject>{
    // Start Method to query Data
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,EA_User_Signed_Consent_Version__c FROM Case WHERE EA_User_Signed_Consent_Version__c = NULL AND RecordType.DeveloperName = 'EA_Family_Shelter' WITH SECURITY_ENFORCED]);
    }
    // Execute Method to handle Logic
    public void execute(Database.BatchableContext BC, List<Case> scope) {
        List<Case> recordsToUpdate = new List<Case>();
        for(Case varCase : scope){
            varCase.EA_User_Signed_Consent_Version__c = '1';
            recordsToUpdate.add(varCase);
        }
        
        if(!recordsToUpdate.isEmpty()){
           update recordsToUpdate; 
        }
        
    }
    // finish Method to handle post execution logic
    public void finish(Database.BatchableContext BC) {
        
    }
}