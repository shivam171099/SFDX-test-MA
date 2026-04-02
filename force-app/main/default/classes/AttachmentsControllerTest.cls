/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  AttachmentsControllerTest
* @DESCRIPTION  :  Test class for AttachmentsController
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Ashwini                     02/07/2025                    DHC-4301 changes
*/
@IsTest
public class AttachmentsControllerTest {
    
    // test data setup
    @testSetup static void setupData() {
        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        
        System.runAs(testUser){
            Case cs = DataFactoryTest.createCase();
            List<ContentVersion> createContentVersionNLinks = DataFactoryTest.createContentVersionNLinks(cs , 1);
            
            // Create a test Contact
            Contact testContact = new Contact(LastName = 'Test Contact');
            insert testContact;
            
            // Create a test Case
            Case testCase = new Case(Subject = 'Test Case',Renters_Contact__c = testContact.Id);
            insert testCase;
            
            Case_Family__c cf = new Case_Family__c();
            cf.Case__c = testCase.Id;
            cf.Contact__c = testCase.Renters_Contact__c;
            insert cf;
            
            // Insert ContentVersion (this creates ContentDocument automatically)
            ContentVersion cv = new ContentVersion(
                Title = 'Test Document',
                PathOnClient = 'TestDoc.txt',
                VersionData = Blob.valueOf('Test Document')
            );
            insert cv;
            
            // Query for the ContentDocument created by ContentVersion
            cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
            Id contentDocumentId = cv.ContentDocumentId;
            
            // Link ContentDocument to Case
            ContentDocumentLink link = new ContentDocumentLink(
                ContentDocumentId = contentDocumentId,
                LinkedEntityId = testCase.Id,
                ShareType = 'V'
            );
            insert link;
            
            
        }
    }
    
    // test method
    @IsTest
    static void testGetAttachmentRecords() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // These values must match your Attachment_Data_Column__mdt record
            String testType = 'EA_Family_Shelter'; 
            String testTitle = 'Case Attachments'; 
            
            // Get a test Case Id
            Case testCase = [SELECT Id FROM Case WITH SECURITY_ENFORCED LIMIT 1];
            
            Test.startTest();
            AttachmentsController.Wrapper result = AttachmentsController.getAttachmentRecords(
                testCase.Id,
                testType,
                testTitle
            );
            Test.stopTest();
            
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assert(result.dataColList.size() > 0, 'Column metadata should be present');
            System.assert(result.dataList.size() > 0, 'Data list should be present');
            System.assert(result.dataList[0].values.containsKey('Id'), 'ContentVersion Id should be present');
        }
    }
    
    // test method
    @IsTest
    static void testGetAttachmentRecords1() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // These values must match your Attachment_Data_Column__mdt record
            String testType = 'EA_Family_Shelter'; 
            String testTitle = 'Contact Attachments'; 
            
            // Get a test Case Id
            Case testCase = [SELECT Id FROM Case LIMIT 1];
            
            Test.startTest();
            AttachmentsController.Wrapper result = AttachmentsController.getAttachmentRecords(
                testCase.Id,
                testType,
                testTitle
            );
            Test.stopTest();
            
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assert(result.dataColList.size() > 0, 'Column metadata should be present');
            System.assert(result.dataList.size() > 0, 'Data list should be present');
            System.assert(result.dataList[0].values.containsKey('Id'), 'ContentVersion Id should be present');

        }
    }
    
    // test method
    @IsTest
    static void testGetFieldValue() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Contact c = [SELECT Id, LastName FROM Contact LIMIT 1];
            Object value = AttachmentsController.getFieldValue(c, 'LastName');
            System.assertEquals(c.LastName, value, 'Should retrieve LastName');
        }
    }
    
        // test method
    @IsTest
    static void testGetAttachmentRecordsError() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // These values must match your Attachment_Data_Column__mdt record
            String testType = 'EA_Family_Shelter'; 
            String testTitle = 'Dummy Attachments'; 
            
            // Get a test Case Id
            Case testCase = [SELECT Id FROM Case WITH SECURITY_ENFORCED LIMIT 1];
            try{
                Test.startTest();
                AttachmentsController.Wrapper result = AttachmentsController.getAttachmentRecords(
                    testCase.Id,
                    testType,
                    testTitle
                );
                Test.stopTest();
            }catch(Exception e){
                System.assertNotEquals(null, e, 'Exception should be thrown for invalid Attachment_Data_Column__mdt record');
            }


        }
    }
}