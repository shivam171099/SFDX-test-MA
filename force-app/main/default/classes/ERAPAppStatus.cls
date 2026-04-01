// Class called from omnistudio to return users account type
public with sharing class ERAPAppStatus implements omnistudio.VlocityOpenInterface 
{
    // invokable method from Omnistudio.
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        
         CreateLogMessage.logMessageRecord('invokeMethod', 'ERAPAppStatus', 'In the method', 'ERROR'); //TBR
        
        if(methodName.equals('apptype')) {
            User usr = [Select Account.Type From User Where Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
            output.put('type',usr.Account.Type);
            output.put('tyadrVal',true);            
                     
        } 
      
        return true;
          }
    }