/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  CreateLogMessage 
* @DESCRIPTION  :  This class is to test CreateLogMessage
* @AUTHOR       :  Eduardo Marques da Silva 
* @DATE         :  10/27/2022
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
public with sharing class CreateLogMessage {
    
    // Static set to track logged messages and prevent duplicates
    private static Set<String> loggedMessages = new Set<String>();
    
    /*Creates Log Message record -Added as part of review now fix:Sunitha*/
    public static void logMessageRecord(String methodName,String className,String errorMessage,String errorType)
    {
        // Check DML limits to prevent governor limit exceptions
        if (Limits.getDmlStatements() >= 150) {
            // Use System.debug instead of DML when approaching limits
            System.debug(LoggingLevel.ERROR,'LOG: ' + className + '.' + methodName + ': ' + 
                        (errorMessage != null ? errorMessage : 'No error message provided'));
            return;
        }
        
        Schema.DescribeSObjectResult logObjAccessCheck = LOG_LogMessage__c.sObjectType.getDescribe();
        
        if(logObjAccessCheck.isCreateable()){
            // Handle null errorMessage to prevent null pointer exceptions
            String safeErrorMessage = errorMessage != null ? errorMessage : 'No error message provided';
            
            // Create unique key to prevent duplicate logging in same transaction
            String logKey = className + '.' + methodName + ':' + safeErrorMessage;
            
            // Skip if already logged in this transaction (prevents excessive logging in loops)
            if (loggedMessages.contains(logKey)) {
                return;
            }
            
            loggedMessages.add(logKey);
            
            LOG_LogMessage__c newlog =  new LOG_LogMessage__c();
            newlog.LOG_Source__c = className;
            newlog.LOG_Source_Function__c = methodName;
            newlog.LOG_Stack_Trace__c = className + ' : ' + methodName + ' ' + safeErrorMessage;
            newlog.LOG_Message__c = safeErrorMessage;
            newlog.LOG_Debug_Level__c = errorType;
            
            try {
                insert newlog;
            } catch (Exception ex) {
                // Fallback to System.debug if insert fails
                System.debug(LoggingLevel.ERROR,'LOG INSERT FAILED: ' + className + '.' + methodName + ': ' + safeErrorMessage);
            }
        }
    }
}