/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchUpdateExistingAppealStatus
* @DESCRIPTION  :  Update existing Open Appeal Case status to Appeal Filed
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  08/04/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

public with sharing class EA_BatchUpdateExistingAppealStatus implements Database.Batchable<SObject> {
	  public Database.QueryLocator start(Database.BatchableContext BC) {
        // query to fetch Appeal Cases
        return Database.getQueryLocator([SELECT Id,Status FROM Case WHERE IsClosed = false AND (Status ='Submitted' OR Status = 'Under Review') AND RecordType.DeveloperName = 'EA_Appeal' WITH SECURITY_ENFORCED]);
    }
    
    public void execute(Database.BatchableContext BC, List<Case> scope) {
        List<Case> recordsToUpdate = new List<Case>();
        for(Case varCase : scope){
            varCase.Status = 'Appeal Filed';
            recordsToUpdate.add(varCase);
        }
        
        if(!recordsToUpdate.isEmpty()){
           update recordsToUpdate; 
        }
        
    }
    
    public void finish(Database.BatchableContext BC) {
        
    }
}