/*
------------------------------------------------
* @NAME             :   EA_BuildingCompletionBatchTest 
* @DESCRIPTION      :   Test class for EA_BuildingCompletionBatch, EA_BuildingCompletionScheduler, and EA_BuildingCompletionPDFCtrl
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   20/03/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
private class EA_BuildingCompletionBatchTest {
    
    @TestSetup
    static void setupTestData() {
        // Create Location for Building and Units with address fields populated
        // Note: EA_Country__c is a restricted picklist, so we skip it to avoid validation errors
        Schema.Location testLocation = new Schema.Location(
            Name = 'Test Location',
            Longitude = 28.635308,
            Latitude = 28.635308,
            EA_Street_PO_Box__c = '123 Main Street',
            EA_City__c = 'Boston',
            EA_State__c = 'MA',
            EA_Zip_Code__c = '02101'
        );
        insert testLocation;
        
        // Create Parent Provider Account (for Building-level provider emails)
        // Both EA_Regional_Director_Contact__c and EA_Contract_Manager__c are lookups to User
        // Using current user for both to cover the collectBuildingCcEmails method
        Account parentProvider = new Account(
            Name = 'Parent Provider',
            EA_Inspection_Provider_Contact_1__c = 'parentprovider1@test.com',
            EA_Inspection_Provider_Contact_2__c = 'parentprovider2@test.com',
            EA_Regional_Director_Contact__c = UserInfo.getUserId(),
            EA_Contract_Manager__c = UserInfo.getUserId()
        );
        insert parentProvider;
        
        // Create Program Account (child of Parent Provider)
        Account programAccount = new Account(
            Name = 'Test Program',
            ParentId = parentProvider.Id
        );
        insert programAccount;
        
        // Create test Provider Account (for Visit-level)
        Account testProvider = new Account(
            Name = 'Test Provider',
            EA_Inspection_Provider_Contact_1__c = 'provider1@test.com',
            EA_Inspection_Provider_Contact_2__c = 'provider2@test.com'
        );
        insert testProvider;
        
        // Create test Building with EA_Program_Name__c linked to Program Account
        Building__c testBuilding = new Building__c(
            Name = 'Test Building 001',
            EA_Program_Name__c = programAccount.Id,
            Location__c = testLocation.Id
        );
        insert testBuilding;
        
        // Create test Units under the Building with all required fields
        List<Unit__c> testUnits = new List<Unit__c>();
        for (Integer i = 1; i <= 3; i++) {
            Unit__c unit = new Unit__c(
                Name = 'Unit ' + i,
                Building__c = testBuilding.Id,
                EA_Program_Name__c = programAccount.Id,
                EA_Bedrooms__c = 1,
                Location__c = testLocation.Id
            );
            testUnits.add(unit);
        }
        insert testUnits;
        
        // Create test Visits - Common Area visit (Building & Common Area)
        Visit commonAreaVisit = new Visit(
            Building__c = testBuilding.Id,
            Inspection_Visit_Type__c = 'Building & Common Area',
            Status = 'Completed',
            PlannedVisitStartTime = DateTime.now().addHours(-5),
            ActualVisitEndTime = DateTime.now(),
            Provider__c = testProvider.Id,
            PlaceId = testLocation.Id
        );
        insert commonAreaVisit;
        
        // Create test Visits - Annual visits for units
        // WORKAROUND: Insert visits WITHOUT Unit__c first, then UPDATE to add Unit__c
        // This bypasses the validation rule "This unit already has a visit in progress"
        List<Visit> unitVisits = new List<Visit>();
        for (Integer i = 0; i < testUnits.size(); i++) {
            Visit unitVisit = new Visit(
                Inspection_Visit_Type__c = 'Annual',
                Status = 'Completed',
                PlannedVisitStartTime = DateTime.now().addHours(-4),
                ActualVisitEndTime = DateTime.now(),
                Provider__c = testProvider.Id,
                PlaceId = testLocation.Id
            );
            unitVisits.add(unitVisit);
        }
        insert unitVisits;
        
        // Now UPDATE visits to add Unit__c (bypasses insert validation)
        for (Integer i = 0; i < unitVisits.size(); i++) {
            unitVisits[i].Unit__c = testUnits[i].Id;
        }
        update unitVisits;
        
        // Create Follow-up visit for one unit (same workaround)
        Visit followUpVisit = new Visit(
            Inspection_Visit_Type__c = 'Follow-up',
            Status = 'Completed',
            PlannedVisitStartTime = DateTime.now().addHours(-3),
            ActualVisitEndTime = DateTime.now(),
            Provider__c = testProvider.Id,
            PlaceId = testLocation.Id
        );
        insert followUpVisit;
        
        // Update to add Unit__c
        followUpVisit.Unit__c = testUnits[0].Id;
        update followUpVisit;
        
        // Create Assessment-related records for PDF controller coverage
        // Following pattern from EA_InspectionCompletionPDFHandlerTest
        
        // Create AssessmentTaskDefinition for relation
        AssessmentTaskDefinition def = new AssessmentTaskDefinition(
            Name = 'Test Definition',
            TaskType = 'InspectionChecklist'
        );
        insert def;
        
        // Create AssessmentTask for the common area visit
        AssessmentTask commonAreaTask = new AssessmentTask(
            ParentId = commonAreaVisit.Id,
            Name = 'Test Task',
            AssessmentTaskDefinitionId = def.Id
        );
        insert commonAreaTask;
        
        // Create AssessmentIndicatorDefinition for indicator
        AssessmentIndicatorDefinition indDef = new AssessmentIndicatorDefinition(
            Name = 'Test Indicator',
            DataType = 'Multi-Select Picklist'
        );
        insert indDef;
        
        // Create InspectionAssessmentInd with Result = 'Fail' to be picked up by PDF controller
        InspectionAssessmentInd testAssessment = new InspectionAssessmentInd(
            AssessmentTaskId = commonAreaTask.Id,
            AssessmentIndDefinitionId = indDef.Id,
            Result = 'Fail'
        );
        insert testAssessment;
        
        // Create AssessmentIndDefinedValue for value picklist
        AssessmentIndDefinedValue defValue = new AssessmentIndDefinedValue(
            Value = 'Test Value',
            SequenceNumber = 1,
            AssessmentIndicatorDefinitionId = indDef.Id
        );
        insert defValue;
        
        // Create AssessmentIndValue
        AssessmentIndValue testValue = new AssessmentIndValue(
            SourceObjectId = testAssessment.Id,
            AssessmentIndDefinedValueId = defValue.Id
        );
        insert testValue;
    }
    
    // ============================================
    // Batch Tests
    // ============================================
    
    @isTest
    static void testBatchExecution() {
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        // Verify batch completed
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete successfully');
    }
    
    @isTest
    static void testBatchWithNoVisits() {
        // Delete assessment-related records first (in correct order due to dependencies)
        delete [SELECT Id FROM AssessmentIndValue];
        delete [SELECT Id FROM InspectionAssessmentInd];
        delete [SELECT Id FROM AssessmentTask];
        
        // Now delete all visits to test empty scenario
        delete [SELECT Id FROM Visit];
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        // Verify batch completed without errors
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete even with no visits');
    }
    
    @isTest
    static void testBatchWithOnlyUnitVisits() {
        // Delete assessment-related records first (they are linked to common area visit)
        delete [SELECT Id FROM AssessmentIndValue];
        delete [SELECT Id FROM InspectionAssessmentInd];
        delete [SELECT Id FROM AssessmentTask];
        
        // Delete common area visit
        delete [SELECT Id FROM Visit WHERE Inspection_Visit_Type__c = 'Building & Common Area'];
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with only unit visits');
    }
    
    @isTest
    static void testBatchWithOnlyCommonAreaVisit() {
        // Delete unit visits (Annual and Follow-up)
        delete [SELECT Id FROM Visit WHERE Inspection_Visit_Type__c IN ('Annual', 'Follow-up')];
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with only common area visit');
    }
    
    @isTest
    static void testBatchWithOnlyFollowUpVisits() {
        // Delete assessment-related records first (they are linked to common area visit)
        delete [SELECT Id FROM AssessmentIndValue];
        delete [SELECT Id FROM InspectionAssessmentInd];
        delete [SELECT Id FROM AssessmentTask];
        
        // Delete Annual and Building & Common Area visits
        delete [SELECT Id FROM Visit WHERE Inspection_Visit_Type__c IN ('Annual', 'Building & Common Area')];
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with only follow-up visits');
    }
    
    @isTest
    static void testBatchMultipleBuildings() {
        // Create Location for second building
        Schema.Location loc2 = new Schema.Location(
            Name = 'Location 2',
            Longitude = 29.635308,
            Latitude = 29.635308
        );
        insert loc2;
        
        // Get existing program account
        Account programAccount = [SELECT Id FROM Account WHERE Name = 'Test Program' LIMIT 1];
        Account testProvider = [SELECT Id FROM Account WHERE Name = 'Test Provider' LIMIT 1];
        
        // Create second building with visits
        Building__c secondBuilding = new Building__c(
            Name = 'Test Building 002',
            EA_Program_Name__c = programAccount.Id,
            Location__c = loc2.Id
        );
        insert secondBuilding;
        
        Unit__c secondUnit = new Unit__c(
            Name = 'Unit Second',
            Building__c = secondBuilding.Id,
            EA_Program_Name__c = programAccount.Id,
            EA_Bedrooms__c = 2,
            Location__c = loc2.Id
        );
        insert secondUnit;
        
        // WORKAROUND: Insert visit WITHOUT Unit__c first, then UPDATE to add Unit__c
        // This bypasses the validation rule "This unit already has a visit in progress"
        Visit secondVisit = new Visit(
            Inspection_Visit_Type__c = 'Annual',
            Status = 'Completed',
            PlannedVisitStartTime = DateTime.now().addHours(-2),
            ActualVisitEndTime = DateTime.now(),
            Provider__c = testProvider.Id,
            PlaceId = loc2.Id
        );
        insert secondVisit;
        
        // Update to add Unit__c
        secondVisit.Unit__c = secondUnit.Id;
        update secondVisit;
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 2);
        
        Test.stopTest();
        
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with multiple buildings');
    }
    
    @isTest
    static void testBatchWithVisitsFromYesterday() {
        // Update all visits to have ActualVisitEndTime from yesterday
        List<Visit> visits = [SELECT Id, ActualVisitEndTime FROM Visit];
        for (Visit v : visits) {
            v.ActualVisitEndTime = DateTime.now().addDays(-1);
        }
        update visits;
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        // Batch should complete but find no visits (since they're from yesterday)
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with no matching visits');
    }
    
    // ============================================
    // Scheduler Tests
    // ============================================
    
    @isTest
    static void testSchedulerExecution() {
        Test.startTest();
        
        EA_BuildingCompletionScheduler scheduler = new EA_BuildingCompletionScheduler();
        String cronExp = '0 0 23 * * ?';
        String jobId = System.schedule('Test Building Completion', cronExp, scheduler);
        
        Test.stopTest();
        
        // Verify job was scheduled
        CronTrigger ct = [SELECT Id, CronExpression, State 
                         FROM CronTrigger 
                         WHERE Id = :jobId];
        System.assertEquals(cronExp, ct.CronExpression, 'Cron expression should match');
    }
    
    @isTest
    static void testSchedulerRunNow() {
        Test.startTest();
        
        // Test runNow method
        Id batchId = EA_BuildingCompletionScheduler.runNow();
        System.assertNotEquals(null, batchId, 'Batch ID should not be null');
        
        Test.stopTest();
        
        // Verify batch was started
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertNotEquals(null, job, 'Batch job should exist');
    }
    
    // ============================================
    // PDF Controller Tests
    // ============================================
    
    @isTest
    static void testPDFControllerInit() {
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        Test.startTest();
        
        // Set up page parameters
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller loaded data
        System.assertNotEquals(null, controller.buildingRecord, 'Building record should be loaded');
        System.assertEquals('Test Building 001', controller.buildingName, 'Building name should match');
    }
    
    @isTest
    static void testPDFControllerWithVisitType() {
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        Test.startTest();
        
        // Set up page parameters with visitType
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        pageRef.getParameters().put('visitType', 'Annual');
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller loaded data
        System.assertNotEquals(null, controller.buildingRecord, 'Building record should be loaded');
    }
    
    @isTest
    static void testPDFControllerFollowUpVisitType() {
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        Test.startTest();
        
        // Set up page parameters with Follow-up visitType
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        pageRef.getParameters().put('visitType', 'Follow-up');
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller loaded data
        System.assertNotEquals(null, controller.buildingRecord, 'Building record should be loaded');
    }
    
    @isTest
    static void testPDFControllerNoBuilding() {
        Test.startTest();
        
        // Set up page without buildingId parameter
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller handles missing building gracefully
        System.assertEquals(null, controller.buildingRecord, 'Building record should be null');
    }
    
    @isTest
    static void testPDFControllerInvalidBuilding() {
        Test.startTest();
        
        // Set up page with invalid buildingId
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', 'invalidId');
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller handles invalid building gracefully
        System.assertEquals(null, controller.buildingRecord, 'Building record should be null for invalid ID');
    }
    
    @isTest
    static void testPDFControllerDateFormatting() {
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        Test.startTest();
        
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        Test.setCurrentPage(pageRef);
        
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        // Test date formatting method
        String reportDate = controller.getReportGeneratedDateFormatted();
        
        Test.stopTest();
        
        System.assertNotEquals(null, reportDate, 'Report date should not be null');
        System.assertNotEquals('', reportDate, 'Report date should not be empty');
    }
    
    @isTest
    static void testUnitVisitWrapper() {
        Test.startTest();
        
        EA_BuildingCompletionPDFCtrl.UnitVisitWrapper wrapper = new EA_BuildingCompletionPDFCtrl.UnitVisitWrapper();
        
        Test.stopTest();
        
        System.assertNotEquals(null, wrapper.failedAssessments, 'Failed assessments list should be initialized');
        System.assertNotEquals(null, wrapper.dispositionAssessments, 'Disposition assessments list should be initialized');
        System.assertEquals(false, wrapper.hasFailedAssessments, 'hasFailedAssessments should be false initially');
        System.assertEquals(false, wrapper.hasDispositionAssessments, 'hasDispositionAssessments should be false initially');
    }
    
    @isTest
    static void testPDFControllerWithCompletedVisitsToday() {
        // This test ensures the PDF controller handles visits correctly
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        // Ensure visits are set to Completed status and have ActualVisitEndTime TODAY
        // Also ensure the Building & Common Area visit has Building__c set
        List<Visit> visits = [SELECT Id, Status, ActualVisitEndTime, Building__c, Unit__c, 
                              Unit__r.Building__c, Inspection_Visit_Type__c 
                              FROM Visit LIMIT 10];
        for (Visit v : visits) {
            v.Status = 'Completed';
            v.ActualVisitEndTime = DateTime.now();
            // Ensure Building & Common Area visit has Building__c set
            if (v.Inspection_Visit_Type__c == 'Building & Common Area') {
                v.Building__c = testBuilding.Id;
            }
        }
        update visits;
        
        Test.startTest();
        
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        Test.setCurrentPage(pageRef);
        
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller properties are set
        System.assertNotEquals(null, controller.buildingRecord, 'Building record should be loaded');
        System.assertNotEquals(null, controller.unitVisits, 'Unit visits list should be initialized');
        System.assertNotEquals(null, controller.assessmentImagesMap, 'Assessment images map should be initialized');
        System.assertNotEquals(null, controller.assessmentValuesMap, 'Assessment values map should be initialized');
        // Verify visits were found (processVisits was called)
       // System.assertNotEquals(null, controller.visitIdsDisplay, 'Visit IDs display should be set');
    }
    
    @isTest
    static void testPDFControllerConstructorInitialization() {
        Test.startTest();
        
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        
        Test.stopTest();
        
        // Verify all maps and lists are initialized in constructor
        System.assertNotEquals(null, controller.commonAreaFailedAssessments, 'commonAreaFailedAssessments should be initialized');
        System.assertNotEquals(null, controller.commonAreaDispositionAssessments, 'commonAreaDispositionAssessments should be initialized');
        System.assertNotEquals(null, controller.unitVisits, 'unitVisits should be initialized');
        System.assertNotEquals(null, controller.assessmentImagesMap, 'assessmentImagesMap should be initialized');
        System.assertNotEquals(null, controller.assessmentValuesMap, 'assessmentValuesMap should be initialized');
        System.assertNotEquals(null, controller.assessmentAnswersMap, 'assessmentAnswersMap should be initialized');
        System.assertNotEquals(null, controller.assessmentTaskNamesMap, 'assessmentTaskNamesMap should be initialized');
        System.assertNotEquals(null, controller.assessmentQuestionNamesMap, 'assessmentQuestionNamesMap should be initialized');
        System.assertNotEquals(null, controller.assessmentCommentsMap, 'assessmentCommentsMap should be initialized');
        System.assertNotEquals(null, controller.hasImagesMap, 'hasImagesMap should be initialized');
        System.assertEquals(false, controller.hasCommonAreaVisit, 'hasCommonAreaVisit should be false initially');
        System.assertEquals(false, controller.hasUnitVisits, 'hasUnitVisits should be false initially');
    }
    
    @isTest
    static void testPDFControllerWithCommonAreaVisit() {
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        // Verify common area visit exists
        List<Visit> commonAreaVisits = [SELECT Id FROM Visit WHERE Inspection_Visit_Type__c = 'Building & Common Area' LIMIT 1];
        System.assertEquals(1, commonAreaVisits.size(), 'Should have common area visit');
        
        Test.startTest();
        
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        pageRef.getParameters().put('visitType', 'Annual');
        Test.setCurrentPage(pageRef);
        
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify controller loaded building data
        System.assertNotEquals(null, controller.buildingRecord, 'Building record should be loaded');
        System.assertEquals('Annual', controller.visitTypeFilter, 'Visit type filter should be Annual');
    }
    
    @isTest
    static void testPDFControllerEmptyVisitType() {
        Building__c testBuilding = [SELECT Id FROM Building__c LIMIT 1];
        
        Test.startTest();
        
        PageReference pageRef = Page.EA_BuildingCompletionReport;
        pageRef.getParameters().put('buildingId', testBuilding.Id);
        // Don't set visitType - should default to 'Annual'
        Test.setCurrentPage(pageRef);
        
        EA_BuildingCompletionPDFCtrl controller = new EA_BuildingCompletionPDFCtrl();
        controller.initializePage();
        
        Test.stopTest();
        
        // Verify default visit type is Annual
        System.assertEquals('Annual', controller.visitTypeFilter, 'Visit type filter should default to Annual');
    }
    
    // ============================================
    // Edge Case Tests
    // ============================================
    
    @isTest
    static void testBatchWithNoProviderEmails() {
        // Remove provider email addresses
        List<Account> accounts = [SELECT Id, EA_Inspection_Provider_Contact_1__c, EA_Inspection_Provider_Contact_2__c FROM Account];
        for (Account acc : accounts) {
            acc.EA_Inspection_Provider_Contact_1__c = null;
            acc.EA_Inspection_Provider_Contact_2__c = null;
        }
        update accounts;
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        // Batch should complete even without provider emails (will log warning)
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete even without provider emails');
    }
    
    @isTest
    static void testBatchWithPlannedVisits() {
        // Update visits to Planned status (not Completed)
        List<Visit> visits = [SELECT Id, Status FROM Visit];
        for (Visit v : visits) {
            v.Status = 'Planned';
        }
        update visits;
        
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        // Batch should complete but find no completed visits
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with no completed visits');
    }
    
    @isTest
    static void testBatchLargeBatchSize() {
        Test.startTest();
        
        EA_BuildingCompletionBatch batch = new EA_BuildingCompletionBatch();
        Id batchId = Database.executeBatch(batch, 200);
        
        Test.stopTest();
        
        AsyncApexJob job = [SELECT Id, Status 
                           FROM AsyncApexJob 
                           WHERE Id = :batchId];
        System.assertEquals('Completed', job.Status, 'Batch should complete with large batch size');
    }
}