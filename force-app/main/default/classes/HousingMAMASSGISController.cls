/*------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  HousingMAMASSGISController
* @DESCRIPTION  :  
* @AUTHOR       :  Salesforce Admin1
* @DATE         : 10/27/2022
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
 ------------------Added as part of review now fix:Sunitha 
*/
global with sharing class HousingMAMASSGISController implements omnistudio.VlocityOpenInterface,Callable  {
    ////added final keyword as part of Review Now fix
    public static final String  classname ='HousingMAMASSGISController';
    public static final String errorType ='Error';
    public static final String message ='Success';
    //DHC-300 Property Information
    public static final String geoAddress = 'confirmaddress'; //'GeoAddress';
    public static final String address = 'SaveStreet'; // 'Address';
    public static final String city = 'SaveCity';   //'City';
    public static final String state = 'SaveState' ;  //'State';
    public static final String zip = 'SelectedZip'; //'Zip';
     /*Invokes the method based on parameters - Added as part of review now fix:Sunitha */
    Public Object call(String action, Map<String, Object> args) {

    Map<String, Object> input = (Map<String, Object>)args.get('input');
    Map<String, Object> output = (Map<String, Object>)args.get('output');
    Map<String, Object> options = (Map<String, Object>)args.get('options');

    return invokeMethod(action, input, output, options);
    }
      /*Calls the housingMAMassGISServiceCall Method- Added as part of review now fix:Sunitha */
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        if(methodName.equals('housingMAMassGISServiceCall')) { 
            try{
                housingMAMassGISServiceCall(input,output,options);
            }Catch(Exception ex){
                CreateLogMessage.logMessageRecord('housingMAMassGISServiceCall', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        } 
        return true;
    }   
    
    /*Logic to handle housingMAMassGISServiceCall- Added as part of review now fix:Sunitha */
    public static void housingMAMassGISServiceCall(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String,Object> GeoAddress = (Map<String,Object>) input.get(geoAddress);  
        
        String Address = (String) GeoAddress.get(address);
        
        String City = (String) GeoAddress.get(city);
        
        String State = (String) GeoAddress.get(state);
        
        String Zip = (String) GeoAddress.get(zip);
      
        HousingMAMassGISService instance = new HousingMAMassGISService();
        HousingMAMassGISService.MassGISCustomGeocodeServiceSoap instance2 = new HousingMAMassGISService.MassGISCustomGeocodeServiceSoap();
        HousingMAMassGISService.GeocodedAddress GeoAddressResult = instance2.geocodeAddress(Address,City,State,Zip);
        
        String MatchedAddress = GeoAddressResult.MatchedAddress;
        output.put('MatchedAddress', MatchedAddress);
        String OwnerName = GeoAddressResult.OwnerName;
        output.put('MatchedOwnerName', OwnerName);
        String OwnerAddress = GeoAddressResult.OwnerAddress;
        output.put('MatchedOwnerAddress', OwnerAddress);
        String Score = GeoAddressResult.Score;
        output.put('MatchedScore', Score);
        
            
        }
    
}