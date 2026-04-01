/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  UpdateSSNOnContactBatchDataFix
* @DESCRIPTION  :  Update formatted SSN(XXX-XX-XXXX) on Contact
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  18/06/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/


public with sharing class UpdateSSNOnContactBatchDataFix implements Database.Batchable<SObject> {
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id,Name,SSN__c,EA_ssn__c,Formatted_SSN__c FROM Contact WHERE Formatted_SSN__c =null AND (EA_ssn__c <> null OR SSN__c <> null) WITH SECURITY_ENFORCED]);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> scope) {
        String formattedSSN = '';
        List<Contact> contactToUpdate = new List<Contact>();
        for(Contact con : scope){
            if(con.SSN__c == con.EA_ssn__c && con.SSN__c <> NULL){
                formattedSSN =  con.SSN__c.left(3) + '-' + con.SSN__c.mid(3, 2)+ '-' +  con.SSN__c.right(4);
            }else if(con.SSN__c <> NULL){
                formattedSSN =  con.SSN__c.left(3) + '-' + con.SSN__c.mid(3, 2)+ '-' +  con.SSN__c.right(4);
            }else if(con.EA_ssn__c <> NULL) {
                formattedSSN =  con.EA_ssn__c.left(3) + '-' + con.EA_ssn__c.mid(3, 2)+ '-' +  con.EA_ssn__c.right(4);
            }
            if(formattedSSN != ''){
                con.Formatted_SSN__c = formattedSSN;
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