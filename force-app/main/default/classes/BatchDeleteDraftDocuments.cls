public with sharing class BatchDeleteDraftDocuments implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink where LinkedEntityId IN (SELECT Id FROM Case WHERE Date_Submitted__c = null and Status = 'App Timeout' and Signature_Date__c = null)]);  
    }
  
     public void execute(Database.BatchableContext BC, List<Sobject> scope){
        System.debug('scope >> ' + scope.size());
        List<ContentDocumentLink> relatedDocumentLinksToDelete = (List<ContentDocumentLink>) scope;
        System.debug(scope);
        List<ContentDocument> lstContentDocument = new List<ContentDocument>();

		for (ContentDocumentLink contentDocumentLinkObject : relatedDocumentLinksToDelete){
  			ContentDocument cd = new ContentDocument(ID = contentDocumentLinkObject.ContentDocumentId);
            lstContentDocument.add(cd);
		}
         	System.debug(lstContentDocument);
          	System.debug(relatedDocumentLinksToDelete);
         	delete relatedDocumentLinksToDelete;
       		delete lstContentDocument;
         
         	System.debug(lstContentDocument);
         	System.debug(relatedDocumentLinksToDelete);
           
      }
  
     public void finish(Database.BatchableContext BC){
     }
}