/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  BatchDeleteDraftDocuments
* @DESCRIPTION  :  This class used to delete ContentDocumentLink for the not submitted Cases.
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
public with sharing class BatchDeleteDraftDocuments implements Database.Batchable<sObject>{
    
    // Query to get all the ContentDocumentLinks for the not submitted Cases.
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink where LinkedEntityId IN (SELECT Id FROM Case WHERE Date_Submitted__c = null and Status = 'App Timeout' and Signature_Date__c = null)]);  
    }
 
     // Deletes queried ContentDocumentLinks.
     public void execute(Database.BatchableContext BC, List<Sobject> scope){
        List<ContentDocumentLink> relatedDocumentLinksToDelete = (List<ContentDocumentLink>) scope;
        List<ContentDocument> lstContentDocument = new List<ContentDocument>();

		for (ContentDocumentLink contentDocumentLinkObject : relatedDocumentLinksToDelete){
  			ContentDocument cd = new ContentDocument(ID = contentDocumentLinkObject.ContentDocumentId);
            lstContentDocument.add(cd);
		}
         	delete relatedDocumentLinksToDelete;
       		delete lstContentDocument;
           
      }
  
     //Post processing logic 
     public void finish(Database.BatchableContext BC){
     }
}