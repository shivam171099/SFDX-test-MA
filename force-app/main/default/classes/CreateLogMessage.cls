public with sharing class CreateLogMessage {
    public static void logMessageRecord(String methodName,String className,String errorMessage,String errorType)
    {
        Schema.DescribeSObjectResult logObjAccessCheck = LOG_LogMessage__c.sObjectType.getDescribe();
        
        if(logObjAccessCheck.isCreateable()){
        LOG_LogMessage__c newlog =  new LOG_LogMessage__c();
        newlog.LOG_Source__c = className;
        newlog.LOG_Source_Function__c = methodName;
        newlog.LOG_Stack_Trace__c = className + ' : ' + methodName + ' ' + errorMessage;
        newlog.LOG_Message__c = errorMessage;
        newlog.LOG_Debug_Level__c = errorType;
        insert newlog;
      }
    }
}