@isTest
public class BR_Room_ReferralTriggerTest {
    @testSetup
    static void setupData() {
        // Create a Program (Account) and Case — associate with Program instead of deleted shelter field
        Account program = new Account(Name = 'Test Program');
        insert program;

        // Create a Case (do not set EA_Program__c to avoid lookup filter validation in org)
        Case newCase = new Case();
        insert newCase;

        // Create a Referral
        referral__c newReferral = new referral__c(
            BR_Case__c = newCase.Id,
            Referral_Status__c = 'Pending Check-In',
            BR_Referral_Start_Date__c = Date.today() // Add this line
        );
        insert newReferral;

        // Create a Room (associate to Program instead of Shelter provider lookup)
        BR_Room__c newRoom = new BR_Room__c(
            Program__c = program.Id,
            BR_Room_Status__c = 'Reserved'
        );
        insert newRoom;
    }

    @isTest
    static void testInsertUpdateDeleteUndelete() {
        // Get test data
        referral__c referralRec = [SELECT Id FROM referral__c LIMIT 1];
        BR_Room__c roomRec = [SELECT Id FROM BR_Room__c LIMIT 1];

        // Insert
        BR_Room_Referral__c roomReferral = new BR_Room_Referral__c(
            Room__c = roomRec.Id,
            Referral__c = referralRec.Id
        );
        insert roomReferral;

        // Dummy update (if you have another updateable field, use it here)
        // If not, just re-update the record to trigger after update logic
        update roomReferral;

        // Delete
        delete roomReferral;

        // Undelete
        undelete roomReferral;

        // Assert the record is back
        BR_Room_Referral__c roomReferralRestored = [SELECT Id, Referral__c FROM BR_Room_Referral__c WHERE Id = :roomReferral.Id];
        System.assertEquals(referralRec.Id, roomReferralRestored.Referral__c, 'Referral__c should match after undelete');
    }
}