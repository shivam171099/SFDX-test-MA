/*
------------------------------------------------
* @NAME             :   EA_UnitControllerTest 
* @DESCRIPTION      :   Test class for EA_UnitController
*                       Tests the invocable method that filters units with Annual visits
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   23/03/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
private class EA_UnitControllerTest {
    
    @TestSetup
    static void setupTestData() {
        // Create Location for Building and Units
        Schema.Location testLocation = new Schema.Location(
            Name = 'Test Location',
            Longitude = -71.0589,
            Latitude = 42.3601,
            EA_Street_PO_Box__c = '100 Cambridge Street',
            EA_City__c = 'Boston',
            EA_State__c = 'MA',
            EA_Zip_Code__c = '02114'
        );
        insert testLocation;
        
        // Create Program Account
        Account programAccount = new Account(
            Name = 'Test Program Account'
        );
        insert programAccount;
        
        // Create Provider Account for Visits
        Account testProvider = new Account(
            Name = 'Test Visit Provider'
        );
        insert testProvider;
        
        // Create test Building
        Building__c testBuilding = new Building__c(
            Name = 'Test Building 001',
            EA_Program_Name__c = programAccount.Id,
            Location__c = testLocation.Id
        );
        insert testBuilding;
        
        // Create second building for negative testing
        Building__c testBuilding2 = new Building__c(
            Name = 'Test Building 002',
            EA_Program_Name__c = programAccount.Id,
            Location__c = testLocation.Id
        );
        insert testBuilding2;
        
        // Create test Units under the first Building
        List<Unit__c> testUnits = new List<Unit__c>();
        
        // Unit with Annual visit (not schedule confirmed)
        Unit__c unit1 = new Unit__c(
            Name = 'Unit 101',
            Building__c = testBuilding.Id,
            EA_Program_Name__c = programAccount.Id,
            EA_Bedrooms__c = 2,
            Location__c = testLocation.Id,
            EA_Schedule_Confirmed__c = false
        );
        testUnits.add(unit1);
        
        // Unit with Annual visit (not schedule confirmed)
        Unit__c unit2 = new Unit__c(
            Name = 'Unit 102',
            Building__c = testBuilding.Id,
            EA_Program_Name__c = programAccount.Id,
            EA_Bedrooms__c = 1,
            Location__c = testLocation.Id,
            EA_Schedule_Confirmed__c = false
        );
        testUnits.add(unit2);
        
        // Unit without Annual visit (not schedule confirmed)
        Unit__c unit3 = new Unit__c(
            Name = 'Unit 103',
            Building__c = testBuilding.Id,
            EA_Program_Name__c = programAccount.Id,
            EA_Bedrooms__c = 3,
            Location__c = testLocation.Id,
            EA_Schedule_Confirmed__c = false
        );
        testUnits.add(unit3);
        
        // Unit that is already schedule confirmed (should be excluded)
        Unit__c unit4 = new Unit__c(
            Name = 'Unit 104',
            Building__c = testBuilding.Id,
            EA_Program_Name__c = programAccount.Id,
            EA_Bedrooms__c = 2,
            Location__c = testLocation.Id,
            EA_Schedule_Confirmed__c = true
        );
        testUnits.add(unit4);
        
        // Unit in second building
        Unit__c unit5 = new Unit__c(
            Name = 'Unit 201',
            Building__c = testBuilding2.Id,
            EA_Program_Name__c = programAccount.Id,
            EA_Bedrooms__c = 2,
            Location__c = testLocation.Id,
            EA_Schedule_Confirmed__c = false
        );
        testUnits.add(unit5);
        
        insert testUnits;
        
        // Create Annual visits for unit1 and unit2 (without Unit__c first to bypass validation)
        List<Visit> annualVisits = new List<Visit>();
        
        Visit visit1 = new Visit(
            Inspection_Visit_Type__c = 'Annual',
            Status = 'Planned',
            PlannedVisitStartTime = DateTime.now().addDays(7),
            Provider__c = testProvider.Id,
            PlaceId = testLocation.Id
        );
        annualVisits.add(visit1);
        
        Visit visit2 = new Visit(
            Inspection_Visit_Type__c = 'Annual',
            Status = 'Planned',
            PlannedVisitStartTime = DateTime.now().addDays(14),
            Provider__c = testProvider.Id,
            PlaceId = testLocation.Id
        );
        annualVisits.add(visit2);
        
        // Create a Follow-up visit (should not be included)
        Visit visit3 = new Visit(
            Inspection_Visit_Type__c = 'Follow-up',
            Status = 'Planned',
            PlannedVisitStartTime = DateTime.now().addDays(7),
            Provider__c = testProvider.Id,
            PlaceId = testLocation.Id
        );
        annualVisits.add(visit3);
        
        // Create a Completed Annual visit (should not be included)
        Visit visit4 = new Visit(
            Inspection_Visit_Type__c = 'Annual',
            Status = 'Completed',
            PlannedVisitStartTime = DateTime.now().addDays(-7),
            Provider__c = testProvider.Id,
            PlaceId = testLocation.Id
        );
        annualVisits.add(visit4);
        
        insert annualVisits;
        
        // Update visits with Unit__c (bypasses insert validation)
        annualVisits[0].Unit__c = unit1.Id;
        annualVisits[1].Unit__c = unit2.Id;
        annualVisits[2].Unit__c = unit3.Id;  // Follow-up visit
        annualVisits[3].Unit__c = unit4.Id;  // Completed Annual visit
        update annualVisits;
    }
    
    // ============================================
    // Positive Tests
    // ============================================
    
    @isTest
    static void testGetUnitsWithAnnualVisits() {
        // Get the test building
        Building__c testBuilding = [SELECT Id FROM Building__c WHERE Name = 'Test Building 001' LIMIT 1];
        
        // Create request
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = testBuilding.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        EA_UnitController.UnitWithAnnualVisitsResponse response = responses[0];
        
        System.assertEquals(true, response.hasUnits, 'Should have units with annual visits');
        System.assertEquals(2, response.unitIds.size(), 'Should return 2 units with Annual visits');
        System.assertEquals(2, response.unitNames.size(), 'Should return 2 unit names');
        
        // Verify the correct units are returned (Unit 101 and Unit 102)
        Set<String> expectedUnitNames = new Set<String>{'Unit 101', 'Unit 102'};
        for (String unitName : response.unitNames) {
            System.assert(expectedUnitNames.contains(unitName), 'Unit name should be in expected set: ' + unitName);
        }
    }
    
    @isTest
    static void testGetUnitsWithAnnualVisitsMultipleRequests() {
        // Test with multiple requests (only first is processed per the code logic)
        Building__c testBuilding = [SELECT Id FROM Building__c WHERE Name = 'Test Building 001' LIMIT 1];
        Building__c testBuilding2 = [SELECT Id FROM Building__c WHERE Name = 'Test Building 002' LIMIT 1];
        
        EA_UnitController.UnitWithAnnualVisitsRequest request1 = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request1.buildingId = testBuilding.Id;
        
        EA_UnitController.UnitWithAnnualVisitsRequest request2 = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request2.buildingId = testBuilding2.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request1);
        requests.add(request2);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response - only first request is processed
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(true, responses[0].hasUnits, 'Should have units from first building');
    }
    
    // ============================================
    // Negative Tests
    // ============================================
    
    @isTest
    static void testGetUnitsWithNullRequests() {
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(null);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(false, responses[0].hasUnits, 'Should not have units');
        System.assertEquals(0, responses[0].unitIds.size(), 'Should have empty unit IDs');
    }
    
    @isTest
    static void testGetUnitsWithEmptyRequests() {
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(
            new List<EA_UnitController.UnitWithAnnualVisitsRequest>()
        );
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(false, responses[0].hasUnits, 'Should not have units');
    }
    
    @isTest
    static void testGetUnitsWithBlankBuildingId() {
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = '';
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(false, responses[0].hasUnits, 'Should not have units with blank building ID');
    }
    
    @isTest
    static void testGetUnitsWithNullBuildingId() {
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = null;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(false, responses[0].hasUnits, 'Should not have units with null building ID');
    }
    
    @isTest
    static void testGetUnitsWithBuildingNoUnits() {
        // Create a building with no units
        Account programAccount = [SELECT Id FROM Account WHERE Name = 'Test Program Account' LIMIT 1];
        Schema.Location testLocation = [SELECT Id FROM Location LIMIT 1];
        
        Building__c emptyBuilding = new Building__c(
            Name = 'Empty Building',
            EA_Program_Name__c = programAccount.Id,
            Location__c = testLocation.Id
        );
        insert emptyBuilding;
        
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = emptyBuilding.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(false, responses[0].hasUnits, 'Should not have units for empty building');
        System.assertEquals(0, responses[0].unitIds.size(), 'Should have empty unit IDs');
    }
    
    @isTest
    static void testGetUnitsWithBuildingNoAnnualVisits() {
        // Get building 2 which has a unit but no Annual visits
        Building__c testBuilding2 = [SELECT Id FROM Building__c WHERE Name = 'Test Building 002' LIMIT 1];
        
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = testBuilding2.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(false, responses[0].hasUnits, 'Should not have units with annual visits');
        System.assertEquals(0, responses[0].unitIds.size(), 'Should have empty unit IDs');
    }
    
    @isTest
    static void testGetUnitsExcludesScheduleConfirmed() {
        // Verify that schedule confirmed units are excluded
        Building__c testBuilding = [SELECT Id FROM Building__c WHERE Name = 'Test Building 001' LIMIT 1];
        
        // Get unit 4 which is schedule confirmed
        Unit__c confirmedUnit = [SELECT Id FROM Unit__c WHERE Name = 'Unit 104' LIMIT 1];
        
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = testBuilding.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify that Unit 104 (schedule confirmed) is not in the results
        EA_UnitController.UnitWithAnnualVisitsResponse response = responses[0];
        for (String unitId : response.unitIds) {
            System.assertNotEquals(confirmedUnit.Id, unitId, 'Schedule confirmed unit should not be included');
        }
    }
    
    @isTest
    static void testGetUnitsExcludesNonPlannedVisits() {
        // Verify that units with only Completed visits are excluded
        Building__c testBuilding = [SELECT Id FROM Building__c WHERE Name = 'Test Building 001' LIMIT 1];
        
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = testBuilding.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response - only units with Planned Annual visits should be included
        EA_UnitController.UnitWithAnnualVisitsResponse response = responses[0];
        System.assertEquals(2, response.unitIds.size(), 'Should only include units with Planned Annual visits');
    }
    
    @isTest
    static void testGetUnitsExcludesFollowUpVisits() {
        // Verify that units with only Follow-up visits are excluded
        Building__c testBuilding = [SELECT Id FROM Building__c WHERE Name = 'Test Building 001' LIMIT 1];
        
        // Unit 103 has only a Follow-up visit
        Unit__c followUpUnit = [SELECT Id FROM Unit__c WHERE Name = 'Unit 103' LIMIT 1];
        
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = testBuilding.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify that Unit 103 (only Follow-up visit) is not in the results
        EA_UnitController.UnitWithAnnualVisitsResponse response = responses[0];
        for (String unitId : response.unitIds) {
            System.assertNotEquals(followUpUnit.Id, unitId, 'Unit with only Follow-up visit should not be included');
        }
    }
    
    // ============================================
    // Bulk Tests
    // ============================================
    
    @isTest
    static void testGetUnitsBulkData() {
        // Create bulk data to test limits
        Account programAccount = [SELECT Id FROM Account WHERE Name = 'Test Program Account' LIMIT 1];
        Account testProvider = [SELECT Id FROM Account WHERE Name = 'Test Visit Provider' LIMIT 1];
        Schema.Location testLocation = [SELECT Id FROM Location LIMIT 1];
        
        // Create a new building for bulk test
        Building__c bulkBuilding = new Building__c(
            Name = 'Bulk Test Building',
            EA_Program_Name__c = programAccount.Id,
            Location__c = testLocation.Id
        );
        insert bulkBuilding;
        
        // Create 50 units
        List<Unit__c> bulkUnits = new List<Unit__c>();
        for (Integer i = 0; i < 50; i++) {
            Unit__c unit = new Unit__c(
                Name = 'Bulk Unit ' + i,
                Building__c = bulkBuilding.Id,
                EA_Program_Name__c = programAccount.Id,
                EA_Bedrooms__c = 2,
                Location__c = testLocation.Id,
                EA_Schedule_Confirmed__c = false
            );
            bulkUnits.add(unit);
        }
        insert bulkUnits;
        
        // Create Annual visits for all units (without Unit__c first)
        List<Visit> bulkVisits = new List<Visit>();
        for (Integer i = 0; i < 50; i++) {
            Visit v = new Visit(
                Inspection_Visit_Type__c = 'Annual',
                Status = 'Planned',
                PlannedVisitStartTime = DateTime.now().addDays(7 + i),
                Provider__c = testProvider.Id,
                PlaceId = testLocation.Id
            );
            bulkVisits.add(v);
        }
        insert bulkVisits;
        
        // Update visits with Unit__c
        for (Integer i = 0; i < bulkVisits.size(); i++) {
            bulkVisits[i].Unit__c = bulkUnits[i].Id;
        }
        update bulkVisits;
        
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = bulkBuilding.Id;
        
        List<EA_UnitController.UnitWithAnnualVisitsRequest> requests = new List<EA_UnitController.UnitWithAnnualVisitsRequest>();
        requests.add(request);
        
        Test.startTest();
        List<EA_UnitController.UnitWithAnnualVisitsResponse> responses = EA_UnitController.getUnitsWithAnnualVisits(requests);
        Test.stopTest();
        
        // Verify response
        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals(true, responses[0].hasUnits, 'Should have units');
        System.assertEquals(50, responses[0].unitIds.size(), 'Should return all 50 units');
        System.assertEquals(50, responses[0].unitNames.size(), 'Should return all 50 unit names');
    }
    
    // ============================================
    // Inner Class Tests
    // ============================================
    
    @isTest
    static void testRequestClassInstantiation() {
        // Test that the request class can be instantiated
        EA_UnitController.UnitWithAnnualVisitsRequest request = new EA_UnitController.UnitWithAnnualVisitsRequest();
        request.buildingId = 'testId';
        
        System.assertEquals('testId', request.buildingId, 'Building ID should be set');
    }
    
    @isTest
    static void testResponseClassInstantiation() {
        // Test that the response class can be instantiated
        EA_UnitController.UnitWithAnnualVisitsResponse response = new EA_UnitController.UnitWithAnnualVisitsResponse();
        response.unitIds = new List<String>{'id1', 'id2'};
        response.unitNames = new List<String>{'Unit 1', 'Unit 2'};
        response.hasUnits = true;
        
        System.assertEquals(2, response.unitIds.size(), 'Unit IDs should be set');
        System.assertEquals(2, response.unitNames.size(), 'Unit names should be set');
        System.assertEquals(true, response.hasUnits, 'Has units should be true');
    }
}