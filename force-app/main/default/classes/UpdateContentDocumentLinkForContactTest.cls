@isTest
/*Class to test updateContentDocumentLinkForContact*/

//Updated Class names to comply with a naming convention.
public class UpdateContentDocumentLinkForContactTest {

    //test Setup method : Added as part of review now fix
    @testsetup static void setupTestData()
    {
        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        
        System.RunAs(testUser){
            Contact con = new Contact(LastName='Test', Birthdate=Date.today().addYears(-15), FirstName= 'test', Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
            insert con;
            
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
                cdl.LinkedEntityId = con.Id;
                cdl.ContentDocumentId = conDocId;
                cdl.ShareType = 'I';
                cdl.Visibility = 'AllUsers';
                contentDocumentLinks.add(cdl);
            }   
            
            insert contentDocumentLinks;
        }
    }
    
    /*Method to execute updateContentDocumentLinkBatchForContact */
    @isTest
    public static void testUpdateContentDocumentLink(){
         //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            List<Contact> conList = [SELECT Id FROM Contact WHERE LastName='Test' AND FirstName='test' LIMIT 1];
            List<ContentDocumentLink> contentDocumentLinks =[SELECT Id,ShareType FROM ContentDocumentLink WHERE LinkedEntityId =: conList[0].Id];
            List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>{contentDocumentLinks.get(0)};
            UpdateContentDocumentLinkBatchForContact obj = new UpdateContentDocumentLinkBatchForContact();
            DataBase.executeBatch(obj);        
            Test.stopTest();
            
            System.assert(contentDocumentLinks.get(0).ShareType == 'I', 'Expected ShareType to be');
        }
    }
}