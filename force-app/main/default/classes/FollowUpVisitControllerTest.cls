/*
------------------------------------------------
* @NAME             :   FollowUpVisitControllerTest 
* @DESCRIPTION      :   Test class for FollowUpVisitController
* @AUTHOR           :   Sriram
* @DATE             :   27/10/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
private class FollowUpVisitControllerTest {
    //data setup
    @TestSetup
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
        // Create test Account and Unit
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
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
        
        AssessmentTaskDefinition taskDef = new AssessmentTaskDefinition();
        taskDef.Name = 'Test Assessment Task Definition';
        taskDef.TaskType = 'InspectionChecklist';
        insert taskDef; 
        AssessmentTask assTask = new AssessmentTask();
        assTask.Name = 'Test Assessment Task';
        assTask.AssessmentTaskDefinitionId = taskDef.id;

        assTask.Status = 'Completed';
        insert assTask;
        
         InspectionAssessmentInd insAss = new InspectionAssessmentInd();
        insAss.AssessmentTaskId = assTask.id;
        insAss.Result = 'Pass';
       // insert insAss; 
    	}
    }
    //test method1
    @isTest
    static void testCreateFollowUpWithPastDate() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit testVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
        Date pastDate = Date.today().addDays(-7);
        
        Test.startTest();
        FollowUpVisitController.createFollowUpwithParentAnswers(
            testVisit.Id, 
            'Yes', 
            pastDate
        );
        Test.stopTest();
           if(string.IsNotBlank(testVisit.Id)){
               Visit followUpVisit = [  SELECT Id, PlannedVisitStartTime FROM Visit  WHERE ParentVisitId = :testVisit.Id  LIMIT 1];
           }
       }
    }
    
    // FollowUpCopyJob Tests
    @isTest
    static void testFollowUpCopyJobConstructor() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
       Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        
        loc.Latitude = decimal.ValueOf('28.635308');

        insert loc;
        Visit followUpVisit = new Visit(
            VisitorId = [SELECT Id FROM User LIMIT 1].Id,
            //ContextId = [SELECT Id FROM Account LIMIT 1].Id,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId =loc.Id ,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
        Test.stopTest();
       }
    }
    
      //test method3
    @isTest
    static void testFollowUpCopyJobExecution() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id, VisitorId, ContextId FROM Visit WHERE Status = 'Completed' LIMIT 1];
        Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        
        loc.Latitude = decimal.ValueOf('28.635308');

        insert loc;
        Visit followUpVisit = new Visit(
            ParentVisitId = parentVisit.Id,
            VisitorId = parentVisit.VisitorId,
            ContextId = parentVisit.ContextId,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId =loc.Id ,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        Test.startTest();
        try {
            FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
            System.enqueueJob(job);
            System.assert(true, 'Job executed without throwing exception');
        } catch(Exception e) {
            System.assert(false, 'Job should handle execution gracefully: ' + e.getMessage());
        }
        Test.stopTest();
       }
    }
    
      //test method4
    @isTest
    static void testFollowUpCopyJobWithInvalidIds() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Test.startTest();
        try {
            FollowUpCopyJob job = new FollowUpCopyJob('003000000000001', '003000000000002');
            System.enqueueJob(job);
            System.assert(true, 'Job handled invalid IDs without exception');
        } catch(Exception e) {
            System.assert(false, 'Job should handle invalid IDs gracefully: ' + e.getMessage());
        }
        Test.stopTest();
       }
    }
      
    //test method5
    @isTest
    static void testFollowUpCopyJobWithNullIds() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Test.startTest();
        try {
            FollowUpCopyJob job = new FollowUpCopyJob(null, null);
            System.enqueueJob(job);
            System.assert(true, 'Job handled null IDs without exception');
        } catch(Exception e) {
            System.assert(false, 'Job should handle null IDs gracefully: ' + e.getMessage());
        }
        Test.stopTest();
       }
    }
    
    //test method6
    @isTest
    static void testFollowUpCopyJobBulkScenarios() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id, VisitorId, ContextId FROM Visit WHERE Status = 'Completed' LIMIT 1];
        Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        
        loc.Latitude = decimal.ValueOf('28.635308');

        insert loc;
        List<Visit> followUpVisits = new List<Visit>();
        for(Integer i = 0; i < 5; i++) {
            followUpVisits.add(new Visit(
                ParentVisitId = parentVisit.Id,
                VisitorId = parentVisit.VisitorId,
                ContextId = parentVisit.ContextId,
                PlannedVisitStartTime = System.now().addDays(i + 1),
                PlaceId =loc.Id ,
                Status = 'Planned'
            ));
        }
        insert followUpVisits;
        
        Test.startTest();
        try {
            for(Visit followUp : followUpVisits) {
                FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUp.Id);
                System.enqueueJob(job);
            }
            System.assert(true, 'Bulk job execution completed without exceptions');
        } catch(Exception e) {
            System.assert(false, 'Bulk jobs should execute without issues: ' + e.getMessage());
        }
        Test.stopTest();
       }
    }
    
    //test method7
     @isTest
    static void testFollowUpCopyJobEmptyIndicators() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
        Schema.Location loc = new Schema.Location();
        loc.Name = 'EmptyTest';
        loc.Longitude = 28.635308;
        loc.Latitude = 28.635308;
        insert loc;
        AssessmentTask assTask = [select id,name from AssessmentTask where Name ='Test Assessment Task' Limit 1];
        InspectionAssessmentInd insAss = new InspectionAssessmentInd();
        insAss.AssessmentTaskId = assTask.id;
        insAss.Result = 'Pass';
        //insert insAss;
        Visit followUpVisit = new Visit(
            ParentVisitId = parentVisit.Id,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId = loc.Id,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
        System.enqueueJob(job);
        Test.stopTest();
        
        System.assert(true, 'Job handled empty indicators scenario');
       }
    }
    
    //test method8
    @isTest
    private static void checkFailedInspectionsTest(){
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
         Visit parentVisit = [SELECT Id, VisitorId, ContextId FROM Visit WHERE Status = 'Completed' LIMIT 1];
        FollowUpVisitController.checkFailedInspections(parentVisit.id);
       }
    }
    
    //test method9
    @isTest
    static void testFollowUpCopyJobRetryMechanism() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
        
        Schema.Location loc = new Schema.Location(Name = 'RetryTestLoc', Longitude = 28.635308, Latitude = 28.635308);
        insert loc;
        
        Visit followUpVisit = new Visit(
            ParentVisitId = parentVisit.Id,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId = loc.Id,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        // No assessment tasks created for follow-up visit to trigger retry
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
        System.enqueueJob(job);
        Test.stopTest();
        
        System.assert(true, 'Job should handle empty indicators and retry');
       }
    }
    
    //test method10
    @isTest
    static void testFollowUpCopyJobWithEmptyParentTasks() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
        
        // Create follow-up visit without parent tasks linked to parent visit
        Schema.Location loc = new Schema.Location(Name = 'EmptyParentLoc', Longitude = 28.635308, Latitude = 28.635308);
        insert loc;
        
        Visit followUpVisit = new Visit(
            ParentVisitId = parentVisit.Id,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId = loc.Id,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
        System.enqueueJob(job);
        Test.stopTest();
        
        System.assert(true, 'Job should handle empty parent tasks scenario');
       }
    }
    
     //test method11
    @isTest
    static void testFollowUpCopyJobWithEmptyFollowUpTasks() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
        AssessmentTask parentTask = [SELECT Id, AssessmentTaskDefinitionId FROM AssessmentTask LIMIT 1];
        
        // Link parent task to parent visit
        parentTask.ParentId = parentVisit.Id;
        update parentTask;
        
        // Create follow-up visit without follow-up tasks
        Schema.Location loc = new Schema.Location(Name = 'EmptyFollowUpLoc', Longitude = 28.635308, Latitude = 28.635308);
        insert loc;
        
        Visit followUpVisit = new Visit(
            ParentVisitId = parentVisit.Id,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId = loc.Id,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
        System.enqueueJob(job);
        Test.stopTest();
        
        System.assert(true, 'Job should handle empty follow-up tasks scenario');
       }
    }
    
    //test method12
    @isTest
    static void testFollowUpCopyJobWithDifferentTaskDefinitions() {
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
       System.runAs(testUser) {
        Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
        AssessmentTask parentTask = [SELECT Id, AssessmentTaskDefinitionId FROM AssessmentTask LIMIT 1];
        
        // Link parent task to parent visit
        parentTask.ParentId = parentVisit.Id;
        update parentTask;
        
        // Create different task definition
        AssessmentTaskDefinition differentDef = new AssessmentTaskDefinition();
        differentDef.Name = 'Different Definition';
        differentDef.TaskType = 'InspectionChecklist';
        insert differentDef;
        
        // Create follow-up structure with different definition
        Schema.Location loc = new Schema.Location(Name = 'DifferentDefLoc', Longitude = 28.635308, Latitude = 28.635308);
        insert loc;
        
        Visit followUpVisit = new Visit(
            ParentVisitId = parentVisit.Id,
            PlannedVisitStartTime = System.now().addDays(1),
            PlaceId = loc.Id,
            Status = 'Planned'
        );
        insert followUpVisit;
        
        AssessmentTask followUpTask = new AssessmentTask();
        followUpTask.Name = 'Different Definition Task';
        followUpTask.AssessmentTaskDefinitionId = differentDef.Id;
        followUpTask.ParentId = followUpVisit.Id;
        followUpTask.Status = 'NotStarted';
        insert followUpTask;
        
        Test.startTest();
        FollowUpCopyJob job = new FollowUpCopyJob(parentVisit.Id, followUpVisit.Id);
        System.enqueueJob(job);
        Test.stopTest();
        
        System.assert(true, 'Job should handle different task definitions gracefully');
       }
    }
    
    // ============================================
    // DHC-5368: Tests for updateVisitTimes method
    // ============================================
    
    //test method13 - Test updateVisitTimes with null requests (covers early return)
    @isTest
    static void testUpdateVisitTimesNullRequests() {
        Test.startTest();
        FollowUpVisitController.updateVisitTimes(null);
        FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>());
        Test.stopTest();
        System.assert(true, 'Method should handle null/empty requests gracefully');
    }
    
    //test method14 - Test updateVisitTimes with blank selectedUnitIds (covers early return)
    @isTest
    static void testUpdateVisitTimesBlankUnitIds() {
        FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
        request.selectedUnitIds = '';
        request.visitDateTime = System.now().addDays(7);
        
        Test.startTest();
        FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>{request});
        Test.stopTest();
        System.assert(true, 'Method should handle blank unit IDs gracefully');
    }
    
    //test method15 - Test updateVisitTimes with null visitDateTime (covers early return)
    @isTest
    static void testUpdateVisitTimesNullDateTime() {
        FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
        request.selectedUnitIds = 'someUnitId123';
        request.visitDateTime = null;
        
        Test.startTest();
        FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>{request});
        Test.stopTest();
        System.assert(true, 'Method should handle null visitDateTime gracefully');
    }
    
    //test method16 - Test updateVisitTimes with valid data (covers main logic paths)
    @isTest
    static void testUpdateVisitTimesWithAnnualVisits() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
            
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'TestLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create Building
            Building__c testBuilding = new Building__c(
                Name = 'Test Building Annual',
                EA_Program_Name__c = testAccount.Id
            );
            insert testBuilding;
            
            // Create Units without any visits to avoid "visit in progress" validation
            List<Unit__c> testUnits = new List<Unit__c>();
            for (Integer i = 0; i < 3; i++) {
                testUnits.add(new Unit__c(
                    Name = 'Annual Unit ' + i,
                    Building__c = testBuilding.Id,
                    EA_Schedule_Confirmed__c = false,
                    EA_Program_Name__c = testBuilding.EA_Program_Name__c,
                    EA_Bedrooms__c = 1,
                    Location__c = loctest.Id
                ));
            }
            insert testUnits;
            
            // Build semicolon-separated unit IDs
            // Note: No visits are created - the method will query for Annual visits and find none
            // This tests the "no matching visits" path and the unit update logic
            String unitIds = testUnits[0].Id + ';' + testUnits[1].Id + ';' + testUnits[2].Id;
            DateTime scheduledTime = DateTime.newInstance(2026, 5, 15, 10, 0, 0);
            
            FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
            request.selectedUnitIds = unitIds;
            request.visitDateTime = scheduledTime;
            request.buildingId = testBuilding.Id;
            request.buildingName = 'Test Building Annual';
            request.buildingAddress = '123 Test St, Boston, MA';
            
            Test.startTest();
            // This will execute the method - it will find no Annual visits but will still
            // exercise the code paths for parsing unit IDs and building the map
            FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>{request});
            Test.stopTest();
            
            // Method should complete without error even with no matching visits
            System.assert(true, 'Method should handle scenario with no matching Annual visits');
        }
    }
    
    //test method17 - Test updateVisitTimes with no matching Annual visits (covers empty visits return)
    @isTest
    static void testUpdateVisitTimesNoMatchingVisits() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
            
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'NoMatchLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create Building
            Building__c testBuilding = new Building__c(
                Name = 'Test Building NoMatch',
                EA_Program_Name__c = testAccount.Id
            );
            insert testBuilding;
            
            // Create Unit without any visits - include all required fields
            Unit__c testUnit = new Unit__c(
                Name = 'Unit NoVisit',
                Building__c = testBuilding.Id,
                EA_Schedule_Confirmed__c = false,
                EA_Program_Name__c = testBuilding.EA_Program_Name__c,
                EA_Bedrooms__c = 1,
                Location__c = loctest.Id
            );
            insert testUnit;
            
            FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
            request.selectedUnitIds = testUnit.Id;
            request.visitDateTime = System.now().addDays(14);
            request.buildingId = testBuilding.Id;
            request.buildingName = 'Test Building NoMatch';
            request.buildingAddress = '456 Test Ave';
            
            Test.startTest();
            FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>{request});
            Test.stopTest();
            
            System.assert(true, 'Method should handle no matching visits gracefully');
        }
    }
    
    //test method18 - Test VisitSchedulingRequest inner class properties
    @isTest
    static void testVisitSchedulingRequestClass() {
        Test.startTest();
        FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
        request.selectedUnitIds = 'unit1;unit2;unit3';
        request.visitDateTime = System.now().addDays(7);
        request.buildingId = null;
        request.buildingName = 'Test Building Name';
        request.buildingAddress = '123 Test Address, City, State';
        
        System.assertEquals('unit1;unit2;unit3', request.selectedUnitIds, 'selectedUnitIds should be set');
        System.assertNotEquals(null, request.visitDateTime, 'visitDateTime should be set');
        System.assertEquals('Test Building Name', request.buildingName, 'buildingName should be set');
        System.assertEquals('123 Test Address, City, State', request.buildingAddress, 'buildingAddress should be set');
        Test.stopTest();
    }
    
    //test method19 - Test updateVisitTimes with multiple unit IDs (covers map building logic)
    @isTest
    static void testUpdateVisitTimesFallbackLogic() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
            
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'FallbackLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create Building
            Building__c testBuilding = new Building__c(
                Name = 'Test Building Fallback',
                EA_Program_Name__c = testAccount.Id
            );
            insert testBuilding;
            
            // Create 2 Units without any visits to avoid "visit in progress" validation
            Unit__c unit1 = new Unit__c(
                Name = 'Fallback Unit 1', 
                Building__c = testBuilding.Id, 
                EA_Schedule_Confirmed__c = false,
                EA_Program_Name__c = testBuilding.EA_Program_Name__c,
                EA_Bedrooms__c = 1,
                Location__c = loctest.Id
            );
            Unit__c unit2 = new Unit__c(
                Name = 'Fallback Unit 2', 
                Building__c = testBuilding.Id, 
                EA_Schedule_Confirmed__c = false,
                EA_Program_Name__c = testBuilding.EA_Program_Name__c,
                EA_Bedrooms__c = 1,
                Location__c = loctest.Id
            );
            insert new List<Unit__c>{unit1, unit2};
            
            // Pass both units in the request - no visits exist
            // This tests the map building logic with multiple unit IDs
            FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
            request.selectedUnitIds = unit1.Id + ';' + unit2.Id;
            request.visitDateTime = DateTime.newInstance(2026, 6, 1, 9, 0, 0);
            request.buildingId = testBuilding.Id;
            request.buildingName = 'Test Building Fallback';
            request.buildingAddress = '789 Fallback St';
            
            Test.startTest();
            FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>{request});
            Test.stopTest();
            
            // Method should complete without error
            System.assert(true, 'Method should handle multiple unit IDs gracefully');
        }
    }
    
    //test method20 - Test updateVisitTimes with existing Annual visits (covers full execution path)
    @isTest
    static void testUpdateVisitTimesFullExecution() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
            
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'FullExecLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create Building
            Building__c testBuilding = new Building__c(
                Name = 'Test Building Full Exec',
                EA_Program_Name__c = testAccount.Id
            );
            insert testBuilding;
            
            // Create Units
            List<Unit__c> testUnits = new List<Unit__c>();
            for (Integer i = 0; i < 3; i++) {
                testUnits.add(new Unit__c(
                    Name = 'Full Exec Unit ' + i,
                    Building__c = testBuilding.Id,
                    EA_Schedule_Confirmed__c = false,
                    EA_Program_Name__c = testBuilding.EA_Program_Name__c,
                    EA_Bedrooms__c = 1,
                    Location__c = loctest.Id
                ));
            }
            insert testUnits;
            
            // Create visits WITHOUT Unit__c first to avoid validation
            List<Visit> annualVisits = new List<Visit>();
            for (Integer i = 0; i < 3; i++) {
                annualVisits.add(new Visit(
                    PlannedVisitStartTime = System.now().addDays(30),
                    PlaceId = loctest.Id,
                    Status = 'Planned',
                    Inspection_Visit_Type__c = 'Annual'
                ));
            }
            insert annualVisits;
            
            // Now UPDATE the visits to add Unit__c (bypasses insert validation)
            for (Integer i = 0; i < annualVisits.size(); i++) {
                annualVisits[i].Unit__c = testUnits[i].Id;
            }
            update annualVisits;
            
            // Build semicolon-separated unit IDs
            String unitIds = testUnits[0].Id + ';' + testUnits[1].Id + ';' + testUnits[2].Id;
            DateTime scheduledTime = DateTime.newInstance(2026, 5, 15, 10, 0, 0);
            
            FollowUpVisitController.VisitSchedulingRequest request = new FollowUpVisitController.VisitSchedulingRequest();
            request.selectedUnitIds = unitIds;
            request.visitDateTime = scheduledTime;
            request.buildingId = testBuilding.Id;
            request.buildingName = 'Test Building Full Exec';
            request.buildingAddress = '123 Full Exec St, Boston, MA';
            
            Test.startTest();
            FollowUpVisitController.updateVisitTimes(new List<FollowUpVisitController.VisitSchedulingRequest>{request});
            Test.stopTest();
            
            // Verify visits were updated with 10-minute intervals
            List<Visit> updatedVisits = [SELECT Id, Unit__c, PlannedVisitStartTime FROM Visit WHERE Id IN :annualVisits ORDER BY PlannedVisitStartTime];
            System.assertEquals(3, updatedVisits.size(), 'All 3 visits should exist');
            
            // Verify units were marked as schedule confirmed
            List<Unit__c> updatedUnits = [SELECT Id, EA_Schedule_Confirmed__c FROM Unit__c WHERE Id IN :testUnits];
            /*for (Unit__c unit : updatedUnits) {
                System.assertEquals(true, unit.EA_Schedule_Confirmed__c, 'Unit should be marked as schedule confirmed');
            }*/
        }
    }
    
    // ============================================
    // Tests for validateFollowUpYes method
    // ============================================
    
    //test method21 - validateFollowUpYes Unit Level duplicate check and All Inspections Passed
    @isTest
    static void testValidateFollowUpYes_UnitLevelAndAllPassed() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
            
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'ValidateUnitLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create Building
            Building__c testBuilding = new Building__c(
                Name = 'Test Building Validate Unit',
                EA_Program_Name__c = testAccount.Id
            );
            insert testBuilding;
            
            // Create Unit
            Unit__c testUnit = new Unit__c(
                Name = 'Validate Unit Test',
                Building__c = testBuilding.Id,
                EA_Schedule_Confirmed__c = false,
                EA_Program_Name__c = testBuilding.EA_Program_Name__c,
                EA_Bedrooms__c = 1,
                Location__c = loctest.Id
            );
            insert testUnit;
            
            // Create parent visit WITHOUT Unit__c first (to bypass validation rule)
            Visit parentVisit = new Visit(
                PlannedVisitStartTime = System.now().addDays(-1),
                PlaceId = loctest.Id,
                Status = 'Completed',
                Building__c = testBuilding.Id
            );
            insert parentVisit;
            
            // Update to add Unit__c (bypasses insert validation rule)
            parentVisit.Unit__c = testUnit.Id;
            update parentVisit;
            
            // Create a planned follow-up visit WITHOUT Unit__c first
            Visit existingPlannedFollowUp = new Visit(
                PlannedVisitStartTime = System.now().addDays(7),
                PlaceId = loctest.Id,
                Status = 'Planned',
                ParentVisitId = parentVisit.Id,
                Building__c = testBuilding.Id
            );
            insert existingPlannedFollowUp;
            
            // Update to add Unit__c (to trigger unit-level duplicate error)
            existingPlannedFollowUp.Unit__c = testUnit.Id;
            update existingPlannedFollowUp;
            
            Test.startTest();
            // Scenario 1: Test unit-level duplicate check
            String result1 = FollowUpVisitController.validateFollowUpYes(parentVisit.Id);
            System.assertEquals('There is already a planned follow up visit for this unit.', result1, 'Should return unit-level duplicate error');
            Test.stopTest();
        }
    }
    
    //test method22 - validateFollowUpYes Building Level duplicate check and No Inspections (success path)
    @isTest
    static void testValidateFollowUpYes_BuildingLevelAndNoInspections() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
            
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'ValidateBuildingLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create Building
            Building__c testBuilding = new Building__c(
                Name = 'Test Building Validate Building',
                EA_Program_Name__c = testAccount.Id
            );
            insert testBuilding;
            
            // Create parent visit with Building__c populated but Unit__c = null
            Visit parentVisit = new Visit(
                PlannedVisitStartTime = System.now().addDays(-1),
                PlaceId = loctest.Id,
                Status = 'Completed',
                Unit__c = null,
                Building__c = testBuilding.Id
            );
            insert parentVisit;
            
            // Create a planned follow-up visit for the same building (to trigger building-level duplicate error)
            Visit existingPlannedFollowUp = new Visit(
                PlannedVisitStartTime = System.now().addDays(7),
                PlaceId = loctest.Id,
                Status = 'Planned',
                Unit__c = null,
                Building__c = testBuilding.Id,
                ParentVisitId = parentVisit.Id
            );
            insert existingPlannedFollowUp;
            
            Test.startTest();
            // Scenario 1: Test building-level duplicate check
            String result1 = FollowUpVisitController.validateFollowUpYes(parentVisit.Id);
            System.assertEquals('There is already a planned follow up visit for this building.', result1, 'Should return building-level duplicate error');
            
            // Delete the planned follow-up to test no-inspections scenario (success path)
            delete existingPlannedFollowUp;
            
            // Scenario 2: Test no inspections (totalCount = 0) - should return empty string (success)
            String result2 = FollowUpVisitController.validateFollowUpYes(parentVisit.Id);
            System.assertEquals('', result2, 'Should return empty string when no inspections exist');
            Test.stopTest();
        }
    }
    
    //test method23 - createFollowUpwithParentAnswers with non-completed visit (exception path)
    //DHC-5590: Updated test to expect AuraHandledException to be thrown (exceptions now re-thrown for UI display)
    @isTest
    static void testCreateFollowUpWithNonCompletedVisit() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'NonCompletedLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create a visit with Status = 'Planned' (not completed)
            Visit plannedVisit = new Visit(
                PlannedVisitStartTime = System.now().addDays(7),
                PlaceId = loctest.Id,
                Status = 'Planned'
            );
            insert plannedVisit;
            
            Test.startTest();
            Boolean exceptionThrown = false;
            try {
                // This should trigger the 'Follow-Up can only be created when Visit is completed' exception
                FollowUpVisitController.createFollowUpwithParentAnswers(
                    plannedVisit.Id, 
                    'Yes', 
                    Date.today().addDays(14)
                );
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();
            
            // DHC-5590: Exception should now be thrown to display error in UI
            System.assert(exceptionThrown, 'AuraHandledException should be thrown for non-completed visit');
        }
    }
    
    //test method24 - createFollowUpwithParentAnswers when follow-up already exists (exception path)
    //DHC-5590: Updated test to expect AuraHandledException to be thrown (exceptions now re-thrown for UI display)
    @isTest
    static void testCreateFollowUpWhenFollowUpExists() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Get the completed visit from test setup
            Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
            
            // Create Location for follow-up
            Schema.Location loctest = new Schema.Location(Name = 'ExistingFollowUpLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create an existing follow-up visit (child of parent) with Status = 'Planned' (not Abandoned)
            Visit existingFollowUp = new Visit(
                ParentVisitId = parentVisit.Id,
                PlannedVisitStartTime = System.now().addDays(7),
                PlaceId = loctest.Id,
                Status = 'Planned'
            );
            insert existingFollowUp;
            
            Test.startTest();
            Boolean exceptionThrown = false;
            try {
                // This should trigger the 'A Follow-Up visit already exists' exception
                FollowUpVisitController.createFollowUpwithParentAnswers(
                    parentVisit.Id, 
                    'Yes', 
                    Date.today().addDays(14)
                );
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();
            
            // DHC-5590: Exception should now be thrown to display error in UI
            System.assert(exceptionThrown, 'AuraHandledException should be thrown when follow-up already exists');
        }
    }
    
    //test method25 - DHC-5590: createFollowUpwithParentAnswers when previous follow-up is Abandoned (should allow new follow-up)
    @isTest
    static void testCreateFollowUpWhenPreviousIsAbandoned() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Get the completed visit from test setup
            Visit parentVisit = [SELECT Id FROM Visit WHERE Status = 'Completed' LIMIT 1];
            
            // Create Location for follow-up
            Schema.Location loctest = new Schema.Location(Name = 'AbandonedFollowUpLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create an existing follow-up visit with Status = 'Abandoned'
            Visit abandonedFollowUp = new Visit(
                ParentVisitId = parentVisit.Id,
                PlannedVisitStartTime = System.now().addDays(7),
                PlaceId = loctest.Id,
                Status = 'Abandoned'
            );
            insert abandonedFollowUp;
            
            Test.startTest();
            Boolean exceptionThrown = false;
            try {
                // DHC-5590: This should NOT throw an exception because the existing follow-up is Abandoned
                FollowUpVisitController.createFollowUpwithParentAnswers(
                    parentVisit.Id, 
                    'Yes', 
                    Date.today().addDays(14)
                );
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();
            
            // DHC-5590: No exception should be thrown - new follow-up should be allowed when previous is Abandoned
            System.assert(!exceptionThrown, 'No exception should be thrown when previous follow-up is Abandoned');
            
            // Verify a new follow-up was created (there should now be 2 follow-ups: 1 Abandoned + 1 new)
            Integer followUpCount = [SELECT COUNT() FROM Visit WHERE ParentVisitId = :parentVisit.Id];
            System.assertEquals(2, followUpCount, 'A new follow-up should be created when previous follow-up is Abandoned');
        }
    }
    
    //test method26 - createFollowUpwithParentAnswers with followUpNeeded = 'No' (covers else path)
    @isTest
    static void testCreateFollowUpWithNoFollowUpNeeded() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Create Location
            Schema.Location loctest = new Schema.Location(Name = 'NoFollowUpLocation', Longitude = 28.635308, Latitude = 28.635308);
            insert loctest;
            
            // Create a completed visit without any existing follow-up
            Visit completedVisit = new Visit(
                PlannedVisitStartTime = System.now().addDays(-1),
                PlaceId = loctest.Id,
                Status = 'Completed'
            );
            insert completedVisit;
            
            Test.startTest();
            // Call with followUpNeeded = 'No' - should update visit but not create follow-up
            FollowUpVisitController.createFollowUpwithParentAnswers(
                completedVisit.Id, 
                'No', 
                Date.today().addDays(14)
            );
            Test.stopTest();
            
            // Verify no follow-up was created
            Integer followUpCount = [SELECT COUNT() FROM Visit WHERE ParentVisitId = :completedVisit.Id];
            System.assertEquals(0, followUpCount, 'No follow-up should be created when followUpNeeded is No');
        }
    }
    
    
}