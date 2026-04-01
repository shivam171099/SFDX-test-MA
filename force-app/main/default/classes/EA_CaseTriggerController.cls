/**
* Story Number :DHC-2923 (EA Family Shelter)
* Author : Ashwini 
* Date   : 04/09/2024
* Description : Invokes google api to calculate latitude and longitude of Shelter Address, Primary Home Community and 
* Secondary Home Community and stores in Case object.
**/
public with sharing class EA_CaseTriggerController{
    public static final List<Case> finalUpdateCaseWithShelterLongLat = new List<case>();/*Public Static field should be final - Added as part of review now fix:Neha*/
    public static final List<Case> finalUpdateCaseWithPrimaryCommuLongLat = new List<case>();/*Public Static field should be final - Added as part of review now fix:Neha*/
    public static final List<Case> finalUpdateCaseWithSecCommuLongLat = new List<case>();/*Public Static field should be final - Added as part of review now fix:Neha*/
    // This method is to get Latitude And Longitude
    public static void getLatitudeAndLongitude(Map<Id, Case> caseOldMap, List<Case> newCases) {
        Set<Id> caseIds = new Set<Id>();
        Set<Id> caseIdsWithNoShelterAddress = new Set<Id>();
        Map<Id,String> shelterAddressMap = new Map<Id,String>();
        Map<Id,String> primaryCommunityMap = new Map<Id,String>();
        Address shelterAddress;
        String city = null;
        String street = null;
        String stateCode = null; 
        String countryCode = null;
        List<Case> updateCases = new List<Case>();
        for(Case cs : newCases){
            
            Case oldCase = caseOldMap.get(cs.Id);
            if(oldCase.EA_ShelterAddressField__c != cs.EA_ShelterAddressField__c && (cs.EA_ShelterAddress__City__s == null || cs.EA_ShelterAddress__Street__s == null)){
                caseIdsWithNoShelterAddress.add(cs.Id);
            }
            else if(cs.EA_ShelterAddressField__c != null && (cs.EA_ShelterAddress__City__s != null || cs.EA_ShelterAddress__StateCode__s != null) && (oldCase.EA_ShelterAddressField__c != cs.EA_ShelterAddressField__c ||oldCase.EA_Select_MA_City_with_Strongest_Ties__c != cs.EA_Select_MA_City_with_Strongest_Ties__c ||
                                                                                                                                                      oldCase.EA_Select_MA_City_with_2_Strongest_Ties__c != cs.EA_Select_MA_City_with_2_Strongest_Ties__c)){
                                                                                                                                                          caseIds.add(cs.Id);
                                                                                                                                                      }  
            
            
        }
        if(caseIds.size() >0){
            updateLatitudeAndLongitude(caseIds);
        }
        try{
            if(caseIdsWithNoShelterAddress.size() > 0){
                List<Case> newCasesWithNoAdd = [Select Id,EA_ShelterAddress__Latitude__s,EA_ShelterAddress__Longitude__s,EA_Primray_Home_Community__Latitude__s,EA_Primray_Home_Community__Longitude__s,EA_Secondary_Home_Community__Latitude__s,EA_Secondary_Home_Community__Longitude__s FROM Case WHERE Id IN :caseIdsWithNoShelterAddress WITH SECURITY_ENFORCED  LIMIT 50000];
                for(Case cs : newCasesWithNoAdd){
                    cs.EA_ShelterAddress__Latitude__s = null;
                    cs.EA_ShelterAddress__Longitude__s = null;
                    cs.EA_Primray_Home_Community__Latitude__s = null;
                    cs.EA_Primray_Home_Community__Longitude__s = null;
                    cs.EA_Secondary_Home_Community__Latitude__s = null;
                    cs.EA_Secondary_Home_Community__Longitude__s = null;
                    updateCases.add(cs);
                }
                
            }
            
            if(updateCases.size() >0 && Schema.sObjectType.Case.isUpdateable()){
                update updateCases;
            }
        }catch(Exception ex){
            CreateLogMessage.logMessageRecord('invokeGooglePlaceAPI', 'EA_CaseTriggerController', ex.getMessage() +'>>Line No.'+ex.getLineNumber(), 'Error');
            
        }
        
    }
    // This is a future method to update the Latitude And Longitude got from location API.
    @future(callout=true)
    public static void updateLatitudeAndLongitude(Set<Id> caseIds) { 
        Address shelterAddress;
        String city = null;
        String street = null;
        String stateCode = null; 
        String countryCode = null;
        try{
            List<Case> caseRecords = [Select Id,EA_ShelterAddress__Latitude__s,EA_ShelterAddress__Longitude__s,EA_ShelterAddress__c,EA_Select_MA_City_with_Strongest_Ties__c,EA_ShelterAddressField__c,EA_Select_MA_City_with_2_Strongest_Ties__c FROM Case WHERE Id IN :caseIds WITH SECURITY_ENFORCED  LIMIT 50000];
            String primaryHomeCommunity;
            String secondaryHomeCommunity;
            for(Case cs : caseRecords){
                if(cs.EA_ShelterAddressField__c != null || cs.EA_ShelterAddressField__c != ''){
                    invokeGooglePlaceAPI(cs.EA_ShelterAddressField__c,cs.Id,true,false,false);
                }
                if(cs.EA_Select_MA_City_with_Strongest_Ties__c != null){
                    primaryHomeCommunity = cs.EA_Select_MA_City_with_Strongest_Ties__c + ' ,' + 'MA, USA';
                    invokeGooglePlaceAPI(primaryHomeCommunity,cs.Id,false,true,false);
                }
                if(cs.EA_Select_MA_City_with_2_Strongest_Ties__c != null){
                    secondaryHomeCommunity = cs.EA_Select_MA_City_with_2_Strongest_Ties__c + ' ,' + 'MA, USA';
                    invokeGooglePlaceAPI(secondaryHomeCommunity,cs.Id,false,false,true);
                }
                
            }
            
            if(finalUpdateCaseWithShelterLongLat.size()>0 && Schema.sObjectType.Case.isUpdateable()){
                update finalUpdateCaseWithShelterLongLat;
            }
            if(finalUpdateCaseWithPrimaryCommuLongLat.size()>0 && Schema.sObjectType.Case.isUpdateable()){
                update finalUpdateCaseWithPrimaryCommuLongLat;
            }
            if(finalUpdateCaseWithSecCommuLongLat.size()>0 && Schema.sObjectType.Case.isUpdateable()){
                update finalUpdateCaseWithSecCommuLongLat;
            }
        }catch (Exception ex) {
            CreateLogMessage.logMessageRecord('invokeGooglePlaceAPI', 'EA_CaseTriggerController', ex.getMessage() +'>>Line No.'+ex.getLineNumber(), 'Error');
            
        }
        
        
    }
    //This method is to invoke Google place API to get location coordinates.
    public static void invokeGooglePlaceAPI(String placementAddress,Id caseId,Boolean isPlacementAddress,Boolean isPrimaryCommunity,Boolean isSecondaryCommunity) { 
        List<Case> updateCase = new List<Case>();
        double lat;
        double lng;
        placementAddress = EncodingUtil.urlEncode(placementAddress, 'UTF-8'); 
        String endpoint = 'https://maps.googleapis.com/maps/api/place/findplacefromtext/json?fields=formatted_address%2Cname%2Crating%2Copening_hours%2Cgeometry&input='+placementAddress+'&inputtype=textquery&key='+System.label.EA_Google_API_Key;
        Http httpProtocol = new Http();
        // Create HTTP request to send.
        HttpRequest request = new HttpRequest();
        request.setEndPoint(endpoint);
        // Set the HTTP verb to GET.
        request.setMethod('GET');
        // Send the HTTP request and get the response.
        // The response is in JSON format.
        try{
            HttpResponse response = httpProtocol.send(request);
            Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            Map<String,Object> candidatesMap;
            Map<String,Object> geometry;
            Map<String,Object> location;
            List<Object> candidates = (List<Object>) results.get('candidates');
            candidatesMap = (Map<String,Object>) candidates[0];
            geometry = (Map<String,Object>) candidatesMap.get('geometry');
            location = (Map<String,Object>) geometry.get('location');
            lat = Double.valueOf(location.get('lat'));
            lng = Double.valueOf(location.get('lng'));
            
            Case cs = new Case();
            cs.Id=caseId;
            if(isPlacementAddress){ 
                cs.EA_ShelterAddress__Latitude__s=lat;
                cs.EA_ShelterAddress__Longitude__s=lng;
                finalUpdateCaseWithShelterLongLat.add(cs);
            }
            else if(isPrimaryCommunity){
                cs.EA_Primray_Home_Community__Latitude__s = lat;
                cs.EA_Primray_Home_Community__Longitude__s = lng;
                finalUpdateCaseWithPrimaryCommuLongLat.add(cs);
            }
            else if(isSecondaryCommunity){  
                cs.EA_Secondary_Home_Community__Latitude__s = lat;
                cs.EA_Secondary_Home_Community__Longitude__s = lng;
                finalUpdateCaseWithSecCommuLongLat.add(cs);
            }
        }
        catch(Exception ex){
            CreateLogMessage.logMessageRecord('invokeGooglePlaceAPI', 'EA_CaseTriggerController', ex.getMessage() +'>>Line No.'+ex.getLineNumber(), 'Error');
        }
        
    }
    //Invoked from EA Convert Placement Arrival DateTime To EST Flow
    @InvocableMethod(label='DateTime Conversion')
    public static void convertDateTimeToEST(List<CaseDetails> cases) {
     //avoid unhandled exceptions 
        if (cases == null || cases.isEmpty()) {
            CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', 'No input cases supplied to invocable', 'WARN');
            return;
        }

        try {
            CaseDetails cd = cases.get(0);
            if (cd == null) {
                CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', 'Null CaseDetails entry in input list', 'WARN');
                return;
            }

            String caseId = cd.CaseId;
            DateTime placementArrivalDate = cd.PlacementArrivalDate;

            if (String.isBlank(caseId) || placementArrivalDate == null) {
                CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', 'Missing CaseId or PlacementArrivalDate. CaseId: ' + caseId + '; PlacementArrivalDate: ' + String.valueOf(placementArrivalDate), 'WARN');
                return;
            }

            try {
                TimeZone estTimeZone = TimeZone.getTimeZone('America/New_York');
                // Convert the UTC datetime to EST
                Datetime estDatetime = placementArrivalDate.addSeconds(estTimeZone.getOffset(placementArrivalDate) / 1000);

                Case cs = new Case(Id = caseId, EA_Placement_Arrival_DateTime_ET__c = estDatetime);

                if (Schema.sObjectType.Case.isUpdateable()) {
                    try {
                        update cs;
                    } catch (DmlException dmx) {
                        // Log DML exception details so intermittent production failures can be diagnosed
                        CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', 'DML Exception updating Case Id: ' + caseId + ' Error: ' + dmx.getMessage(), 'ERROR');
                    }
                } else {
                    CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', 'Case is not updateable by schema for Case Id: ' + caseId, 'WARN');
                }

            } catch (Exception expInner) {
                CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', expInner.getMessage() + '>>Line No.' + expInner.getLineNumber(), 'Error');
            }

        } catch (Exception ex) {
            // Top-level catch to ensure the Flow does not fail because of unexpected errors
            CreateLogMessage.logMessageRecord('convertDateTimeToEST', 'EA_DateTimeConversionToEST', 'Top-level exception: ' + ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'Error');
        }
    }
    //This is wrapper class vairable to take input from Flow.
    public class CaseDetails{  
        @InvocableVariable
        public Id CaseId;
        
        @InvocableVariable
        public DateTime PlacementArrivalDate;
        
        
    }
    
}