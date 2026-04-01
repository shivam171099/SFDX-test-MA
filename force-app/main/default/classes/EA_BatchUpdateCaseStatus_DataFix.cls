/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchUpdateCaseStatus_DataFix
* @DESCRIPTION  :  Update Field_7626__c(LastName) LastName on CaseStatus object
* @AUTHOR       :  Anshul Goel
* @DATE         :  20/08/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/
public with sharing class EA_BatchUpdateCaseStatus_DataFix implements Database.Batchable<SObject> {
    // Start Method to query Data
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,Field_7626__c,Field_1043__c,Field_9254__c,Field_2420__c FROM CaseStatus__c where Field_7626__c != '' and Field_1131__c = 'EA_Family_Shelter' WITH SECURITY_ENFORCED]);
    }
    // Execute Method to handle Logic
    public void execute(Database.BatchableContext BC, List<CaseStatus__c> scope) {
        LIST<String> CaseNumberList = new List<String>();
        if(!scope.isEMPTY()){
            for(CaseStatus__c cs: scope){
                CaseNumberList.add(cs.Field_1043__c);
            }
        }
        List <Case> CaseList = [SELECT ID,Last_name__c,CaseNumber,ETO_Case_Number__c FROM Case WHERE recordtype.name = 'EA FAMILY SHELTER' and Last_Name__c != ''and CaseNumber IN: CaseNumberList WITH SECURITY_ENFORCED];
        Map<String,String> CaseNumberVSLastNameMap = new Map<String,String>();
        List<CaseStatus__c> CaseStatusList = new List<CaseStatus__c>();
        If(!CaseList.isEMPTY()){
            for(Case c: CaseList){
                CaseNumberVSLastNameMap.put(c.Casenumber,c.Last_Name__c);
                if(c.ETO_Case_Number__c != null){
                    CaseNumberVSLastNameMap.put(c.ETO_Case_Number__c,c.Last_Name__c);
                }
            }
        }
        System.debug(CaseNumberVSLastNameMap);
        if(!scope.isEMPTY()){
            for(CaseStatus__c cs: scope){
                for(String cNumber : CaseNumberVSLastNameMap.keySet()){
                    if(cNumber == cs.Field_1043__c && cs.Field_7626__c != CaseNumberVSLastNameMap.get(cs.Field_1043__c)){
                        cs.Field_7626__c = CaseNumberVSLastNameMap.get(cs.Field_1043__c);
                        CaseStatusList.add(cs);
                    }
                }
            }
        }
        
        If(!CaseStatusList.isEMPTY()){
            for(CaseStatus__c c: CaseStatusList){
                system.debug(c);
            }
            Update CaseStatusList;
        }
    }
    
    // finish Method to handle post execution logic
    public void finish(Database.BatchableContext BC) {
        System.debug('Batch Finished  Successfully');
    }
}