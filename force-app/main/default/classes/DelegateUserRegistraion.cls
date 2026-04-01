/***********************************************************************
* @Name        : DelegateUserRegistraion 
* @DESCRIPTION : This class will hanldle the Portal User Registration.
* @AUTHOR      : Sivaprasad G  
* @DATE        :  07/22/2022 
*
*
* MODIFICATION LOG:
* DEVELOPER                         DATE                               DESCRIPTION
* -------------------------------------------------------------------------------------- 
* Sivaprasad G                     07/22/2022                           Initial Copy

***********************************************************************/
global  with Sharing class DelegateUserRegistraion implements omnistudio.VlocityOpenInterface,Callable 
{
    /** @description Implements Callable interface for external method invocation */
    Public Object call(String action, Map<String, Object> args) {
        
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        
        return invokeMethod(action, input, output, options);
    }    
    
    /** @description Routes method calls based on method name */
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        if(methodName.equals(label.CreateUserLabel)){
            CreateUser(input,output,options);
        }
           
        return true;         
    }
    
    /** @description Creates portal users asynchronously using queueable job */
    public boolean CreateUser (Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        String  classname ='DelegateUserRegistraion';
        String errorType ='Error';
        Savepoint sp = null;
        try {
            sp = Database.setSavepoint();
            Map<String,Object> demographics = (Map<String,Object>) input.get(label.STEP1Label);
            String email =String.valueOf(demographics.get(label.PEmailLabel));
            String firstName =String.valueOf(demographics.get(label.FNameLabel));
            String lastName =String.valueOf(demographics.get(label.LNameLabel));
            String lang =String.valueOf(demographics.get(label.preferLangLabel));
            String accountId=String.valueOf(demographics.get(label.AccountIdLabel));
            string portaluserId = null;
            if(test.isRunningTest()){
                portaluserId = String.valueOf(demographics.get(label.portalUserIdLabel));
            }
           
            if(string.isNotBlank(email) && string.isNotBlank(firstName) && string.isNotBlank(lastName) &&string.isNotBlank(lang)){
                 System.enqueuejob(new ERAPPortalContactUserHandler (firstName,lastName,email,lang,accountId,portaluserId));
            }         
          }
        catch(Exception ex) {
             output.put('UserError', ex.getMessage());
             CreateLogMessage.logMessageRecord('CreateUser', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            Database.rollback(sp);
            return false;
        }
        return true;     
      }
  
}