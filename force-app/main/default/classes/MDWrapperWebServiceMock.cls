/* 
 * Copyright (c) 2016, salesforce.com, inc.
 * All rights reserved.
 * Licensed under the BSD 3-Clause license. 
 * For full license text, see LICENSE.txt file in the repo root  or https://opensource.org/licenses/BSD-3-Clause
 */
 
@isTest                        
global class MDWrapperWebServiceMock implements WebServiceMock {
    //Added testSetup method as part of ReviewNow fix
    // Setup Method to set users 
    @testSetup static void methodName() { 
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
    }
   /** @description Handles mock web service invocation for metadata operations */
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
           if(responseType == 'MetadataService.listMetadataResponse_element'){
               response.put('response_x', new MetadataService.listMetadataResponse_element()); 
           } else if (responseType == 'MetadataService.createMetadataResponse_element') {
                MetadataService.createMetadataResponse_element respElt =
                    new MetadataService.createMetadataResponse_element();
                respElt.result = new List<MetadataService.SaveResult>();
                MetadataService.SaveResult sr = new MetadataService.SaveResult();
                sr.success = true;
                respElt.result.add(sr);
                response.put('response_x', respElt);
        	} else if (responseType == 'MetadataService.upsertMetadataResponse_element') {
        		MetadataService.upsertMetadataResponse_element respElt = new MetadataService.upsertMetadataResponse_element();
        		response.put('response_x', respElt);
        	}
   }
}