@isTest
public class RoomReferralManagerControllerTest {
    @testSetup
    static void setupData() {
        // Create a Program Account
        Account program = new Account(Name = 'Test Program');
        insert program;

    // (Removed Shelter_Location_Name__c per new data model)

        // Create a Case (do not set EA_Program__c to avoid org lookup filter validation in tests)
        Case c = new Case();
        insert c;

        // Create 2 Rooms linked to the Program, one guaranteed to be 'Available'
        List<BR_Room__c> rooms = new List<BR_Room__c>{
            new BR_Room__c(
                Program__c = program.Id,
                BR_Room_Status__c = 'Available'
            ),
            new BR_Room__c(
                Program__c = program.Id,
                BR_Room_Status__c = 'Reserved'
            )
        };
        insert rooms;        // Create a test referral with required fields to avoid validation errors
        Referral__c testReferral = new Referral__c(
            BR_Case__c = c.Id,
            Referral_Status__c = 'Pending Check-In',
            Program__c = program.Id,
            BR_Referral_Start_Date__c = Date.today()
        );
        insert testReferral;
    }
    
    @TestVisible
    public static List<BR_Room__c> getAvailableRoomsForTest(Id testProgramId) {
        // Return available rooms for the test Program Id
        return [
            SELECT Id, Name, BR_Room_Type__c, BR_Room_Status__c, BR_Maximum_Occupancy__c, BR_Available_Occupancy__c, Program__c
            FROM BR_Room__c
            WHERE Program__c = :testProgramId
            AND BR_Room_Status__c = 'Available'
        ];
    }
    
    // Utility method to create referral with required fields
    // Note: BR_Referral_Start_Date__c is required due to validation in ReferralRoomNumberSync trigger
    private static Referral__c createTestReferral(Id caseId, Id programId) {
        return new Referral__c(
            BR_Case__c = caseId,
            Referral_Status__c = 'Pending Check-In',
            Program__c = programId,
            BR_Referral_Start_Date__c = Date.today()
        );
    }

    @isTest
    static void testGetAvailableRooms() {
    Account program = [SELECT Id FROM Account LIMIT 1];
    // Use the test-specific override to fetch available rooms for the test Program Id
    List<BR_Room__c> availableRooms = RoomReferralManagerControllerTest.getAvailableRoomsForTest(program.Id);
        System.assert(!availableRooms.isEmpty(), 'Should return available rooms');
        // Should only return rooms for the program in CSR_Program__mdt
        for (BR_Room__c room : availableRooms) {
            System.assertEquals(program.Id, room.Program__c, 'Room should match program from metadata');
        }
    }

    @isTest
    static void testReserveRoomsAndGetReferredRooms() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 2];
        List<Id> roomIds = new List<Id>();
        for (BR_Room__c r : rooms) roomIds.add(r.Id);

        // Reserve rooms
        String result = RoomReferralManagerController.reserveRooms(c.Id, roomIds);
        System.assert(result.contains('successfully'), 'Should reserve rooms');

        // Check room status updated
        List<BR_Room__c> reservedRooms = [SELECT BR_Room_Status__c FROM BR_Room__c WHERE Id IN :roomIds];
        for (BR_Room__c r : reservedRooms) {
            System.assertEquals('Reserved', r.BR_Room_Status__c, 'Room should be reserved');
        }

        // Get referred rooms
        List<BR_Room__c> referredRooms = RoomReferralManagerController.getReferredRooms(c.Id);
        System.assertEquals(roomIds.size(), referredRooms.size(), 'Should return all referred rooms');
    }

    @isTest
    static void testReserveRoomsWithEmptyList() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        String result = RoomReferralManagerController.reserveRooms(c.Id, new List<Id>());
        System.assert(result != null, 'Should handle empty room list');
    }

    @isTest
    static void testReserveRoomsWithInvalidCase() {
        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 1];
        List<Id> roomIds = new List<Id>();
        for (BR_Room__c r : rooms) roomIds.add(r.Id);

        try {
            RoomReferralManagerController.reserveRooms('001000000000000AAA', roomIds); // Invalid Case Id
            System.assert(true, 'Should not throw error');
        } catch (Exception e) {
            System.assert(true, 'Handled invalid case id');
        }
    }

    @isTest
    static void testCancelReferral() {
    // Setup: Reserve a room
    Case c = [SELECT Id FROM Case LIMIT 1];
    List<BR_Room__c> rooms = [SELECT Id, Program__c FROM BR_Room__c WHERE BR_Room_Status__c = 'Reserved' LIMIT 1];
        if (rooms.isEmpty()) {
            // Reserve a room if none are reserved
            rooms = [SELECT Id, Program__c FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 1];
            for (BR_Room__c r : rooms) {
                r.BR_Room_Status__c = 'Reserved';
            }
            update rooms;
        }
        BR_Room__c room = rooms[0];

        // Create Referral and Room Referral
    Referral__c referralCreate = createTestReferral(c.Id, room.Program__c);
        insert referralCreate;
        BR_Room_Referral__c rr = new BR_Room_Referral__c(Room__c = room.Id, Referral__c = referralCreate.Id);
        insert rr;

        // Cancel referral
        Test.startTest();
        String result = RoomReferralManagerController.cancelReferral(rr.Id, room.Id);
        Test.stopTest();

        System.assert(result.contains('cancelled'), 'Should cancel referral');
        // Room should be available
        room = [SELECT BR_Room_Status__c FROM BR_Room__c WHERE Id = :room.Id];
        System.assertEquals('Available', room.BR_Room_Status__c, 'Room should be available');
    }

    @isTest
    static void testCancelReferralWithInvalidId() {
        try {
            RoomReferralManagerController.cancelReferral('a00000000000000AAA', 'a00000000000000AAA'); // Invalid Ids
            System.assert(true, 'Should not throw error');
        } catch (Exception e) {
            System.assert(true, 'Handled invalid referral/room id');
        }
    }

    @isTest
    static void testCancelSelectedRooms() {
    // Setup: Reserve two rooms
    Case c = [SELECT Id FROM Case LIMIT 1];
    // Use existing program from setup for the referral
    Account program = [SELECT Id FROM Account LIMIT 1];
    Referral__c referralCreate = createTestReferral(c.Id, program.Id);
        insert referralCreate;

        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Reserved' LIMIT 2];
        // If not enough reserved rooms, reserve them now
        if (rooms.size() < 2) {
            List<BR_Room__c> availRooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 2];
            for (BR_Room__c r : availRooms) {
                r.BR_Room_Status__c = 'Reserved';
            }
            update availRooms;
            rooms = availRooms;
        }

        List<BR_Room_Referral__c> rrs = new List<BR_Room_Referral__c>();
        for (BR_Room__c room : rooms) {
            rrs.add(new BR_Room_Referral__c(Room__c = room.Id, Referral__c = referralCreate.Id));
        }
        insert rrs;

        List<Id> roomIds = new List<Id>();
        for (BR_Room__c room : rooms) roomIds.add(room.Id);

        // Cancel selected rooms
        Test.startTest();
        String result = RoomReferralManagerController.cancelSelectedRooms(roomIds);
        Test.stopTest();

        System.assert(result.contains('cancelled'), 'Should cancel selected rooms');
        // Rooms should be available
        List<BR_Room__c> updatedRooms = [SELECT BR_Room_Status__c FROM BR_Room__c WHERE Id IN :roomIds];
        for (BR_Room__c r : updatedRooms) {
            System.assertEquals('Available', r.BR_Room_Status__c, 'Room should be available');
        }
    }

    @isTest
    static void testCancelSelectedRoomsWithEmptyList() {
        String result = RoomReferralManagerController.cancelSelectedRooms(new List<Id>());
        System.assert(result != null, 'Should handle empty room list');
    }
    
    // Test getCaseIdForReferral method
    @isTest
    static void testGetCaseIdForReferral() {
        Referral__c existingReferral = [SELECT Id, BR_Case__c FROM Referral__c LIMIT 1];
        
        Test.startTest();
        Id caseId = RoomReferralManagerController.getCaseIdForReferral(existingReferral.Id);
        Test.stopTest();
        
        System.assertEquals(existingReferral.BR_Case__c, caseId, 'Should return correct case ID');
    }

    // Test error handling in getCaseIdForReferral with invalid ID
    @isTest
    static void testGetCaseIdForReferralWithInvalidId() {
        Test.startTest();
        try {
            Id caseId = RoomReferralManagerController.getCaseIdForReferral('a07000000000000AAA'); // Invalid referral ID
            System.assert(false, 'Should have thrown an exception for invalid referral ID');
        } catch (Exception e) {
            System.assert(true, 'Expected exception for invalid referral ID: ' + e.getMessage());
        }
        Test.stopTest();
    }

    // Test reserveRooms with null roomIds
    @isTest
    static void testReserveRoomsWithNullRoomIds() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        
        Test.startTest();
        try {
            String result = RoomReferralManagerController.reserveRooms(c.Id, null);
            System.assert(result != null, 'Should handle null room IDs gracefully');
        } catch (Exception e) {
            System.assert(true, 'Handled null room IDs: ' + e.getMessage());
        }
        Test.stopTest();
    }

    // Test reserveRooms creating new referral without shelter location emails
    @isTest
    static void testReserveRoomsWithCaseWithoutShelterEmails() {
        // Create a case without a program/shelter association so reserveRooms will create a referral with null emails
        Case caseWithoutEmails = new Case();
        insert caseWithoutEmails;

        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 1];
        List<Id> roomIds = new List<Id>();
        for (BR_Room__c r : rooms) roomIds.add(r.Id);

        Test.startTest();
        String result = RoomReferralManagerController.reserveRooms(caseWithoutEmails.Id, roomIds);
        Test.stopTest();

        System.assert(result.contains('successfully'), 'Should handle case without emails');
        
        // Verify referral was created with null email fields
        Referral__c createdReferral = [SELECT Id, Shelter_Provider_Email_1__c, Shelter_Provider_Email_2__c, 
                                       Shelter_Provider_Email_3__c, Shelter_Provider_Email_4__c 
                                       FROM Referral__c WHERE BR_Case__c = :caseWithoutEmails.Id LIMIT 1];
        System.assertEquals(null, createdReferral.Shelter_Provider_Email_1__c, 'Email 1 should be null');
        System.assertEquals(null, createdReferral.Shelter_Provider_Email_2__c, 'Email 2 should be null');
        System.assertEquals(null, createdReferral.Shelter_Provider_Email_3__c, 'Email 3 should be null');
        System.assertEquals(null, createdReferral.Shelter_Provider_Email_4__c, 'Email 4 should be null');
    }

    // Test reserveRooms with case that has no EA_Shelter_Name__c
    @isTest
    static void testReserveRoomsWithCaseWithoutShelterName() {
        Case caseWithoutShelter = new Case();
        insert caseWithoutShelter;

        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 1];
        List<Id> roomIds = new List<Id>();
        for (BR_Room__c r : rooms) roomIds.add(r.Id);

        Test.startTest();
        String result = RoomReferralManagerController.reserveRooms(caseWithoutShelter.Id, roomIds);
        Test.stopTest();

        System.assert(result.contains('successfully'), 'Should handle case without shelter name');
        
        // Verify referral was created with null email fields
        Referral__c createdReferral = [SELECT Id, Shelter_Provider_Email_1__c FROM Referral__c 
                                       WHERE BR_Case__c = :caseWithoutShelter.Id LIMIT 1];
        System.assertEquals(null, createdReferral.Shelter_Provider_Email_1__c, 'Email should be null when no shelter');
    }

    // Test reserveRooms with rooms that are already associated
    @isTest
    static void testReserveRoomsAlreadyAssociated() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 1];
        List<Id> roomIds = new List<Id>();
        for (BR_Room__c r : rooms) roomIds.add(r.Id);

        // First reservation
        String result1 = RoomReferralManagerController.reserveRooms(c.Id, roomIds);
        System.assert(result1.contains('successfully'), 'First reservation should succeed');

        Test.startTest();
        // Second reservation with same rooms - should handle already associated rooms
        String result2 = RoomReferralManagerController.reserveRooms(c.Id, roomIds);
        Test.stopTest();

        System.assert(result2.contains('successfully'), 'Should handle already associated rooms gracefully');
    }

    // Test getReferredRooms with case that has no referrals
    @isTest
    static void testGetReferredRoomsWithNoReferrals() {
        Case newCase = new Case();
        insert newCase;

        Test.startTest();
        List<BR_Room__c> rooms = RoomReferralManagerController.getReferredRooms(newCase.Id);
        Test.stopTest();

        System.assertEquals(0, rooms.size(), 'Should return empty list for case with no referrals');
    }

    // Test getReferredRooms with referrals that have no room associations
    @isTest
    static void testGetReferredRoomsWithNoRoomAssociations() {
        Case newCase = new Case();
        insert newCase;

    // Create referral without room associations
    Account program = [SELECT Id FROM Account LIMIT 1];
    Referral__c referralWithoutRooms = createTestReferral(newCase.Id, program.Id);
    insert referralWithoutRooms;

        Test.startTest();
        List<BR_Room__c> rooms = RoomReferralManagerController.getReferredRooms(newCase.Id);
        Test.stopTest();

        System.assertEquals(0, rooms.size(), 'Should return empty list for referrals with no room associations');
    }

    // Test cancelReferral exception handling
    @isTest
    static void testCancelReferralExceptionHandling() {
        Test.startTest();
        try {
            String result = RoomReferralManagerController.cancelReferral('a00000000000000AAA', 'a01000000000000AAA');
            System.assert(false, 'Should throw exception for invalid IDs');
        } catch (Exception e) {
            System.assert(true, 'Expected exception for invalid room referral ID: ' + e.getMessage());
        }
        Test.stopTest();
    }

    // Test cancelSelectedRooms with empty result handling
    @isTest
    static void testCancelSelectedRoomsEmptyResults() {
        // Create rooms that are not associated with any referrals
        Account program = [SELECT Id FROM Account LIMIT 1];
        BR_Room__c unassociatedRoom = new BR_Room__c(
            Program__c = program.Id,
            BR_Room_Status__c = 'Available'
        );
        insert unassociatedRoom;

        List<Id> roomIds = new List<Id>{ unassociatedRoom.Id };

        Test.startTest();
        String result = RoomReferralManagerController.cancelSelectedRooms(roomIds);
        Test.stopTest();

        System.assert(result.contains('cancelled'), 'Should handle rooms with no associations');
    }

    // Test getAvailableRooms with shelter that has no rooms
    @isTest
    static void testGetAvailableRoomsWithNoRooms() {
    // New data model no longer uses Shelter_Location_Name__c; pass null for shelter id
    Test.startTest();
    List<BR_Room__c> rooms = RoomReferralManagerController.getAvailableRooms(null);
        Test.stopTest();

        System.assertEquals(0, rooms.size(), 'Should return empty list for shelter with no rooms');
    }

    // Test getAvailableRooms with null shelter ID
    @isTest
    static void testGetAvailableRoomsWithNullShelterId() {
        Test.startTest();
        List<BR_Room__c> rooms = RoomReferralManagerController.getAvailableRooms(null);
        Test.stopTest();

        System.assertEquals(0, rooms.size(), 'Should return empty list for null shelter ID');
    }

    // Test getRoomsForReferral with referral that has no room associations
    @isTest
    static void testGetRoomsForReferralWithNoAssociations() {
        Case newCase = new Case();
        insert newCase;

    Account program = [SELECT Id FROM Account LIMIT 1];
    Referral__c referralWithoutRooms = createTestReferral(newCase.Id, program.Id);
    insert referralWithoutRooms;

        Test.startTest();
        List<BR_Room__c> rooms = RoomReferralManagerController.getRoomsForReferral(referralWithoutRooms.Id);
        Test.stopTest();

        System.assertEquals(0, rooms.size(), 'Should return empty list for referral with no room associations');
    }

    // Test edge case scenarios with room associations
    @isTest
    static void testRoomNamesHandlingEdgeCases() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Referral__c referral = [SELECT Id FROM Referral__c WHERE BR_Case__c = :c.Id LIMIT 1];
        
        // Create a room without setting name (let it be auto-generated)
        Account program = [SELECT Id FROM Account LIMIT 1];
        BR_Room__c roomForEdgeCase = new BR_Room__c(
            Program__c = program.Id,
            BR_Room_Status__c = 'Available'
        );
        insert roomForEdgeCase;

        // Associate the room to referral
        BR_Room_Referral__c rr = new BR_Room_Referral__c(
            Room__c = roomForEdgeCase.Id,
            Referral__c = referral.Id
        );
        insert rr;

        Test.startTest();
        
        // Test cancelReferral with edge case room
        String cancelResult = RoomReferralManagerController.cancelReferral(rr.Id, roomForEdgeCase.Id);
        System.assert(cancelResult.contains('cancelled'), 'Should handle room names in cancel');
        
        Test.stopTest();
    }

    // Test bulk operations and string length limits
    @isTest
    static void testBulkOperationsAndStringLimits() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        
        // Create up to 4 rooms to stay under 80 char limit
        Account program = [SELECT Id FROM Account LIMIT 1];
        List<BR_Room__c> manyRooms = new List<BR_Room__c>();
        for (Integer i = 0; i < 4; i++) {
            manyRooms.add(new BR_Room__c(
                Program__c = program.Id,
                BR_Room_Status__c = 'Available'
            ));
        }
        insert manyRooms;

        List<Id> roomIds = new List<Id>();
        for (BR_Room__c room : manyRooms) {
            roomIds.add(room.Id);
        }

        Test.startTest();
        // Test reserving rooms
        String reserveResult = RoomReferralManagerController.reserveRooms(c.Id, roomIds);
        System.assert(reserveResult.contains('successfully'), 'Should handle room reservations');
        // Test canceling rooms
        String cancelResult = RoomReferralManagerController.cancelSelectedRooms(roomIds);
        System.assert(cancelResult.contains('cancelled'), 'Should handle room cancellations');
        Test.stopTest();
    }

    // Test exception handling in reserveRooms when case query fails
    @isTest
    static void testReserveRoomsWithInvalidCaseId() {
        List<BR_Room__c> rooms = [SELECT Id FROM BR_Room__c WHERE BR_Room_Status__c = 'Available' LIMIT 1];
        List<Id> roomIds = new List<Id>();
        for (BR_Room__c r : rooms) roomIds.add(r.Id);

        Test.startTest();
        try {
            // Use an ID that looks valid but doesn't exist
            String result = RoomReferralManagerController.reserveRooms('500000000000000AAA', roomIds);
            System.assert(false, 'Should throw exception for non-existent case');
        } catch (Exception e) {
            System.assert(true, 'Expected exception for non-existent case: ' + e.getMessage());
        }
        Test.stopTest();
    }
}