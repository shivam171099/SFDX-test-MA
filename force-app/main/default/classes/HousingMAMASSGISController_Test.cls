@isTest
private class HousingMAMASSGISController_Test{

    
     @IsTest
     private static void HousingMAMASSGISController_Test(){
         HousingMAMASSGISController gisController = new HousingMAMASSGISController();
         Map<String,Object> demographics = new Map<String,Object>();
        
        Map<String,Object> input = new Map<String,Object>();
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        demographics.put('SaveStreet','123 Stone');
        demographics.put('SaveCity','Clinton');
        demographics.put('SaveState','massachusetts');
        demographics.put('ZipCode','01510');
        input.put('confirmaddress', demographics);
        gisController.invokeMethod('housingMAMassGISServiceCall',  input, output,  options);
         gisController.call('housingMAMassGISServiceCall',input);
     }
}