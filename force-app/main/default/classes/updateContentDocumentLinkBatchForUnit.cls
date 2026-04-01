// Batch to update the share type on conteny document link..
// updated the Class name as part of ReviewNow Fix:Class names should comply with a naming convention.
global class UpdateContentDocumentLinkBatchForUnit implements Database.Batchable<sObject> {
    // Start method to query reocrds.
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String query = 'SELECT Id, ContentDocumentId, ShareType, LinkedEntityId FROM ContentDocumentLink where LinkedEntityId IN (SELECT Id FROM Unit_Details__c where LastModifiedDate > 2023-04-15T00:11:12.627+05:30)';
        return Database.getQueryLocator(query);
    }
    
    //Execute method to handle the logic.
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
            System.debug(LoggingLevel.ERROR, e); // For better readability and cleaner log, use LoggingLevel enum as parameter with System.debug statement : ReviewNow Fix

        }  
    }
    
    // Finish method to hangle post executions logic.
    global void finish(Database.BatchableContext BC) {
    }
}