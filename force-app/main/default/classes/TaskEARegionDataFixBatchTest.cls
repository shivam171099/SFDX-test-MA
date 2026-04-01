/*
*********************************************************
Apex Class Name    : TaskEARegionDataFixBatchTest
Created Date       : December 24, 2025
@description       : DHC-5224 - Test class for TaskEARegionDataFixBatch
@author            : Pooja Pant
*********************************************************
*/
@isTest
private class TaskEARegionDataFixBatchTest {
    
    @TestSetup
    static void setupTestData() {
        // Create test contact
        Contact testContact = new Contact(LastName = 'Test Contact');
        insert testContact;
        
        // Create test cases with EA Region
        List<Case> testCases = new List<Case>();
        testCases.add(new Case(Subject = 'Test Case 1', EA_Region__c = 'Boston', Status = 'New'));
        testCases.add(new Case(Subject = 'Test Case 2', EA_Region__c = 'Central MA', Status = 'New'));
        insert testCases;
        
        // Create Case_Family__c records
        List<Case_Family__c> caseFamilies = new List<Case_Family__c>();
        caseFamilies.add(new Case_Family__c(Case__c = testCases[0].Id, Contact__c = testContact.Id));
        insert caseFamilies;
        
        // Create Inquiry_Intake__c records
        List<Inquiry_Intake__c> intakes = new List<Inquiry_Intake__c>();
        intakes.add(new Inquiry_Intake__c(HHH_Case__c = testCases[0].Id));
        insert intakes;
        
        // Create Assessment records
        List<Assessment> assessments = new List<Assessment>();
        assessments.add(new Assessment(Name = 'Test Assessment 1', CaseId = testCases[0].Id, AssessmentStatus = 'New'));
        insert assessments;
        
        // Create PublicComplaint records
        List<PublicComplaint> complaints = new List<PublicComplaint>();
        complaints.add(new PublicComplaint(EA_Case__c = testCases[0].Id, IncidentDate = Date.today()));
        insert complaints;
        
        // Create tasks - NO EA_Region or Shelter_Region
        List<Task> testTasks = new List<Task>();
        testTasks.add(new Task(Subject = 'Task for Case', WhatId = testCases[0].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'Task for CaseFamily', WhatId = caseFamilies[0].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'Task for Intake', WhatId = intakes[0].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'Task for Assessment', WhatId = assessments[0].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'Task for Complaint', WhatId = complaints[0].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'Email: Test Email', WhatId = testCases[0].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'SMS: Test SMS', WhatId = testCases[1].Id, Status = 'Open'));
        testTasks.add(new Task(Subject = 'Task with no WhatId', Status = 'Open'));
        insert testTasks;
    }
    
    @isTest
    static void testBatchExecution() {
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(currentUser) {
            Test.startTest();
            Database.executeBatch(new TaskEARegionDataFixBatch(), 200);
            Test.stopTest();
            
            // Verify Case task updated
            Task caseTask = [SELECT EA_Region__c FROM Task WHERE Subject = 'Task for Case' LIMIT 1];
            System.assertEquals('Boston', caseTask.EA_Region__c, 'Case task should have EA Region');
            
            // Verify Case_Family task updated
            Task cfTask = [SELECT EA_Region__c FROM Task WHERE Subject = 'Task for CaseFamily' LIMIT 1];
            System.assertEquals('Boston', cfTask.EA_Region__c, 'Case Family task should have EA Region');
            
            // Verify Inquiry_Intake task updated
            Task intakeTask = [SELECT EA_Region__c FROM Task WHERE Subject = 'Task for Intake' LIMIT 1];
            System.assertEquals('Boston', intakeTask.EA_Region__c, 'Intake task should have EA Region');
            
            // Verify Assessment task updated
            Task assessmentTask = [SELECT EA_Region__c FROM Task WHERE Subject = 'Task for Assessment' LIMIT 1];
            System.assertEquals('Boston', assessmentTask.EA_Region__c, 'Assessment task should have EA Region');
            
            // Verify PublicComplaint task updated
            Task complaintTask = [SELECT EA_Region__c FROM Task WHERE Subject = 'Task for Complaint' LIMIT 1];
            System.assertEquals('Boston', complaintTask.EA_Region__c, 'PublicComplaint task should have EA Region');
        }
    }
    
    @isTest
    static void testEmailSMSExcluded() {
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(currentUser) {
            Test.startTest();
            Database.executeBatch(new TaskEARegionDataFixBatch(), 200);
            Test.stopTest();
            
            // Verify Email tasks NOT updated
            Task emailTask = [SELECT EA_Region__c FROM Task WHERE Subject LIKE 'Email:%' LIMIT 1];
            System.assertEquals(null, emailTask.EA_Region__c, 'Email task should NOT be updated');
            
            // Verify SMS tasks NOT updated
            Task smsTask = [SELECT EA_Region__c FROM Task WHERE Subject LIKE 'SMS:%' LIMIT 1];
            System.assertEquals(null, smsTask.EA_Region__c, 'SMS task should NOT be updated');
        }
    }
    
    @isTest
    static void testTaskWithNoWhatId() {
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(currentUser) {
            Test.startTest();
            Database.executeBatch(new TaskEARegionDataFixBatch(), 200);
            Test.stopTest();
            
            // Verify task with no WhatId NOT updated
            Task noWhatIdTask = [SELECT EA_Region__c FROM Task WHERE Subject = 'Task with no WhatId' LIMIT 1];
            System.assertEquals(null, noWhatIdTask.EA_Region__c, 'Task with no WhatId should NOT be updated');
        }
    }
    
    @isTest
    static void testTaskAlreadyHasRegion() {
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(currentUser) {
            // Update task to already have EA Region
            Task existingTask = [SELECT Id FROM Task WHERE Subject = 'Task for Case' LIMIT 1];
            existingTask.EA_Region__c = 'Western MA';
            update existingTask;
            
            Test.startTest();
            Database.executeBatch(new TaskEARegionDataFixBatch(), 200);
            Test.stopTest();
            
            // Verify task with existing region not overwritten
            Task updatedTask = [SELECT EA_Region__c FROM Task WHERE Id = :existingTask.Id LIMIT 1];
            System.assertEquals('Western MA', updatedTask.EA_Region__c, 'Existing EA Region should not be overwritten');
        }
    }
}