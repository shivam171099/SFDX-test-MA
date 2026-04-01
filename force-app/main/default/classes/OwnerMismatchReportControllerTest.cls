@isTest
private class OwnerMismatchReportControllerTest {

    static testMethod void testController() {

        // create a test account
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        // create a test contact
        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, FirstName= 'test', Birthdate=Date.today().addYears(-15), Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
        insert testContact;

        // create a test case with the test contact as the renter contact
        Case testCase = new Case();
        testCase.Renters_Contact__c = testContact.Id;
        testCase.Origin = 'Web';
        testCase.Paid_To__c = 'Landlord';
        testCase.status= 'Draft';
        testCase.city__c = 'Acton';
        insert testCase;

        // create a test case status
        CaseStatus__c testCaseStatus = new CaseStatus__c();
        testCaseStatus.Field_1043__c = '00001234';
        testCaseStatus.Field_2420__c = 'Submitted';
        testCaseStatus.Field_7626__c = 'Test';
        insert testCaseStatus;

        // create a test content version and link it to the test case
        List<ContentVersion> testContentVersions = DataFactoryTest.createContentVersionNLinks(testCase, 1);
        ContentVersion testContentVersion = testContentVersions[0];

        // get an existing user
        User testUser = [SELECT Id FROM User WHERE IsActive = true AND Profile.Name = 'System Administrator' LIMIT 1];

        // set the current user as the test user
        System.runAs(testUser) {

            // create the controller instance
            OwnerMismatchReportController controller = new OwnerMismatchReportController();

            // test that the lstCase variable is not null and does not contain the test case
            System.assertNotEquals(controller.lstCase, null);
            System.assertEquals(controller.lstCase.size(), 0);

            // test the getExport method
            PageReference pageRef = controller.getExport();
            System.assertEquals(pageRef, null);
            System.assertEquals(controller.isExport, true);

        }

    }

}