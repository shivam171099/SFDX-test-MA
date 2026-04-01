// This is a callout class used to make callout.
public With Sharing class CommonCallout {
    // This is the main method which making request and receiving the reaponse.
    public static String callout(String reqPayload, String serviceName) {
        Http http = new Http();
        HttpRequest req = null;
        If(reqPayload != null && serviceName != null) {
            List<Webservice_Endpoint__mdt> serviceValues = [select contenttype__c, password__c,requestMethod__c,url__c,username__c From Webservice_Endpoint__mdt Where MasterLabel=:serviceName];                
            if(serviceValues.size() >0 ){
                req = new HttpRequest();
                if('GET'.equalsIgnorecase(serviceValues[0].requestMethod__c)){
                    req.setEndpoint(serviceValues[0].url__c+ EncodingUtil.urlEncode(reqPayload, 'UTF-8'));
                }else{
                  req.setEndpoint(serviceValues[0].url__c);
                      req.setBody(reqPayload);
                }
                req.setMethod(serviceValues[0].requestMethod__c);
                if(serviceValues[0].contenttype__c != null && serviceValues[0].contenttype__c != ''){
                   req.setHeader('Content-Type', serviceValues[0].contenttype__c);
                }
                if(serviceValues[0].username__c != null && serviceValues[0].password__c != null ) {
                    String auth = 'Basic '+ EncodingUtil.base64Encode(Blob.valueOf(serviceValues[0].username__c + ':' + serviceValues[0].password__c));
                    req.setHeader('Authorization', auth);    
                }
                req.setTimeout(120000); 
            }
        }
      
        HTTPResponse res = new HTTPResponse(); 
        if (!Test.isRunningTest() && req!= null) {
            res = http.send(req);
            if (res.getStatusCode() == 200) {return res.getBody();
            } 
        }
        return null;
    }
    
    
    
}