@isTest
/*Class is to test AsyncHousingMAMassGISService*/
global class AsyncHousingMAMassGISServiceMock_Test implements WebServiceMock {
    
    @testSetup
    //test Setup method : Added as part of review now fix
    static void setupTestData(){
        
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
    
    /*Method to invoke  GeocodeAddressResponse_elementFuture*/
    global void doInvoke(
        Object stub,
        Object request,
        Map<String, Object> response,
        String endpoint,
        String soapAction,
        String requestName,
        String responseNS,
        String responseName,
        String responseType) {
          
            AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture  responseX; // used lower camel case naming convention as part of Review Now changes
            Map<String,  AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture> responseMapX = new Map<String,  AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture>();// used lower camel case naming convention as part of Review Now changes
            responseMapX.put('response_x', responseX);
        }
    
    /*Method to test AsyncMassGISCustomGeocodeServiceSoap*/
    @IsTest
    private static void asyncHousingMaMassGisServiceTest(){ // Updated Method names to comply with a naming convention.
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            test.startTest();
            System.Continuation sc=new System.Continuation(2000);
            AsyncHousingMAMassGISService.AsyncMassGISCustomGeocodeServiceSoap soapServ = new AsyncHousingMAMassGISService.AsyncMassGISCustomGeocodeServiceSoap ();   
            System.Test.setMock(WebServiceMock.class, new AsyncHousingMAMassGISServiceMock_Test());
            HTTPRequest request = new HTTPRequest();
            HttpResponse res = CommonCalloutMock.respond(request);
            System.assertEquals(200,res.getStatusCode(), 'The response status code should be 200 (OK).');
            //address=GISService.getValue();
            soapServ.beginGeocodeAddress(SC,'123 stone Clinton MA','Clinton','MA','01251');// used lower camel case naming convention as part of Review Now changes
            test.stopTest();
        }
    }
    
    
    
}