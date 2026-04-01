/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  UpdateSSNOnContactBatch_DataFix
* @DESCRIPTION  :  Update SSN From EA_SSN on Contact
* @AUTHOR       :  Anshul Goel
* @DATE         :  01/07/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/


public with sharing class UpdateSSNOnContactBatch_DataFix implements Database.Batchable<SObject> {
    public Database.QueryLocator start(Database.BatchableContext BC) {
        //return Database.getQueryLocator([SELECT Id,SSN__c,EA_SSN__c FROM Contact WHERE EA_SSN__c != null WITH SECURITY_ENFORCED]);
        return Database.getQueryLocator([SELECT Id, SSN__c, EA_ssn__c, createddate FROM Contact WHERE SSN__c = null AND EA_ssn__c != null WITH SECURITY_ENFORCED]);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> scope) {
        List<Contact> contactToUpdate = new List<Contact>();
        for(Contact con : scope){
            if(con.EA_SSN__c <> NULL){
                con.SSN__c =  con.EA_SSN__c;
                contactToUpdate.add(con);
            }
        }
        if(!contactToUpdate.isEmpty()){
            update contactToUpdate;
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        
    }
}