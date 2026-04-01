@isTest
 global class HousingMAMassGISServiceMock_Test implements WebServiceMock {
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
        HousingMAMassGISService.GeocodeAddressResponse_element response_x;
            Map<String, HousingMAMassGISService.GeocodeAddressResponse_element> response_map_x = new Map<String, HousingMAMassGISService.GeocodeAddressResponse_element>();
            response_map_x.put('response_x', response_x);
   }
     @IsTest
     private static void HousingMAMassGISService_Test(){
         HousingMAMassGISService.GeocodeAddress_element geoAddElement = new HousingMAMassGISService.GeocodeAddress_element();
         HousingMAMassGISService.GeocodedAddress geoAddress = new HousingMAMassGISService.GeocodedAddress();
         HousingMAMassGISService.GeocodeAddressResponse_element geoAddressresp = new HousingMAMassGISService.GeocodeAddressResponse_element();
         test.startTest();
         
         HousingMAMassGISService.MassGISCustomGeocodeServiceSoap   soapServ = new HousingMAMassGISService.MassGISCustomGeocodeServiceSoap();   
         System.Test.setMock(WebServiceMock.class, new HousingMAMassGISServiceMock_Test());
         HTTPRequest request = new HTTPRequest();
         HttpResponse res = CommonCalloutMock.respond(request);
          System.assertEquals(200,res.getStatusCode());
         HousingMAMassGISService.GeocodedAddress resp = new HousingMAMassGISService.GeocodedAddress();
        resp  =soapServ.GeocodeAddress('123 stone Clinton MA','Clinton','MA','01251');

         test.stopTest();
     }
     
    
     
   
   
}