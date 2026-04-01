@isTest
public class AttachmentsControllerTest {
    
    @testSetup static void setupData() {
        Case cs = DataFactoryTest.createCase();
        List<ContentVersion> createContentVersionNLinks = DataFactoryTest.createContentVersionNLinks(cs , 1);
    }
    
    @istest static void testinvokeMethod(){
        String caseId = [Select Id from Case limit 1].Id; 
        
        Test.startTest();
        AttachmentsController.getAttachmentRecords(caseId, '');
        AttachmentsController.getAttachmentRecords(caseId, 'Select_Property_Details__c');
        AttachmentsController.getAttachmentRecords(caseId, 'Landlord_Contact__c');
        Test.stopTest();
    }
}