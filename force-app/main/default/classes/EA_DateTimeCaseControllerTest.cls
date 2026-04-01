/*
* Test Class for EA_DateTimeCaseController
* Author : Satyam Tripathi 
* Date   : 18/03/2025
* Description : Test class to verify datetime formatting functionality
*/
@isTest
private class EA_DateTimeCaseControllerTest {
    // Test Setup Method to set data
    @TestSetup
    static void setup() {
         UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        insert testUser;
        // Create test case with datetime values
        System.RunAs(testUser){
            Case testCase = new Case(
            Subject = 'Test Appeal Case',
            Status = 'New',
            EA_Appeal_Scheduled_Hearing_DateTime__c = DateTime.newInstance(2025, 11, 4, 12, 0, 0), // 12:00 PM
            EA_Appeal_Rescheduled_Hearing_Date_Time__c = DateTime.newInstance(2025, 11, 5, 15, 30, 45) // 3:30:45 PM
        );
          insert testCase;
        }

    }
    
    // Test Setup Method1
    static void testFormattedConvertedDateWithRescheduledDateTime() {
         user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        Test.startTest();
        EA_DateTimeCaseController controller = new EA_DateTimeCaseController();
        controller.caseId = testCase.Id;
        
        String formattedDate = controller.getfetchConvertedDate();
        Test.stopTest();
        
        // Verify the format is MM/DD/YYYY H:MM AM/PM
        System.assertNotEquals(null, formattedDate, 'Formatted date should not be null');
        System.assertNotEquals('', formattedDate, 'Formatted date should not be empty');
        System.assert(formattedDate.contains('11/05/2025'), 'Should contain the correct date');
        System.assert(formattedDate.contains('AM') || formattedDate.contains('PM'), 'Should contain AM or PM');
        // Minutes should be shown when non-zero (3:30 PM expected after timezone conversion)
        System.assert(formattedDate.contains('3:30 PM'), 'Should show minutes when non-zero: ' + formattedDate);
        }
    }
    
    // Test Setup Method2
    @isTest
    static void testFormattedConvertedDateWithScheduledDateTime() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        // Remove rescheduled datetime to test scheduled datetime
        testCase.EA_Appeal_Rescheduled_Hearing_Date_Time__c = null;
        update testCase;
        
        Test.startTest();
        EA_DateTimeCaseController controller = new EA_DateTimeCaseController();
        controller.caseId = testCase.Id;
        
        String formattedDate = controller.getfetchConvertedDate();
        Test.stopTest();
        
        // Verify the format is MM/DD/YYYY H:MM AM/PM
        System.assertNotEquals(null, formattedDate, 'Formatted date should not be null');
        System.assertNotEquals('', formattedDate, 'Formatted date should not be empty');
        System.assert(formattedDate.contains('AM') || formattedDate.contains('PM'), 'Should contain AM or PM');
        System.assert(formattedDate.contains('3:00 PM'), 'Should show 3:00 PM after timezone conversion: ' + formattedDate);
        }
    }
    
    // Test Setup Method3
    @isTest
    static void testFormatDateTimeWithNullValue() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Test.startTest();
        EA_DateTimeCaseController controller = new EA_DateTimeCaseController();
        controller.caseId = null;
        
        String formattedDate = controller.getfetchConvertedDate();
        Test.stopTest();
        
        System.assertEquals(null, formattedDate, 'Should return null for null caseId');
        }
    }
    
    // Test Setup Method4
    @isTest
    static void testTimezoneConversionAndFormatting() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        Test.startTest();
        EA_DateTimeCaseController controller = new EA_DateTimeCaseController();
        controller.caseId = testCase.Id;
        
        String formattedDate = controller.getfetchConvertedDate();
        Test.stopTest();
        
        // Verify that timezone conversion occurred and formatting is applied
        System.assertNotEquals(null, formattedDate, 'Formatted date should not be null');
        System.assertNotEquals('', formattedDate, 'Formatted date should not be empty');
        
        // Verify format structure: should match MM/DD/YYYY H:MM AM/PM pattern
        Pattern dateTimePattern = Pattern.compile('\\d{2}/\\d{2}/\\d{4} \\d{1,2}:\\d{2} (AM|PM)');
        System.assert(dateTimePattern.matcher(formattedDate).matches(), 
                     'Formatted date should match MM/DD/YYYY H:MM AM/PM pattern: ' + formattedDate);
        }
    }
}