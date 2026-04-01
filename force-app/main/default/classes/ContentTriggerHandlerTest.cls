@isTest
public class ContentTriggerHandlerTest {
    
    @TestSetup
    static void makeData(){


        Id raftRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();


        Contact contact = new Contact();
        contact.FirstName = 'firstName';
        contact.LastName = 'lastname';
        contact.SOA_Vendor_Code__c = '12345';
        contact.Email = 'firstName@123.com';
        contact.Birthdate=Date.today().addYears(-5);
        contact.Contact_Type__c = 'Household';
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        insert contact;


        Case raftCase = new Case();
        raftCase.Renters_Contact__c = contact.Id;
        raftCase.ContactId = contact.Id;
        raftCase.Paid_To__c = 'Landlord';
        raftCase.status= 'Draft';
        raftCase.city__c = 'Acton';
        raftCase.How_many_members_reside_in_the_unit__c = String.valueOf(3);
        raftCase.Total_household_annual_income__c = 10000;
        raftCase.Application_Type__c='Tenant';
        raftCase.Zipcode__c = '12345';
        raftCase.Street__c = '200 berkeley st';
        raftCase.Living_situation__c = 'Renter Staying: Renting your apartment/​home, and looking for help to stay in the same place.';
        raftCase.I_or_someone_in_my_household__c = 'Had to miss work, or stop working, to take care of someone with health or medical needs';
        raftCase.RecordTypeId=raftRecordTypeId;
        insert raftCase;



        ContentVersion contentVersion = new ContentVersion(
                    Title          = 'a picture',
                    PathOnClient   = 'Pic.jpg',
                    VersionData    = Blob.valueOf('Test Content'),
                    IsMajorVersion = true);
        insert contentVersion;

        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

//create ContentDocumentLink  record

        ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = raftCase.Id;
            cdl.ContentDocumentId = documents[0].Id;
            cdl.ShareType = 'V';
            cdl.Visibility = 'AllUsers';
        insert cdl;
    }

    @isTest
    public static void isAllowedToAttachmentDeletionTest(){

        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='Case Manager'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
        LocaleSidKey='en_US', ProfileId = p.Id,
        TimeZoneSidKey='America/Los_Angeles',
         UserName=uniqueUserName);

        Integer oldDocumentsSize;
        Integer newDocumentsSize;

        System.runAs(u){

        Id raftRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();


        Contact contact = new Contact();
        contact.FirstName = 'firstName';
        contact.LastName = 'lastname';
        contact.SOA_Vendor_Code__c = '12345';
        contact.Email = 'firstName@123.com';
        contact.Birthdate=Date.today().addYears(-5);
        contact.Contact_Type__c = 'Household';
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        insert contact;


        Case raftCase = new Case();
        raftCase.Renters_Contact__c = contact.Id;
        raftCase.ContactId = contact.Id;
        raftCase.Paid_To__c = 'Landlord';
        raftCase.status= 'Draft';
        raftCase.city__c = 'Acton';
        raftCase.How_many_members_reside_in_the_unit__c = String.valueOf(3);
        raftCase.Total_household_annual_income__c = 10000;
        raftCase.Application_Type__c='Tenant';
        raftCase.Zipcode__c = '12345';
        raftCase.Street__c = '200 berkeley st';
        raftCase.Living_situation__c = 'Renter Staying: Renting your apartment/​home, and looking for help to stay in the same place.';
        raftCase.I_or_someone_in_my_household__c = 'Had to miss work, or stop working, to take care of someone with health or medical needs';
        raftCase.RecordTypeId=raftRecordTypeId;
        insert raftCase;



        ContentVersion contentVersion = new ContentVersion(
                    Title          = 'a picture',
                    PathOnClient   = 'Pic.jpg',
                    VersionData    = Blob.valueOf('Test Content'),
                    IsMajorVersion = true);
        insert contentVersion;

        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

//create ContentDocumentLink  record

        ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = raftCase.Id;
            cdl.ContentDocumentId = documents[0].Id;
            cdl.ShareType = 'V';
            cdl.Visibility = 'AllUsers';
        insert cdl;
        
        String errorMessage;
        // System.debug(documents.size());
        Test.startTest();

            try {
                delete documents;
                
            } catch (Exception e) {
                errorMessage = e.getMessage();
            }

        Test.stopTest();
        
        Assert.areEqual(1, documents.size());
        }
    }

}