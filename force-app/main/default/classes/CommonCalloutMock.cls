// Test Moke class for callout
@isTest
global class CommonCalloutMock implements HttpCalloutMock {
    // Setup  method to create records for testing.
    @testSetup
    static void setupData() {
        //added as part of Review Now Fix
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
    }
    // main method
    global static HTTPResponse respond(HTTPRequest request) {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        String responseBody='{"success":true}';/*Avoid hardcoded credentials in request end points. - Added as part of review now fix:Neha*/
        response.setBody(responseBody);/*No Proper Error Handling - Added as part of review now fix:Neha*/
        response.setStatusCode(200);
        
        return response; 
    }
}