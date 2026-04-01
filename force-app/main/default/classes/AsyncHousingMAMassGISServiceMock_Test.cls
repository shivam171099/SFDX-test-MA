@isTest
 global class AsyncHousingMAMassGISServiceMock_Test implements WebServiceMock {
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
        AsyncHousingMAMassGISService.AsyncMassGISCustomGeocodeServiceSoap objHousingMAMassGISServiceMassGISCustomGeocodeServiceSoap = new AsyncHousingMAMassGISService.AsyncMassGISCustomGeocodeServiceSoap ();
   
        AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture  response_x;
            Map<String,  AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture> response_map_x = new Map<String,  AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture>();
            response_map_x.put('response_x', response_x);
   }
   
     
      @IsTest
     private static void AsyncHousingMAMassGISService_Test(){ 
         test.startTest();
         
         
         System.Continuation sc=new System.Continuation(2000);
        
        
         AsyncHousingMAMassGISService.AsyncMassGISCustomGeocodeServiceSoap soapServ = new AsyncHousingMAMassGISService.AsyncMassGISCustomGeocodeServiceSoap ();   
         System.Test.setMock(WebServiceMock.class, new AsyncHousingMAMassGISServiceMock_Test());
        HTTPRequest request = new HTTPRequest();
         HttpResponse res = CommonCalloutMock.respond(request);
          System.assertEquals(200,res.getStatusCode());
        AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture GISService=new  AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture();
        HousingMAMassGISService.GeocodedAddress address=new  HousingMAMassGISService.GeocodedAddress();
        //address=GISService.getValue();
        AsyncHousingMAMassGISService.GeocodeAddressResponse_elementFuture  response_map_x= soapServ.beginGeocodeAddress(SC,'123 stone Clinton MA','Clinton','MA','01251');
        test.stopTest();
     }
     
   
   
}