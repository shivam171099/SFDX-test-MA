@isTest
public class updateContentDocumentLinkForCaseTest {
    
    static testMethod void testMethod1()
    {
        Contact con = new Contact(LastName='Test', Birthdate=Date.today().addYears(-15), FirstName= 'test', Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
        insert con;
        
        // create a  record to attach it to a ContentVersion record
        Case cs = new Case();   
        cs.Renters_Contact__c = con.Id;
        cs.Origin = 'Web';
        cs.Paid_To__c = 'Landlord';
        cs.status= 'Draft';
        cs.city__c = 'Acton';
        insert cs;
        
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
            cdl.LinkedEntityId = cs.Id;
            cdl.ContentDocumentId = conDocId;
            cdl.ShareType = 'I';
            cdl.Visibility = 'AllUsers';
            contentDocumentLinks.add(cdl);
        }   
        
        insert contentDocumentLinks;
        
        Test.startTest();
        updateContentDocumentLinkBatchForCase obj = new updateContentDocumentLinkBatchForCase();
        DataBase.executeBatch(obj);        
        Test.stopTest();
    }
}