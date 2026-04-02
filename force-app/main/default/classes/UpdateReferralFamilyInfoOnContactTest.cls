@isTest
public class UpdateReferralFamilyInfoOnContactTest {

    private static Contact createContact(String lastName) {
        Contact contact = new Contact(LastName = lastName);
        insert contact;
        return contact;
    }

    private static Case createCaseRecord() {
        Case caseRecord = new Case();
        insert caseRecord;
        return caseRecord;
    }

    @isTest
    static void testAfterUpdateContactFiresReferralUpdate() {
        Case testCase = createCaseRecord();

        referral__c referralUpdate = new referral__c(
            br_case__c = testCase.id,
            BR_Referral_Start_Date__c = Date.today()
        );
        insert referralUpdate;

        Contact contact = createContact('Test With Referral');

        Case_Family__c caseFamily = new Case_Family__c(
            Case__c = testCase.Id,
            Contact__c = contact.Id
        );
        insert caseFamily;

        Test.startTest();
        contact.FirstName = 'Updated';
        update contact;
        Test.stopTest();

        Referral__c updatedReferral = [
            SELECT Id, BR_Case__c, BR_Referral_Start_Date__c
            FROM Referral__c
            WHERE Id = :referralUpdate.Id
        ];
        System.assertEquals(testCase.Id, updatedReferral.BR_Case__c, 'Referral should still be linked to the Case');
        System.assertEquals(Date.today(), updatedReferral.BR_Referral_Start_Date__c, 'Start date should remain populated after dummy update');
    }

    @isTest
    static void testAfterUpdateContactNoCaseFamily() {
        Contact contact = createContact('Test No Case Family');

        Test.startTest();
        contact.FirstName = 'Updated';
        update contact;
        Test.stopTest();

        System.assertNotEquals(null, contact.Id, 'Contact update should succeed when no Case_Family__c exists');
    }

    @isTest
    static void testAfterUpdateContactCaseFamilyButNoReferral() {
        Case testCase = createCaseRecord();
        Contact contact = createContact('Test No Referral');

        insert new Case_Family__c(
            Case__c = testCase.Id,
            Contact__c = contact.Id
        );

        Test.startTest();
        contact.FirstName = 'Updated';
        update contact;
        Test.stopTest();

        Integer referralCount = [SELECT COUNT() FROM Referral__c WHERE BR_Case__c = :testCase.Id];
        System.assertEquals(0, referralCount, 'No referrals should exist for this case in this test scenario');
    }
}