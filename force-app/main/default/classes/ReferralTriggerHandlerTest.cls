@isTest
public class ReferralTriggerHandlerTest {
    @isTest
    static void testIsExecutingFlag() {
        // By default, isExecuting should be false
        System.assertEquals(false, ReferralTriggerHandler.isExecuting, 'isExecuting should be false by default');

        // Set to true and check
        ReferralTriggerHandler.isExecuting = true;
        System.assertEquals(true, ReferralTriggerHandler.isExecuting, 'isExecuting should be true after setting');

        // Reset to false and check
        ReferralTriggerHandler.isExecuting = false;
        System.assertEquals(false, ReferralTriggerHandler.isExecuting, 'isExecuting should be false after resetting');
    }

    @isTest
    static void testSendReferralCreatedEmail_AllEmails() {
        // Create test case and referral
        Case c = new Case(); insert c;
        Referral__c ref = new Referral__c(
            BR_Case__c = c.Id,
            Shelter_Provider_Email_1__c = 'test1@example.com',
            Shelter_Provider_Email_2__c = 'test2@example.com',
            Shelter_Provider_Email_3__c = 'test3@example.com',
            Shelter_Provider_Email_4__c = 'test4@example.com'
        );
        List<Referral__c> referrals = new List<Referral__c>{ref};
        // Create dummy template
        EmailTemplate template = new EmailTemplate(Name='Dummy', DeveloperName='Your_Template_API_Name');
        insert template;
        Test.startTest();
        ReferralTriggerHandler.sendReferralCreatedEmail(referrals);
        Test.stopTest();
    }

    @isTest
    static void testSendReferralCreatedEmail_SomeEmailsNull() {
        Case c = new Case(); insert c;
        Referral__c ref = new Referral__c(
            BR_Case__c = c.Id,
            Shelter_Provider_Email_1__c = 'test1@example.com',
            Shelter_Provider_Email_2__c = null,
            Shelter_Provider_Email_3__c = null,
            Shelter_Provider_Email_4__c = 'test4@example.com'
        );
        List<Referral__c> referrals = new List<Referral__c>{ref};
        EmailTemplate template = new EmailTemplate(Name='Dummy', DeveloperName='Your_Template_API_Name');
        insert template;
        Test.startTest();
        ReferralTriggerHandler.sendReferralCreatedEmail(referrals);
        Test.stopTest();
    }

    @isTest
    static void testSendReferralCreatedEmail_NoEmails() {
        Case c = new Case(); insert c;
        Referral__c ref = new Referral__c(BR_Case__c = c.Id);
        List<Referral__c> referrals = new List<Referral__c>{ref};
        EmailTemplate template = new EmailTemplate(Name='Dummy', DeveloperName='Your_Template_API_Name');
        insert template;
        Test.startTest();
        ReferralTriggerHandler.sendReferralCreatedEmail(referrals);
        Test.stopTest();
    }

    @isTest
    static void testSendReferralCreatedEmail_NoCase() {
        Referral__c ref = new Referral__c(
            Shelter_Provider_Email_1__c = 'test1@example.com'
        );
        List<Referral__c> referrals = new List<Referral__c>{ref};
        EmailTemplate template = new EmailTemplate(Name='Dummy', DeveloperName='Your_Template_API_Name');
        insert template;
        Test.startTest();
        ReferralTriggerHandler.sendReferralCreatedEmail(referrals);
        Test.stopTest();
    }

    @isTest
    static void testSendReferralCreatedEmail_EmptyList() {
        List<Referral__c> referrals = new List<Referral__c>();
        EmailTemplate template = new EmailTemplate(Name='Dummy', DeveloperName='Your_Template_API_Name');
        insert template;
        Test.startTest();
        ReferralTriggerHandler.sendReferralCreatedEmail(referrals);
        Test.stopTest();
    }
}