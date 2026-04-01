/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  UpdateContentDocumentLinkBatchForCase
* @DESCRIPTION  :  Class to update ContentDocumentLink for Case
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
// updated the Class name as part of ReviewNow Fix:Class names should comply with a naming convention.
global class UpdateContentDocumentLinkBatchForCase implements Database.Batchable<sObject> {
        
    /**
		Get query to get ContentDocumentLink records where ShareType needs to be updated. 
	**/
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String query = 'SELECT Id, ContentDocumentId, ShareType, LinkedEntityId FROM ContentDocumentLink where LinkedEntityId IN (SELECT Id FROM Case where LastModifiedDate > 2023-04-15T00:11:12.627+05:30)';
        return Database.getQueryLocator(query);
    }
    
    /**
		Update ShareType to 'I' on ContentDocumentLink records where ShareType not equals to 'I'.
	**/
    global void execute(Database.BatchableContext BC, List<ContentDocumentLink> cdlList) {
        for(ContentDocumentLink cdl : cdlList) { 
            if(String.valueOf(cdl.LinkedEntityId).startsWith('500') || String.valueOf(cdl.LinkedEntityId).startsWith('003') || String.valueOf(cdl.LinkedEntityId).startsWith('a0N')){
                if(cdl.ShareType != 'I'){
                    cdl.ShareType = 'I';
                } 
            }   
        }
        try {
            update cdlList;
        } 
        catch(Exception e) {
            System.debug(LoggingLevel.ERROR,'ERROR'+ e); // added LoggingLevel as part of ReviewNow fix
        }  
    }
    
    /**
	  Add any post-processing logic in below method 
	**/
    global void finish(Database.BatchableContext BC) {
    }
}