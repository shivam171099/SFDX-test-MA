@isTest
public class BRRoomReferralTriggerHandlerTest {
    @isTest
    static void testUpdateReferralRoomNames() {
        // Create a test Referral
        Referral__c referral = new Referral__c(
            Name = 'Test Referral',
            BR_Referral_Start_Date__c = Date.today() // Add this line
        );
        insert referral;

        // Create two test Rooms (do not set Name if it's auto-number)
        BR_Room__c room1 = new BR_Room__c();
        BR_Room__c room2 = new BR_Room__c();
        insert new List<BR_Room__c>{room1, room2};

        // Query room names
        List<BR_Room__c> rooms = [SELECT Id, Name FROM BR_Room__c WHERE Id IN :new List<Id>{room1.Id, room2.Id}];
        String room1Name = rooms[0].Name;
        String room2Name = rooms[1].Name;

        // Create two BR_Room_Referral__c records linking the rooms to the referral
        BR_Room_Referral__c rr1 = new BR_Room_Referral__c(Room__c = room1.Id, Referral__c = referral.Id);
        BR_Room_Referral__c rr2 = new BR_Room_Referral__c(Room__c = room2.Id, Referral__c = referral.Id);
        insert new List<BR_Room_Referral__c>{rr1, rr2};

        // Call the handler
        BRRoomReferralTriggerHandler.updateReferralRoomNames(new Set<Id>{referral.Id});

        // Query the updated Referral
        Referral__c updatedReferral = [SELECT Id, Room_Associated_to_this_Referral_two__c FROM Referral__c WHERE Id = :referral.Id];

        // Assert that both room names are present (order may vary)
        System.assertNotEquals(null, updatedReferral.Room_Associated_to_this_Referral_two__c, 'Room names should be populated');
        System.assert(updatedReferral.Room_Associated_to_this_Referral_two__c.contains(room1Name), 'Should contain Room 1');
        System.assert(updatedReferral.Room_Associated_to_this_Referral_two__c.contains(room2Name), 'Should contain Room 2');
    }
}