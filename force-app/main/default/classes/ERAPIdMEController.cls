// Class called from omniscript for ID me verification.
global with sharing class ERAPIdMEController implements omnistudio.VlocityOpenInterface{
    
    public static final String  classname ='ERAPIdMEController';//added final keyword as part of Review Now fix
    public static final String errorType ='Error'; //added final keyword as part of Review Now fix
    
    // Controller method to call helper method.
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        
        if(methodName.equals('callIdME')) {
            try{
                callIdME(input, output, options);
            }catch(Exception ex){
                CreateLogMessage.logMessageRecord('callIdME', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
            
        }
        
        return true;
    }
	// Invoke flow after passing parameters
    public static void callIdME(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        Map<String, Object> params = new Map<String, Object>();
        params.put('lstAuthCodeIdME',input.get('responseCode'));
        Flow.Interview invokeIdMEFlow = new Flow.Interview.InvokeIdME(params);
        invokeIdMEFlow.start();

    }    
}