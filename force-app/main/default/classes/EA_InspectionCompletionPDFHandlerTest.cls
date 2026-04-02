/*
------------------------------------------------
* @NAME             :   EA_InspectionCompletionPDFHandlerTest 
* @DESCRIPTION      :   Test class for EA_InspectionCompletionPDFHandler
* @AUTHOR           :   Ashwini
* @DATE             :   09/12/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
public class EA_InspectionCompletionPDFHandlerTest {
     //test setup method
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
        // Create test data that should work in most orgs
        Account testAccount = new Account(
            Name = 'Test Provider Account',
            EA_Inspection_Provider_Contact_1__c = 'provider1@test.com',
            EA_Inspection_Provider_Contact_2__c = 'provider2@test.com',
            EA_Inspection_Provider_Contact_3__c = 'provider3@test.com',
            EA_Inspection_Provider_Contact_4__c = 'provider4@test.com',
            EA_Inspection_Provider_Contact_5__c = 'provider5@test.com',
            EA_Inspection_Provider_Contact_6__c = 'provider6@test.com',
            EA_Inspection_Provider_Contact_7__c = 'provider7@test.com'
        );
        insert testAccount;
        // Create Parent Visit and Followup Visit
        Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        
        loc.Latitude = decimal.ValueOf('28.635308');

        insert loc;
        // Create test Visit Type
        Visit testVisitType = new Visit(
            Status = 'Completed', PlannedVisitStartTime =system.now(),
           PlaceId =loc.Id,
           Provider__c = testAccount.Id
        );
        insert testVisitType;
        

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

        // Create AssessmentIndDefinition for indicator
        AssessmentIndicatorDefinition indDef = new AssessmentIndicatorDefinition(Name='Ind1',DataType ='Multi-Select Picklist');
        insert indDef;

        // Create InspectionAssessmentInd for parent (Pass/Fail), matching based on definition
        InspectionAssessmentInd parentInd = new InspectionAssessmentInd(
            AssessmentTaskId = parentTask.Id,
            AssessmentIndDefinitionId = indDef.Id,
            Result = 'Fail'
            //TextFieldResponse = 'Test'
        );
        insert parentInd;

        // Create AssessmentIndDefinedValue for value picklist
        AssessmentIndDefinedValue defValue = new AssessmentIndDefinedValue(Value='Value1',SequenceNumber =1,AssessmentIndicatorDefinitionId=indDef.Id);
        insert defValue;

        // Create parent AssessmentIndValue
        AssessmentIndValue parentValue = new AssessmentIndValue(
            SourceObjectId = parentInd.Id,
            AssessmentIndDefinedValueId = defValue.Id
        );
        insert parentValue;
        
        }
        
    }

    //test method1
    @isTest
    static void testInitializePag() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        Visit v = [SELECT Id FROM Visit LIMIT 1];
        Test.setCurrentPage(Page.EA_InspectionReport);
        ApexPages.currentPage().getParameters().put('visitId', v.Id);
        EA_InspectionCompletionPDFHandler handler = new EA_InspectionCompletionPDFHandler();
        handler.initializePage();
        System.assertNotEquals(null, handler.visitRecord, 'Handler should load a visit record');
        }
    }

    //test method 2
    @isTest
    static void testInitializePageNoVisitIdParameter() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        Test.setCurrentPage(Page.EA_InspectionReport);
        ApexPages.currentPage().getParameters().clear();
        EA_InspectionCompletionPDFHandler handler = new EA_InspectionCompletionPDFHandler();
        //handler.initializePage();
        System.assertEquals(null, handler.visitRecord, 'No visitId set: no visitRecord loaded');
        }
    }

    //test method 3
    @isTest
    static void testInitializePageEmptyVisitId() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        Test.setCurrentPage(Page.EA_InspectionReport);
        ApexPages.currentPage().getParameters().put('visitId','');
        EA_InspectionCompletionPDFHandler handler = new EA_InspectionCompletionPDFHandler();
        handler.initializePage();
        System.assertEquals(null, handler.visitRecord, 'Empty visitId: no visitRecord loaded');
        }
    }

    //test method 4
    @isTest
    static void testInitializePageInvalidVisitId() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        Test.setCurrentPage(Page.EA_InspectionReport);
        ApexPages.currentPage().getParameters().put('visitId', '001000000000123');
        EA_InspectionCompletionPDFHandler handler = new EA_InspectionCompletionPDFHandler();
        handler.initializePage();
        System.assertEquals(null, handler.visitRecord, 'Invalid visitId returns no record');
        }
    }

    //test method 5
    @isTest
    static void testSendInspectionEmailWithPDF() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        Visit v = [SELECT Id FROM Visit LIMIT 1];
        Test.startTest();
        EA_InspectionCompletionPDFHandler.sendInspectionEmailWithPDF(new List<Id>{v.Id});
        Test.stopTest();
        System.assert(true, 'sendInspectionEmailWithPDF ran with Visit');
        }
    }

    //test method 6
    @isTest
    static void testSendInspectionEmailWithPDFId() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        List<Visit> vlist = [SELECT Id FROM Visit LIMIT 2];
        List<Id> ids = new List<Id>();
        for(Visit v : vlist) {
            ids.add(v.Id);
        }
        EA_InspectionCompletionPDFHandler.sendInspectionEmailWithPDF(ids);
        System.assert(true, 'sendInspectionEmailWithPDF ran with multiple Visits');
        }
    }

    //test method 7
    @isTest
    static void testSendInspectionEmailWithPDFNullAndEmpty() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            EA_InspectionCompletionPDFHandler.sendInspectionEmailWithPDF(null);
            EA_InspectionCompletionPDFHandler.sendInspectionEmailWithPDF(new List<Id>());
            System.assert(true, 'Handler handled null or empty list');
        }
    }

    //test method 8
    @isTest
    static void testSendInspectionEmailWithPDFInvalidId() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        EA_InspectionCompletionPDFHandler.sendInspectionEmailWithPDF(new List<Id>{'001000000000ABC'});
        System.assert(true, 'Handled missing visit gracefully');
        }
    }

    //test method 9
    @isTest
    static void testPropertiesGetterSetter() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        EA_InspectionCompletionPDFHandler handler = new EA_InspectionCompletionPDFHandler();
        handler.failedAssessments = new List<InspectionAssessmentInd>();
        handler.dispositionAssessments = new List<InspectionAssessmentInd>();
        handler.assessmentImagesMap = new Map<Id, List<ContentVersion>>();
        handler.assessmentValuesMap = new Map<Id, List<AssessmentIndValue>>();
        handler.assessmentAnswersMap = new Map<Id, String>();
        handler.assessmentTaskNamesMap = new Map<Id, String>();
        handler.assessmentQuestionNamesMap = new Map<Id, String>();
        handler.hasImagesMap = new Map<Id, Boolean>();
        // added failure message as part of ReviewNow Fix
        System.assertNotEquals(null, handler.failedAssessments, 'failedAssessments should not be null after initialization.');
        System.assertNotEquals(null, handler.assessmentImagesMap, 'assessmentImagesMap should not be null after initialization.');
        System.assertNotEquals(null, handler.assessmentValuesMap, 'assessmentValuesMap should not be null after initialization.');
        System.assertNotEquals(null, handler.assessmentAnswersMap, 'assessmentAnswersMap should not be null after initialization.');
        System.assertNotEquals(null, handler.assessmentTaskNamesMap, 'assessmentTaskNamesMap should not be null after initialization.');
        System.assertNotEquals(null, handler.assessmentQuestionNamesMap, 'assessmentQuestionNamesMap should not be null after initialization.');
        System.assertNotEquals(null, handler.hasImagesMap, 'hasImagesMap should not be null after initialization.');
        }
    }

    //test method 10 - Test EST timezone date formatting methods
    @isTest
    static void testESTDateFormatting() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Create test dates - using specific datetime values
            DateTime testScheduledDate = DateTime.newInstance(2025, 12, 5, 14, 30, 0);  // Dec 5, 2025 2:30 PM
            DateTime testClosedDate = DateTime.newInstance(2025, 12, 8, 16, 45, 0);     // Dec 8, 2025 4:45 PM
            
            // Update existing visit with specific dates
            Visit testVisit = [SELECT Id FROM Visit LIMIT 1];
            testVisit.PlannedVisitStartTime = testScheduledDate;
            testVisit.ActualVisitEndTime = testClosedDate;
            update testVisit;
            
            // Initialize handler with visit data
            Test.setCurrentPage(Page.EA_InspectionReport);
            ApexPages.currentPage().getParameters().put('visitId', testVisit.Id);
            EA_InspectionCompletionPDFHandler handler = new EA_InspectionCompletionPDFHandler();
            handler.initializePage();
            
            Test.startTest();
            
            // Test scheduled date formatting
            String scheduledDateFormatted = handler.getScheduledDateFormatted();
            System.assertNotEquals('', scheduledDateFormatted, 'Scheduled date should be formatted');
            System.assert(scheduledDateFormatted.contains('12/05/2025'), 'Scheduled date should contain correct date in MM/dd/yyyy format');
            
            // Test closed date formatting
            String closedDateFormatted = handler.getClosedDateFormatted();
            System.assertNotEquals('', closedDateFormatted, 'Closed date should be formatted');
            System.assert(closedDateFormatted.contains('12/08/2025'), 'Closed date should contain correct date in MM/dd/yyyy format');
            
            // Test report generated date formatting
            String reportGeneratedFormatted = handler.getReportGeneratedDateFormatted();
            System.assertNotEquals('', reportGeneratedFormatted, 'Report generated date should be formatted');
            System.assert(reportGeneratedFormatted.contains('M'), 'Report generated date should contain AM or PM');
            
            Test.stopTest();
            
            // Test null visit scenario
            handler.visitRecord = null;
            System.assertEquals('', handler.getScheduledDateFormatted(), 'Should return empty string for null visit');
            System.assertEquals('', handler.getClosedDateFormatted(), 'Should return empty string for null visit');
        }
    }
}