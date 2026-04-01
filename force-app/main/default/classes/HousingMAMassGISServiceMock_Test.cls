@isTest
/*Class to test HousingMAMassGISService*/
 global class HousingMAMassGISServiceMock_Test implements WebServiceMock {
     
    //test Setup method : Added as part of review now fix
    @testSetup static void setupTestData(){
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
    
     /*Method to GeocodeAddressResponse_element*/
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
        HousingMAMassGISService.MassGISCustomGeocodeServiceSoap objHousingMAMassGISServiceMassGISCustomGeocodeServiceSoap = new HousingMAMassGISService.MassGISCustomGeocodeServiceSoap();
        HousingMAMassGISService.GeocodeAddressResponse_element responseX; //used lower camel case naming convention as part of Review Now changes
            Map<String, HousingMAMassGISService.GeocodeAddressResponse_element> responseMapX = new Map<String, HousingMAMassGISService.GeocodeAddressResponse_element>();// used lower camel case naming convention as part of Review Now changes
            responseMapX.put('response_x', responseX);
   }
     @IsTest
     /*Method to test GeocodedAddress*/
     private static void housingMaMassGisServiceTest(){ //Updated Method names to comply with a naming convention.
          //Used System.runAs to run test class as part of Review Now fix
         User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
         System.runAs(testUser) {
             HousingMAMassGISService.GeocodeAddress_element geoAddElement = new HousingMAMassGISService.GeocodeAddress_element();
             HousingMAMassGISService.GeocodedAddress geoAddress = new HousingMAMassGISService.GeocodedAddress();
             HousingMAMassGISService.GeocodeAddressResponse_element geoAddressresp = new HousingMAMassGISService.GeocodeAddressResponse_element();
             test.startTest();
             
             HousingMAMassGISService.MassGISCustomGeocodeServiceSoap   soapServ = new HousingMAMassGISService.MassGISCustomGeocodeServiceSoap();   
             System.Test.setMock(WebServiceMock.class, new HousingMAMassGISServiceMock_Test());
             HTTPRequest request = new HTTPRequest();
             HttpResponse res = CommonCalloutMock.respond(request);
              System.assertEquals(200,res.getStatusCode(), 'Response status code should be 200 (OK).');
             HousingMAMassGISService.GeocodedAddress resp = new HousingMAMassGISService.GeocodedAddress();
            resp  =soapServ.GeocodeAddress('123 stone Clinton MA','Clinton','MA','01251');
    
             test.stopTest();
         }
     }

}