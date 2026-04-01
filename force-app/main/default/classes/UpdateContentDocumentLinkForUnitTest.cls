/*
------------------------------------------------
* @NAME             :   UpdateContentDocumentLinkForUnitTest 
* @DESCRIPTION      :   Test class for UpdateContentDocumentLinkForUnit
* @AUTHOR           :   
* @DATE             :   
* - - - - - - - - - - ---------------------------
*/
@isTest
/*Class to test updateContentDocumentLinkForUnitTest*/
public class UpdateContentDocumentLinkForUnitTest {
      /**
    * @description Test setup method to create test data including admin user for test execution
    */
   @testSetup
    static void setup() {
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        

        
        
    }
   
    /*Method to execute updateContentDocumentLinkBatchForUnit*/
    static testMethod void testMethod1()
    {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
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
        UpdateContentDocumentLinkBatchForUnit obj = new UpdateContentDocumentLinkBatchForUnit();// updated the Class name as part of ReviewNow Fix:Class names should comply with a naming convention.
        Id jobId = DataBase.executeBatch(obj); 
        System.assertEquals(true, jobId != NULL,'Job Id is not blank'); 
        Test.stopTest();
    }
    }
}