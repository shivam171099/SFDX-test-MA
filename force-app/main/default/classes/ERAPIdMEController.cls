global with sharing class ERAPIdMEController implements omnistudio.VlocityOpenInterface{
    
    public static String  classname ='ERAPIdMEController';
    public static String errorType ='Error';
    
    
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

    public static void callIdME(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        Map<String, Object> params = new Map<String, Object>();
        params.put('lstAuthCodeIdME',input.get('responseCode'));
        System.debug(params);
        Flow.Interview invokeIdMEFlow = new Flow.Interview.InvokeIdME(params);
        invokeIdMEFlow.start();

    }    
}