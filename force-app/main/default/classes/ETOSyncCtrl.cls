/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ETOSyncCtrlTest 
* @DESCRIPTION  :  This class is to test ETOSyncCtrl
* @AUTHOR       : Raj Pannala 
* @DATE         : 9/19/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------Added as part of review now fix:Sunitha
*/
public without sharing class ETOSyncCtrl {
    /*retuns a ETO_Sync_Settings__mdt record -  Added as part of review now fix:Sunitha*/
    public static ETO_Sync_Settings__mdt getETOSettings() {
        return [SELECT Id, Base_URL__c, Site_ID__c, Enterprise_GUID__c, Program_ID__c 
        FROM ETO_Sync_Settings__mdt where DeveloperName ='Outbound' limit 1];
    }
  /*Invocable method to process a list of actions - Added as part of review now fix:Sunitha */
    @Invocablemethod(label='processETOSync')
    public static List<String> processETOSync(List<String> Actions) {
        List<String> results = new List<String>();
        String result;
        for(String action : Actions) {
            if(action.contains('SSOAuthenticate')) {
                result = getETOSSOToken();
            } else if (action.contains('/Getparticipant/')) {
                List<String> parts = action.split('=~=');
                String url = parts[0].replace('/Get', '/');
                String enterpriseGuid = parts[1];
                String securityToken = parts[2].replace('"', '');
                result = getETOParticipant(url, enterpriseGuid, securityToken);
            } else if (action.contains('/participant/') || action.contains('enrollment')) {
                List<String> parts = action.split('=~=');
                String url = parts[0];
                String enterpriseGuid = parts[1];
                String securityToken = parts[2].replace('"', '');
                String jsonBody = parts[3];
                result = postETOAddParticipantOREnrollment(url, enterpriseGuid, securityToken, jsonBody);
            } else if (action.contains('HouseholdAdd') || action.contains('Household')) {
                List<String> parts = action.split('=~=');
                String url = parts[0];
                String enterpriseGuid = parts[1];
                String securityToken = parts[2].replace('"', '');
                String jsonBody = parts[3];
                result = postETOAddHousehold(url, enterpriseGuid, securityToken, jsonBody);
            } else if (action.contains('TouchPointResponseAdd')) {
                List<String> parts = action.split('=~=');
                String url = parts[0];
                String enterpriseGuid = parts[1];
                String securityToken = parts[2].replace('"', '');
                String jsonBody = parts[3];
                result = postETOAddTouchpoint(url, enterpriseGuid, securityToken, jsonBody);
            } else if (action.contains('AdvancedSearch')) {
                List<String> parts = action.split('=~=');
                String url = parts[0];
                String enterpriseGuid = parts[1];
                String securityToken = parts[2].replace('"', '');
                String jsonBody = parts[3];
                String fname = parts[4];
                String lname = parts[5];
                String dob = parts[6];
                String searchType = parts[7];
                result = postETOSearchParticipant(url, enterpriseGuid, securityToken, jsonBody, fname, lname, dob, searchType);
            }
        }
        results.add(result);
        return results;
    }

    /*Retrieves ETOSSOToken authentication purposes. - Added as part of review now fix:Sunitha */
    public static String getETOSSOToken() {
        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:ETO');
        String jsonBody=  '{'+
        '  "security": {'+
        '    "Email": "{!$Credential.ETO.Email}",'+
        '    "Password": "{!$Credential.ETO.Password}"'+
        '  }'+
        '}';

        request.setBody(jsonBody);
        request.setMethod('POST');
        request.setHeader('Content-Type','application/json');
        request.setTimeout(120000);
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                 Map<String, Object> responseBody = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                 Map<String, Object> SSOAuthenticateResult = (Map<String, Object>) responseBody.get('SSOAuthenticateResult');
                 String constructurl = getETOSettings().Base_URL__c + '/API/Security.svc/SSOSiteLogin/' + getETOSettings().Site_ID__c.intValue() + '/' + getETOSettings().Enterprise_GUID__c + '/' +  SSOAuthenticateResult.get('SSOAuthToken') + '/-5';
                 result = getETOAuthTokenUsingSSOToken(constructurl);
               } else {
                   throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
               }
           } catch (exception e) {
               throw new FlowException('Exception: ' + e.getMessage());
           }
        return result;
    }
    /*Retrieves LWCETOSSOToken - Added as part of review now fix:Sunitha */
    @AuraEnabled
    public static String getLWCETOSSOToken() {
        try{
        String response = getETOSSOToken();
        return response;
        }catch (Exception e) { /*Added ErrorHandling - Added as part of review now fix:Neha */
            CreateLogMessage.logMessageRecord('ETOSyncCtrl', 'getLWCETOSSOToken', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return null;
        }
    }
   /*Retrieves ETOAuthTokenUsingSSOToken - Added as part of review now fix:Sunitha */
    public static String getETOAuthTokenUsingSSOToken(String url){
        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setMethod('GET');
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                 String responseBody = response.getBody();
                 result = responseBody.replaceAll('"', '');
               } else {
                   throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
               }
           } catch (exception e) {
               throw new FlowException('Exception: ' + e.getMessage());
           }
        return result;
    }
 /*Retrieves LWCETOParticipant - Added as part of review now fix:Sunitha */
    @AuraEnabled
    public static String getLWCETOParticipant(String pId, String securityToken) {
      try{
      String constructurl = getETOSettings().Base_URL__c + '/API/Actor.svc/participant/' + pId;
      String enterpriseGUID = getETOSettings().Enterprise_GUID__c;
      String response = getETOParticipant(constructurl, enterpriseGUID, securityToken);
      return response;
      } catch (Exception e) {/*Added ErrorLogging LWCETOParticipant - Added as part of review now fix:Neha */
            CreateLogMessage.logMessageRecord('ETOSyncCtrl', 'getLWCETOParticipant', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return JSON.serialize(new Map<String, Object>{
                'detail' => e.getMessage()
            });
        }
    }
    /*Retrieves ETOParticipant - Added as part of review now fix:Sunitha */
    public static String getETOParticipant(String url, String enterpriseGuid, String securityToken) {

        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('EnterpriseGuid', enterpriseGuid);
        request.setHeader('SecurityToken', securityToken);
        request.setMethod('GET');
        request.setTimeout(120000);
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                   result = response.getBody();
               } else {
                throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
               }
           } catch (exception e) {
               throw new FlowException('Exception: ' + e.getMessage());
           }
        return result;
    }
  /* Posts ETOAddParticipantOREnrollmenta - Added as part of review now fix:Sunitha */
    public static String postETOAddParticipantOREnrollment(String url, String enterpriseGuid, String securityToken, String jsonBody) {
        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('EnterpriseGuid', enterpriseGuid);
        request.setHeader('SecurityToken', securityToken);
        request.setBody(jsonBody);
        request.setMethod('POST');
        request.setTimeout(120000);
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                   result = response.getBody();
            } else if (response != null && response.getStatusCode() == 500) {
                // If ETO returns 500 for "Participant ... doesn't exist" treat as non-fatal and return body.
                String body = response.getBody();
                if (body != null && (body.contains('Participant with ID'))) {
                    result = body;
                } else {
                    throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
                }
            } else {
                throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
            }
        } catch (exception e) {
            throw new FlowException('Exception: ' + e.getMessage());
        }
        return result;
    }
   /* Posts ETOAddHousehold - Added as part of review now fix:Sunitha */
    public static String postETOAddHousehold(String url, String enterpriseGuid, String securityToken, String jsonBody) {
        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('EnterpriseGuid', enterpriseGuid);
        request.setHeader('SecurityToken', securityToken);
        request.setBody(jsonBody);
        request.setMethod('POST');
        request.setTimeout(120000);
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                   result = response.getBody();
                } else {
                    throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
                }
            } catch (exception e) {
                throw new FlowException('Exception: ' + e.getMessage());
            }
        return result;
    }
   /* Posts ETOAddTouchpoint - Added as part of review now fix:Sunitha */
    public static String postETOAddTouchpoint(String url, String enterpriseGuid, String securityToken, String jsonBody) {
        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('EnterpriseGuid', enterpriseGuid);
        request.setHeader('SecurityToken', securityToken);
        request.setBody(jsonBody);
        request.setMethod('POST');
        request.setTimeout(120000);
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                   result = response.getBody();
                } else {
                    throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
                }
            } catch (exception e) {
                throw new FlowException('Exception: ' + e.getMessage());
            }
        return result;
    }
   /* Posts ETOSearchParticipant - Added as part of review now fix:Sunitha */
    public static String postETOSearchParticipant(String url, String enterpriseGuid, String securityToken, String jsonBody, String fname, String lname, String dob, String searchType) {
        String result;
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('EnterpriseGuid', enterpriseGuid);
        request.setHeader('SecurityToken', securityToken);
        request.setBody(jsonBody);
        request.setMethod('POST');
        request.setTimeout(120000);
        try {
            HttpResponse response = http.send(request);
            if(request != null && response.getStatusCode() == 200) {
                   String responseBody = response.getBody();
                   Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
                   List<Object> searchResults = (List<Object>) responseData.get('AdvancedSearchResult');
                   List<String> filteredResults = new List<String>();
                   for(Object recordObj : searchResults) {
                    Map<String, Object> record = (Map<String, Object>) recordObj;

                  if(searchType == 'NAME') {
                    String recordDOB = formatJsonDate((String) record.get('DOB'));
                    String recordFN = ((String) record.get('FName')).trim().toLowerCase();
                    String recordLN = ((String) record.get('LName')).trim().toLowerCase();
                    //System.debug('===ETO==>' + recordFN + ' ~=~ ' + recordLN + ' ~=~ ' + recordDOB + '===SF==>' + fname + ' ~=~ ' + lname + ' ~=~ ' + dob);
                    //System.debug('===Match==>' + recordFN.equalsIgnoreCase(fname.trim().toLowerCase()) + ' ~=~ ' + recordLN.equalsIgnoreCase(lname.trim().toLowerCase()) + ' ~=~ ' + (dob != null && recordDOB != null && dob.trim().equals(recordDOB.trim())));
                    if(recordFN.equalsIgnoreCase(fname.trim().toLowerCase()) &&
                       recordLN.equalsIgnoreCase(lname.trim().toLowerCase()) && 
                       (dob != null && recordDOB != null && dob.trim().equals(recordDOB.trim()))) {
                        String clid = String.valueOf(record.get('CLID'));
                        if(clid != null) {
                          filteredResults.add(clid);
                        }
                       }
                    } else if(searchType == 'SSN') {
                        String clid = String.valueOf(record.get('CLID'));
                        if(clid != null) {
                          filteredResults.add(clid);
                        }
                    }
                   }
                   String childString = String.join(filteredResults, ',');
                   if(filteredResults.size() == 1) {
                     result = 'Unique|' + childString;
                   } else if (filteredResults.size() > 1) {
                     result = 'Multiple|' + childString;
                   } else {
                     result = 'NoMatch|';
                   }
                } else {
                    throw new FlowException(response.getStatusCode() + ' Error: ' + response.getStatus());
                }
            } catch (exception e) {
                throw new FlowException('Exception: ' + e.getMessage());
            }
        return result;
    }
   /* Exception class for handling flow-related errors - Added as part of review now fix:Sunitha */
    public class FlowException extends Exception {}

    /*Return true if value is null or record contains key with matching value. - Added as part of review now fix:Sunitha*/
    private static Boolean matches(Map<String, Object> record, String Key, String value) {
        return value == null || (record.containsKey(key) && record.get(key) == value);
    }
   /*-Converts Json date -  Added as part of review now fix:Sunitha*/
    private static String formatJsonDate(String jsonDate) {
        //jsonDate = \/Date(1135400400000-0500)\/
        if(jsonDate != null) {
            String removeChars = jsonDate.replaceAll('\\D+', '');
            String timeStampPart = removeChars.substring(0, removeChars.length() - 4);
            Long timestamp = Long.valueOf(timeStampPart);
            DateTime dateTimeValue = DateTime.newInstance(timestamp);
            return dateTimeValue.format('yyyy-MM-dd');
        }
        return null;
    }
}