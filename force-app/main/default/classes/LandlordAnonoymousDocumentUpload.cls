global with sharing class LandlordAnonoymousDocumentUpload implements omnistudio.VlocityOpenInterface {
    public static String  classname ='LandlordAnonoymousDocumentUpload';
    public static String errorType ='Error';
    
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