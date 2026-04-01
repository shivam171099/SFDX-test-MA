@IsTest
/*Class to test LandlordAnonoymousDocumentUpload*/
private class LandlordAnonoymousDocumentUploadTest {
    // Test Setup Method Added : Mahesh
    @testSetup
    static void setupData() {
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
    }
    @IsTest
    /*Method to validate invokeMethod*/
    static void testInvokeMethod() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        options.put('guestcaseId', 'caseId'); 
        // Invoke the method
        LandlordAnonoymousDocumentUpload result = new LandlordAnonoymousDocumentUpload();
        result.invokeMethod('getLandlordAnonoymousDocumentUpload', input, output, options);
        }
    }
    
    @IsTest
    /*Method to validate getLandlordAnonoymousDocumentUploadApex */
    static void testGetLandlordAnonoymousDocumentUploadApex() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        options.put('guestcaseId', 'caseId'); 
        // Call the method directly
        Test.startTest();
        LandlordAnonoymousDocumentUpload.getLandlordAnonoymousDocumentUploadApex(input, output, options);
        Test.stopTest();
        }
    }
}