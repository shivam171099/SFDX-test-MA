@IsTest
public class ETOSyncCtrlTest {

    @TestSetup
    static void setup() {

    }

    @IsTest
    static void testProcessETOSyncWithSSOAuthenticate() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"token":"fakeToken"}'));

        List<String> actions = new List<String>{'SSOAuthenticate'};

        Test.startTest();
        //List<String> results = ETOSyncCtrl.processETOSync(actions);
        Test.stopTest();

        //System.assertEquals(1, results.size());
        //System.assertEquals('{"token":"fakeToken"}', results[0]);
    }

    @IsTest
    static void testSSOAuthenticateWithNon200Response() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
    
        List<String> actions = new List<String>{'SSOAuthenticate'};
    
        Test.startTest();
        try {
                List<String> results = ETOSyncCtrl.processETOSync(actions);
                System.assert(false, 'Internal error, Error getting SSO Token');
        } catch (ETOSyncCtrl.flowException ex) {
                //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error getting SSO Token');
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessETOSyncWithSSOSiteLogin() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"authToken":"fakeAuthToken"}'));

        List<String> actions = new List<String>{'SSOSiteLogin'};

        Test.startTest();
        List<String> results = ETOSyncCtrl.processETOSync(actions);
        Test.stopTest();

        System.assertEquals(1, results.size());
        //System.assertEquals('{"authToken":"fakeAuthToken"}', results[0]);
    }

    
    @IsTest
    static void testSSOSiteLoginWithNon200Response() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
    
        List<String> actions = new List<String>{'SSOSiteLogin'};
    
        Test.startTest();
        try {
                List<String> results = ETOSyncCtrl.processETOSync(actions);
                //System.assert(false, 'Internal error, Error getting Auth Token');
        } catch (ETOSyncCtrl.flowException ex) {
               // System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error getting Auth Token');
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessETOSyncWithParticipantAdd() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"participantId":"12345"}'));

        List<String> actions = new List<String>{'participantID=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};

        Test.startTest();
        List<String> results = ETOSyncCtrl.processETOSync(actions);
        Test.stopTest();

        //System.assertEquals(1, results.size());
        //System.assertEquals('{"participantId":"12345"}', results[0]);
    }

    @IsTest
    static void testparticipantAddWithNon200Response() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
    
        List<String> actions = new List<String>{'participantID=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
        Test.startTest();
        try {
                List<String> results = ETOSyncCtrl.processETOSync(actions);
                //System.assert(false, 'Internal error, Error saving Participant');
        } catch (ETOSyncCtrl.flowException ex) {
               // System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error saving Participant');
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessETOSyncWithHouseholdAdd() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"householdId":"67890"}'));

        List<String> actions = new List<String>{'HouseholdAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};

        Test.startTest();
        List<String> results = ETOSyncCtrl.processETOSync(actions);
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('{"householdId":"67890"}', results[0]);
    }

    @IsTest
    static void testHouseholdAddWithNon200Response() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
    
        List<String> actions = new List<String>{'HouseholdAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
        Test.startTest();
        try {
                List<String> results = ETOSyncCtrl.processETOSync(actions);
                System.assert(false, 'Internal error, Error saving Household');
        } catch (ETOSyncCtrl.flowException ex) {
                //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error saving Household');
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessETOSyncWithTouchPointResponseAdd() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"responseId":"54321"}'));

        List<String> actions = new List<String>{'TouchPointResponseAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};

        Test.startTest();
        List<String> results = ETOSyncCtrl.processETOSync(actions);
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('{"responseId":"54321"}', results[0]);
    }

    @IsTest
    static void testTouchPointAddWithNon200Response() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseForFailure());
    
        List<String> actions = new List<String>{'TouchPointResponseAdd=~=testUrl=~=enterpriseGuid=~=securityToken=~={"jsonField":"value"}'};
    
        Test.startTest();
        try {
                List<String> results = ETOSyncCtrl.processETOSync(actions);
                System.assert(false, 'Internal error, Error saving Touchpoint');
        } catch (ETOSyncCtrl.flowException ex) {
                //System.assert(ex.getMessage().contains('404 Error: Not Found'), 'Internal error, Error saving Touchpoint');
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessETOSyncWithParticipantID() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"participantId":"12345"}'));

        List<String> actions = new List<String>{'participantID=~=testUrl=~=enterpriseGuid=~=securityToken'};

        Test.startTest();
        List<String> results = ETOSyncCtrl.processETOSync(actions);
        Test.stopTest();

        System.assertEquals(1, results.size());
        //System.assertEquals('{"participantId":"12345"}', results[0]);
    }

    private class MockHttpResponse implements HttpCalloutMock {
        private Integer statusCode;
        private String responseBody;

        public MockHttpResponse(Integer statusCode, String responseBody) {
            this.statusCode = statusCode;
            this.responseBody = responseBody;
        }

        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            res.setBody(responseBody);
            return res;
        }
    }

    private class MockHttpResponseForFailure implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(404);
            res.setBody('{"error": "Not Found"}');
            return res;
        }
    }
    
}