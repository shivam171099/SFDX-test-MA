/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  LandlordAnonoymousDocumentUpload 
* @DESCRIPTION  :  This class is for LandlordAnonoymousDocumentUpload
* @AUTHOR       :  Salesforce Admin1
* @DATE         :  5/25/2023
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------Added as part of review now fix:Sunitha
*/
global with sharing class LandlordAnonoymousDocumentUpload implements omnistudio.VlocityOpenInterface {
    public static final String  classname ='LandlordAnonoymousDocumentUpload'; //added final keyword as part of Review Now fix
    public static final String errorType ='Error'; //added final keyword as part of Review Now fix
    
    /*Invokes a method and returns true if successful-Added as part of review now fix:Sunitha*/
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        if(methodName.equals('getLandlordAnonoymousDocumentUpload')) {
            try{
                getLandlordAnonoymousDocumentUploadApex(input, output, options);
            }Catch(Exception ex){
                CreateLogMessage.logMessageRecord('getLandlordAnonoymousDocumentUpload', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        return true;
    }
     /*Handles anonymous landlord document upload logic -Added as part of review now fix:Sunitha*/
    public static void getLandlordAnonoymousDocumentUploadApex(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String, Object> Params = new Map<String, Object>();
        String caseId = String.valueof(options.get('guestcaseId'));
        if(caseId != null){
            Params.put('AnonymousCaseId',caseId);           
            Flow.Interview.GuestLandlordApplication GuestLandlordApplicationFlow = new Flow.Interview.GuestLandlordApplication(Params);
            If(!Test.isRunningTest()){
                GuestLandlordApplicationFlow.start();     
            }
        }
    }
}