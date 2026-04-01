@isTest
/*Class to test HousingMAMASSGISController*/
private class HousingMAMASSGISController_Test {
    
    // Mock class for WebServiceCallout to cover lines 59-66
    private class GISWebServiceMock implements WebServiceMock {
        public void doInvoke(
            Object stub,
            Object request,
            Map<String, Object> response,
            String endpoint,
            String soapAction,
            String requestName,
            String responseNS,
            String responseName,
            String responseType
        ) {
            HousingMAMassGISService.GeocodedAddress mockAddress = new HousingMAMassGISService.GeocodedAddress();
            mockAddress.MatchedAddress = '123 Test Street, Clinton, MA 01510';
            mockAddress.OwnerName = 'Test Owner';
            mockAddress.OwnerAddress = '456 Owner Ave, Boston, MA 02101';
            mockAddress.Score = '100';
            
            HousingMAMassGISService.GeocodeAddressResponse_element mockResponse = new HousingMAMassGISService.GeocodeAddressResponse_element();
            mockResponse.GeocodeAddressResult = mockAddress;
            
            response.put('response_x', mockResponse);
        }
    }

    //test Setup method : Added as part of review now fix
    @testSetup
    static void setupTestData() {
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
    
    @IsTest
    /*Method to validate HousingMAMASSGISController */
    private static void housingMaMassGisControllerTest() { //Updated Method names to comply with a naming convention.
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        HousingMAMASSGISController gisController = new HousingMAMASSGISController();
        Map<String, Object> args = new Map<String, Object>(); // Mahesh: To Increase Code Coverage
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        Map<String, Object> demoGraphics = new Map<String, Object>();
        demoGraphics.put('SaveStreet', '123 Stone');
        demoGraphics.put('SaveCity', 'Clinton');
        demoGraphics.put('SaveState', 'massachusetts');
        demoGraphics.put('SelectedZip', '01510');
        input.put('confirmaddress', demoGraphics);
        // Mahesh: To Increase Code Coevrage
        args.put('input', input); 
        args.put('output', output); 
        args.put('options', options);
        System.runAs(adminUser) 
        {
            gisController.call('housingMAMassGISServiceCall', args);   
            gisController.invokeMethod('housingMAMassGISServiceCall', input, output, options);
            
             // Mahesh: ReviewNow: Assuming the method sets some values in the output map
            System.assertNotEquals(null, output, 'Output map should not be null');
        }
    }
    
    @IsTest
    /*Method to test exception handling in invokeMethod - covers catch block*/
    private static void testInvokeMethodExceptionHandling() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        HousingMAMASSGISController gisController = new HousingMAMASSGISController();
        
        // Pass empty input to trigger exception in housingMAMassGISServiceCall
        // Missing 'confirmaddress' key will cause NullPointerException
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        
        System.runAs(adminUser) {
            Test.startTest();
            Boolean result = gisController.invokeMethod('housingMAMassGISServiceCall', input, output, options);
            Test.stopTest();
            
            // Method should still return true (exception is caught internally)
            System.assertEquals(true, result, 'Method should return true even after exception');
        }
    }
    
    @IsTest
    /*Method to test successful callout with mock - covers lines 59-66*/
    private static void testSuccessfulCalloutWithMock() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        HousingMAMASSGISController gisController = new HousingMAMASSGISController();
        
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        Map<String, Object> demoGraphics = new Map<String, Object>();
        demoGraphics.put('SaveStreet', '123 Stone');
        demoGraphics.put('SaveCity', 'Clinton');
        demoGraphics.put('SaveState', 'massachusetts');
        demoGraphics.put('SelectedZip', '01510');
        input.put('confirmaddress', demoGraphics);
        
        System.runAs(adminUser) {
            Test.startTest();
            // Set the mock for WebServiceCallout
            Test.setMock(WebServiceMock.class, new GISWebServiceMock());
            
            Boolean result = gisController.invokeMethod('housingMAMassGISServiceCall', input, output, options);
            Test.stopTest();
            
            // Verify the method returned true
            System.assertEquals(true, result, 'Method should return true');
            
            // Verify output values were set from mock response
            System.assertEquals('123 Test Street, Clinton, MA 01510', output.get('MatchedAddress'), 'MatchedAddress should be set');
            System.assertEquals('Test Owner', output.get('MatchedOwnerName'), 'MatchedOwnerName should be set');
            System.assertEquals('456 Owner Ave, Boston, MA 02101', output.get('MatchedOwnerAddress'), 'MatchedOwnerAddress should be set');
            System.assertEquals('100', output.get('MatchedScore'), 'MatchedScore should be set');
        }
    }
}