/*
------------------------------------------------
* @NAME             :   FollowUpCopyJob 
* @DESCRIPTION      :   Test class for FollowUpVisitController
* @AUTHOR           :   Ashwini
* @DATE             :   11/11/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
public class FollowUpCopyJobTest {
    //test data setup
    @testSetup
    static void setup() {
        // Create test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'standarduser@testorg.com',
            Username = 'testuser@test' + System.currentTimeMillis() + '.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id
        );
        insert testUser;
        System.runAs(testUser) {
        // Create Parent Visit and Followup Visit
        Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        
        loc.Latitude = decimal.ValueOf('28.635308');

        insert loc;
        // Create test Visit Type
        Visit testVisitType = new Visit(
            Status = 'Completed', PlannedVisitStartTime =system.now(),
           PlaceId =loc.Id 
        );
        insert testVisitType;
        
        // Create test Visit Type
        Visit testVisitFollowup = new Visit(
            Status = 'Completed', PlannedVisitStartTime =system.now(),
           PlaceId =loc.Id,
           ParentVisitId = testVisitType.Id
        );
        insert testVisitFollowup;

        // Create AssessmentTaskDefinition for relation
        AssessmentTaskDefinition def = new AssessmentTaskDefinition(Name='Def1',TaskType='InspectionChecklist');
        insert def;

        // Create AssessmentTasks for both visits
        AssessmentTask parentTask = new AssessmentTask(
            ParentId = testVisitType.Id,
            Name ='Test',            
            AssessmentTaskDefinitionId = def.Id
        );
        insert parentTask;

        AssessmentTask followUpTask = new AssessmentTask(
            ParentId = testVisitFollowup.Id,
            Name ='Test', 
            AssessmentTaskDefinitionId = def.Id
        );
        insert followUpTask;

        // Create AssessmentIndDefinition for indicator
        AssessmentIndicatorDefinition indDef = new AssessmentIndicatorDefinition(Name='Ind1',DataType ='Multi-Select Picklist');
        insert indDef;

        // Create InspectionAssessmentInd for parent (Pass/Fail), matching based on definition
        InspectionAssessmentInd parentInd = new InspectionAssessmentInd(
            AssessmentTaskId = parentTask.Id,
            AssessmentIndDefinitionId = indDef.Id,
            Result = 'Pass'
            //TextFieldResponse = 'Test'
        );
        insert parentInd;

        // Create blank for follow-up
        InspectionAssessmentInd followupInd = new InspectionAssessmentInd(
            AssessmentTaskId = followUpTask.Id,
            AssessmentIndDefinitionId = indDef.Id
        );
        insert followupInd;

        // Create AssessmentIndDefinedValue for value picklist
        AssessmentIndDefinedValue defValue = new AssessmentIndDefinedValue(Value='Value1',SequenceNumber =1,AssessmentIndicatorDefinitionId=indDef.Id);
        insert defValue;

        // Create parent AssessmentIndValue
        AssessmentIndValue parentValue = new AssessmentIndValue(
            SourceObjectId = parentInd.Id,
            AssessmentIndDefinedValueId = defValue.Id
        );
        insert parentValue;

        // Create parent ContentDocument & ContentDocumentLink
         ContentVersion cv = new ContentVersion(
                Title = 'Test Document',
                PathOnClient = 'TestDoc.txt',
                VersionData = Blob.valueOf('Test Document')
            );
         insert cv;

        // Query for the ContentDocument created by ContentVersion
            cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
            Id contentDocumentId = cv.ContentDocumentId;

        ContentDocumentLink link = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = followupInd.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert link;
        
        }
    }

    //test method
    @isTest
    static void testJobCopiesData() {
        // Get record Ids
      User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
      System.runAs(testUser) {
      Visit parentVisit = [SELECT Id, VisitorId, ContextId FROM Visit WHERE Status = 'Completed' LIMIT 1];
      Visit followupVisit = [SELECT Id, VisitorId, ContextId FROM Visit WHERE ParentVisitId =: parentVisit.Id LIMIT 1];
        // Enqueue and execute queueable
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followupVisit.Id);
        System.enqueueJob(job);
        Test.stopTest();

        // Assert that "Result" and "TextFieldResponse" in followup is updated
        InspectionAssessmentInd followUpInd = [
            SELECT Result, TextFieldResponse
            FROM InspectionAssessmentInd
            WHERE AssessmentTaskId IN (
                SELECT Id FROM AssessmentTask WHERE ParentId = :followupVisit.Id
            )
            LIMIT 1
        ];
        System.assertEquals('Pass', followUpInd.Result, 'Result should be copied');


        // Assert that AssessmentIndValue was copied for follow-up InspectionAssessmentInd
        List<AssessmentIndValue> followUpVals = [
            SELECT Id FROM AssessmentIndValue 
            WHERE SourceObjectId = :followUpInd.Id
        ];
        System.assertEquals(1, followUpVals.size(), 'AssessmentIndValue should be copied');

        // Assert a file was linked to follow-up indicator if fail/pass
        List<ContentDocumentLink> docLinks = [
            SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :followUpInd.Id
        ];
       System.assertEquals(1, docLinks.size(), 'File link should be created for follow-up');
      }
    }
}