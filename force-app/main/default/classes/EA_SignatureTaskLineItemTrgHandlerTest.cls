/*
*********************************************************
Apex Class Name    : EA_SignatureTaskLineItemTrgHandlerTest
Created Date       : November 4, 2025
@description       : Handler class for SignatureTaskLineItem trigger
@author            : Ashwini
Modification Log:
Ver   Date         Author                               Modification
*********************************************************
*/
@isTest
public class EA_SignatureTaskLineItemTrgHandlerTest {

     // Create a test user
    @testSetup
    static void setupTestData() {
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        System.runAs(testUser) {
                   Schema.Location testLoc = new Schema.Location(
            Name = '123 Boston'
        );
        insert testLoc;
        
        Visit testVisit = new Visit(
            PlannedVisitStartTime = System.Now(),
            PlaceId = testLoc.Id,
            Status = 'Completed'
  
        );
        insert testVisit;
            
        Visit testVisit1 = new Visit(
            PlannedVisitStartTime = System.Now(),
            PlaceId = testLoc.Id
  
        );
        insert testVisit1;
        // Create AssessmentTask with 'Completed' status
        AssessmentTask completedAssessment = new AssessmentTask(
            ParentId = testVisit.Id,
            Name = 'Assessment - Completed',
            TaskType = 'SignatureTask',
            Status = 'Completed'
        );
        insert completedAssessment;

        // Create AssessmentTask with 'Scheduled' status
        AssessmentTask openAssessment = new AssessmentTask(
            ParentId = testVisit1.Id,
            Name = 'Assessment - Open',
            TaskType = 'SignatureTask',
            Status = 'InProgress'
        );
        insert openAssessment;

        // Create SignatureTask for each AssessmentTask
        SignatureTask completedSignatureTask = new SignatureTask(
            Name = 'SignatureTask - Completed',
            ParentTaskId = completedAssessment.Id
        );
        insert completedSignatureTask;

        SignatureTask openSignatureTask = new SignatureTask(
            Name = 'SignatureTask - Open',
            ParentTaskId = openAssessment.Id
        );
        insert openSignatureTask;
        }

    }

    //test method 1
    @isTest
    static void testLineItemBlockedForCompletedAssessment() {
        // Find the signature task for completed assessment
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        SignatureTask completedSignatureTask = [SELECT Id FROM SignatureTask WHERE Name = 'SignatureTask - Completed' LIMIT 1];
        SignatureTaskLineItem lineItem = new SignatureTaskLineItem(
            ParentId = completedSignatureTask.Id
        );
        Test.startTest();
        try {
            insert lineItem;
            System.assert(false, 'Insert should have failed due to completed status');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains(Label.EA_AddSignatureError),
                'Cannot add Signature if Visit is Completed.'
            );
        }
        Test.stopTest();
        } 

    }

    //test method 2
    @isTest
    static void testLineItemAllowedForOpenAssessment() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
        // Find the signature task for open assessment
        SignatureTask openSignatureTask = [SELECT Id FROM SignatureTask WHERE Name = 'SignatureTask - Open' LIMIT 1];
        SignatureTaskLineItem lineItem = new SignatureTaskLineItem(
            ParentId = openSignatureTask.Id
        );
        Test.startTest();
        insert lineItem; // Should succeed for non-completed AssessmentTask
        Test.stopTest();

        SignatureTaskLineItem inserted = [SELECT Id FROM SignatureTaskLineItem WHERE Id = :lineItem.Id];
        System.assertNotEquals(null, inserted, 'LineItem should be inserted');
            
        } 

    }

    //test method 3
    @isTest
    static void testLineItemNoParentId() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser){
                    // No ParentId should be skipped by handler
        SignatureTaskLineItem lineItem = new SignatureTaskLineItem();
        Test.startTest();
        insert lineItem;
        Test.stopTest();

        SignatureTaskLineItem inserted = [SELECT Id FROM SignatureTaskLineItem WHERE Id = :lineItem.Id];
        System.assertNotEquals(null, inserted, 'LineItem with no ParentId should succeed');
        } 

    }
}