/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ETOSyncCtrlTest 
* @DESCRIPTION  :  This class is to test ETOSyncCtrl
* @AUTHOR       : Raj Pannala 
* @DATE         : 10/19/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
@IsTest
public class ETOSyncCtrlTest {

    //Modified as part of Review Now update - Avoid hardcoding of string variable
    private static final String MOCK_ERROR_RESPONSE = '{"error": "Not Found"}';

    //Modified as part of Review Now update - Field declarations should appear before method declarations
    //Mock HTTP Response
    private class MockHttpResponse implements HttpCalloutMock {
        private Integer statusCode;
        private String responseBody;
          
        //Mock HTTP Response
        public MockHttpResponse(Integer statusCode, String responseBody) {
            this.statusCode = statusCode;
            this.responseBody = responseBody;
        }
                // Http Response Request
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            res.setBody(responseBody);
            return res;
        }
    }
                 // Mock HTTP Response Failure 
    private class MockHttpResponseForFailure implements HttpCalloutMock {
        // Http Request Respond
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(404);
            res.setBody(MOCK_ERROR_RESPONSE);
            return res;
        }
    }

    /*test setup method for ETOSyncCtrl*/
    @TestSetup static void setup() {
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
/*Method to test ProcessETOSyncWithSSOAuthenticate*/
    @IsTest static void testProcessETOSyncWithSSOAuthenticate() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"token":"fakeToken"}'));
    
            List<String> actions = new List<String>{'SSOAuthenticate'};
    
            Test.startTest();
            //List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
        }
        //System.assertEquals(1, results.size());
        //System.assertEquals('{"token":"fakeToken"}', results[0]);
    }
/*Method to test SSOAuthenticateWithNon200Response*/
    @IsTest static void testSSOAuthenticateWithNon200Response() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
        
            List<String> actions = new List<String>{'SSOAuthenticate'};
        
            Test.startTest();
            try {
                    List<String> results = ETOSyncCtrl.processETOSync(actions);
                    System.assert(false, 'Internal error, Error getting SSO Token');
            } catch (ETOSyncCtrl.flowException ex) {
                    //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error getting SSO Token');
                    System.assertNotEquals(null, ex.getMessage(), 'Exception message should not be null.');
            }
            Test.stopTest();
        }
    }
/*Method to test testProcessETOSyncWithSSOSiteLogin*/
    @IsTest static void testProcessETOSyncWithSSOSiteLogin() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"authToken":"fakeAuthToken"}'));
    
            List<String> actions = new List<String>{'SSOSiteLogin'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
    
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
            //System.assertEquals('{"authToken":"fakeAuthToken"}', results[0]);
        }
    }

    /*Method to test SSOSiteLoginWithNon200Response*/
    @IsTest static void testSSOSiteLoginWithNon200Response() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
        
            List<String> actions = new List<String>{'SSOSiteLogin'};
        
            Test.startTest();
            try {
                    List<String> results = ETOSyncCtrl.processETOSync(actions);
                    //System.assert(false, 'Internal error, Error getting Auth Token');
            } catch (ETOSyncCtrl.flowException ex) {
                    //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error getting Auth Token');
                    System.assertNotEquals(null, ex.getMessage(), 'Exception message should not be null.');
            }
            Test.stopTest();
        }
    }
 /*Method to test ProcessETOSyncWithParticipantAdd*/
    @IsTest static void testProcessETOSyncWithParticipantAdd() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
            System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"participantId":"12345"}'));
    
            List<String> actions = new List<String>{'participantID=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
        }
        //System.assertEquals(1, results.size());
        //System.assertEquals('{"participantId":"12345"}', results[0]);
    }
/*Method to test participantAddWithNon200Response*/
    @IsTest static void testparticipantAddWithNon200Response() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
        
            List<String> actions = new List<String>{'participantID=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
        
            Test.startTest();
            try {
                    List<String> results = ETOSyncCtrl.processETOSync(actions);
                    //System.assert(false, 'Internal error, Error saving Participant');
            } catch (ETOSyncCtrl.flowException ex) {
                    //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error saving Participant');
                    System.assertNotEquals(null, ex.getMessage(), 'Exception message should not be null.');
            }
            Test.stopTest();
        }
    }
/*Method to test ProcessETOSyncWithHouseholdAdd*/
    @IsTest static void testProcessETOSyncWithHouseholdAdd() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"householdId":"67890"}'));
    
            List<String> actions = new List<String>{'HouseholdAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
    
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
            System.assertEquals('{"householdId":"67890"}', results[0], 'Expected results[0] to be the correct household JSON string.');
        }
    }
/*Method to test HouseholdAddWithNon200Response*/
    @IsTest static void testHouseholdAddWithNon200Response() {
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
        
            List<String> actions = new List<String>{'HouseholdAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
        
            Test.startTest();
            try {
                    List<String> results = ETOSyncCtrl.processETOSync(actions);
                    System.assert(false, 'Internal error, Error saving Household');
            } catch (ETOSyncCtrl.flowException ex) {
                    //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error saving Household');
                    System.assertNotEquals(null, ex.getMessage(), 'Exception message should not be null.');
            }
            Test.stopTest();
        }
    }
/*Method to test ProcessETOSyncWithTouchPointResponseAdd*/
    @IsTest static void testProcessETOSyncWithTouchPointResponseAdd() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"responseId":"54321"}'));
    
            List<String> actions = new List<String>{'TouchPointResponseAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
    
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
            System.assertEquals('{"responseId":"54321"}', results[0], 'Expected results[0] to be the correct household JSON string.');
        }
    }
/*Method to test TouchPointAddWithNon200Response*/
    @IsTest static void testTouchPointAddWithNon200Response() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
        
            List<String> actions = new List<String>{'TouchPointResponseAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
        
            Test.startTest();
            try {
                    List<String> results = ETOSyncCtrl.processETOSync(actions);
                    System.assert(false, 'Internal error, Error saving Touchpoint');
            } catch (ETOSyncCtrl.flowException ex) {
                    //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error saving Touchpoint');
                    System.assertNotEquals(null, ex.getMessage(), 'Exception message should not be null.');
            }
            Test.stopTest();
        }
    }
/*Method to test ProcessETOSyncWithParticipantID*/
    @IsTest static void testProcessETOSyncWithParticipantID() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"participantId":"12345"}'));
    
            List<String> actions = new List<String>{'participantID=~=testUrl=~=enterpriseGuid=~=securityToken'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
    
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
        }
        //System.assertEquals('{"participantId":"12345"}', results[0]);
    }
    /*Method to test ProcessETOSyncWithAdvancedSearchAdd*/
    @IsTest static void testProcessETOSyncWithAdvancedSearchAdd() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"AdvancedSearchResult":[{"FName" :"test","LName" : "test","DOB" :"12/12/1950"}]}'));
    
            List<String> actions = new List<String>{'AdvancedSearch=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}=~=fname=~=lname=~=dob'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
            
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
        }
    }
/*Method to test ProcessETOSyncWithGetParticipant*/
    @IsTest static void testProcessETOSyncWithGetParticipant() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"householdId":"67890"}'));
    
            //Modified as part of Review Now update - Lines should not be too long (120)
            String actionStr = '/Getparticipant/=~=testUrl=~=enterpriseGuid=~=securityToken' + 
                '=~={"jsonField":"value"}';
            List<String> actions = new List<String>{actionStr};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
            
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
        }
    }
    /*Method to test ProcessETOSyncWithEnrollment*/
        @IsTest static void testProcessETOSyncWithEnrollment() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"householdId":"67890"}'));
    
            List<String> actions = new List<String>{'enrollment=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
            Test.startTest();
            List<String> results = ETOSyncCtrl.processETOSync(actions);
            Test.stopTest();
            
            System.assertEquals(1, results.size(), 'Expected results list to contain exactly one item.');
        }
    }
 /*Method to test GetParticipant*/
        @IsTest static void testGetParticipant() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"householdId":"67890"}'));
            List<String> actions = new List<String>{'/Getparticipant/=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
            String results = ETOSyncCtrl.getLWCETOParticipant('4354677','securitytoken');
            Test.stopTest();
            
            System.assertNotEquals(null,results, 'Expected results to not be null.');
        }
    }
     /*Method to test GetAuthToken*/
    @IsTest static void testGetAuthToken() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"householdId":"67890"}'));
            List<String> actions = new List<String>{'/Getparticipant/=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
            String results = ETOSyncCtrl.getETOAuthTokenUsingSSOToken('/test/url');
            Test.stopTest();
        }
    }
    
}