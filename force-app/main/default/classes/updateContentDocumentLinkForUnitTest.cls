@isTest
public class updateContentDocumentLinkForUnitTest {
    static testMethod void testMethod1()
    {
        Unit_Details__c Unit = new Unit_Details__c();
        Unit.state__c='MA';
        Unit.City__c='test';
        Unit.ZipCode__c='12345';
        Unit.Street__c='test';
        insert Unit;
        
        Integer testCases = 1;
        // create ContetnVersion records first to attach ContentDocumentLink records 
        List<ContentVersion> contVersions = new List<ContentVersion>();
        for (Integer i = 0; i < testCases; i++) {
            
            ContentVersion contVersion = new ContentVersion();
            contVersion.Title = 'Test Content';
            contVersion.PathOnClient = 'TEST';            
            Blob body = Blob.valueOf('TEST BODY');
            contVersion.VersionData = body;
            contVersion.Origin = 'H';
            contVersions.add(contVersion);
        }      
        insert contVersions;
        
        
        
        // retrieve all ContentDocumentIds
        Set<Id> contentDocumentIds = new Set<Id>();
        for (ContentVersion cv : [SELECT ContentDocumentId from ContentVersion WHERE Id IN :contVersions]) {
            contentDocumentIds.add(cv.ContentDocumentId);
        }
        List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
        for (Id conDocId : contentDocumentIds) {
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = Unit.Id;
            cdl.ContentDocumentId = conDocId;
            cdl.ShareType = 'I';
            cdl.Visibility = 'AllUsers';
            contentDocumentLinks.add(cdl);
        }   
        
        insert contentDocumentLinks;
        
        Test.startTest();
        updateContentDocumentLinkBatchForUnit obj = new updateContentDocumentLinkBatchForUnit();
        DataBase.executeBatch(obj);        
        Test.stopTest();
    }
}