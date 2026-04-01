/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  LightningLoginFormController 
* @DESCRIPTION  :  
* @AUTHOR       :  Salesforce Admin1  
* @DATE         :  10/27/2022
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
global with Sharing class LightningLoginFormController {
    private static String recaptchaSecretKey = Label.GOOGLE_KEY;
    /*Constructor for LightningLoginFormController - Added as part of review now fix:Sunitha*/
    public LightningLoginFormController() {
        
    }

    /*Redirects the user to the page specified by the login result. - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static String login(String username, String password, String startUrl, String recaptchaResponse) {
        try{
            boolean validate = false;
            validate = validateRecaptcha(recaptchaResponse);
            if(validate){
             ApexPages.PageReference lgn = Site.login(username, password, startUrl);
            aura.redirect(lgn);
               
            return null;
            }else 
            {
                validate =false;
                return 'We could not verify your recaptcha challenge. Please try again.';
            }
        }
        catch (Exception ex) {
            return ex.getMessage();            
        }
    }
    /* Validates user input fields - Added as part of review now fix:Sunitha*/
    @TestVisible
    private static String inputValidation(String firstName,String lastName,String email,String confirmEmail){
        String errorMessage;
        
        try{            
          
            if(email != confirmEmail){
              
                errorMessage = label.EmailMatchMessage;
              return errorMessage;
            }
            errorMessage = 'No Error';
            return errorMessage;
            
        }catch(exception ex){
          
            errorMessage = 'Unable to create user';
             return errorMessage;
        }
    }
    /* Validates the provided reCAPTCHA response - Added as part of review now fix:Sunitha*/
    private static boolean validateRecaptcha ( String recaptchaResponse){
        
        Boolean recaptchaApproved = false;
        string payload= 'secret=' + recaptchaSecretKey + '&response=' + recaptchaResponse;
        String response =   CommonCallout.callout(payload, 'GOOGLE_API');
       	Map<String, Object> result = new Map<String, Object> ();
        if(test.isrunningtest()){
            result.put('success',true);
        } else {
           result = (Map<String, Object>) JSON.deserializeUntyped(response);
        }
               // Reviw Now Fix:Removed if true & else block Mahesh 10/3
            recaptchaApproved = (result.containsKey('success') && result.get('success') == true); 
        return recaptchaApproved;
    }
   /* Registers a user with the provided input details - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static String register(String firstName,String lastName,String recaptchaResponse,String email,String confirmEmail,string userType,String operateType,string language,string organization,date dateOfBirth, string ssn){
        
   
        try{
            String message = '';            
            String validation = inputValidation(firstName,lastName,email,confirmEmail);
            if(validation == 'No Error'){
            boolean validate = validateRecaptcha(recaptchaResponse);
            if(validate){
             String userCreationKey = ERAPLoginController.createUserforERAP(firstName,lastName,email,userType,operateType,language,organization,dateOfBirth,ssn);
                if(userCreationKey == 'User Created')
               {
                                      
                  message = 'We have sent you a link to change your password and access your account to your email ID '+  String.valueOf(email);
               }
                else{
                    message = userCreationKey; 
                }
                return message;
            }else{
                
                 return 'We could not verify your recaptcha challenge. Please try again.';
            } 
            }
            else{
                return validation;
            }
         
        }
        catch (Exception ex) {
            string error='apex exception'+ ex.getMessage();
            return error;            
        }
        
    }
 /* Registers a EA user with the provided input details - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static String eaRegister(Account account, Contact contact, User user, String recaptchaResponse) {
        try {
            String message = '';   
            boolean validate = validateRecaptcha(recaptchaResponse);
            if(validate){
            String userCreationKey = ERAPLoginController.createUserforRAFTnEA(account, contact, user);
            if(userCreationKey == 'User Created') {
                 message = label.EmailSentMsgFromUserRegistration;//'An email verification has been sent to the provided email address';
            } else {
                 message = userCreationKey; 
            }
             return message;
            } else {
             return 'We could not verify your recaptcha challenge. Please try again.';
            } 
        } catch (Exception ex) {
            string error='apex exception'+ ex.getMessage();
            return error;      
        }
    }
   /* Checks if Username and password enabled - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static Boolean getIsUsernamePasswordEnabled() {
        try {
            Auth.AuthConfiguration authConfig = getAuthConfig();
            return authConfig.getUsernamePasswordEnabled();
        } catch (AuraHandledException ex) {/*Fixed No Proper Error Handling - Added as part of review now fix:Neha*/
            throw new AuraHandledException('Unable to retrieve authentication configuration: ' + ex.getMessage());
        }
    }
    /* Checks if SelfRegistration is Enabled - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static Boolean getIsSelfRegistrationEnabled() {
        try {
            Auth.AuthConfiguration authConfig = getAuthConfig();
            return authConfig.getSelfRegistrationEnabled();
        } catch (AuraHandledException ex) {/*Fixed No Proper Error Handling - Added as part of review now fix:Neha*/
            throw new AuraHandledException('Unable to retrieve self registration configuration: ' + ex.getMessage());
        }
    }
    /* Retrieves SelfRegistration URL - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static String getSelfRegistrationUrl() {
        try{
        Auth.AuthConfiguration authConfig = getAuthConfig();
        if (authConfig.getSelfRegistrationEnabled()) {
            return authConfig.getSelfRegistrationUrl();
        }
        return null;
        }catch (Exception e) {/*Fixed No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('LightningLoginFormController', 'getSelfRegistrationUrl', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return null;
        }
    }
  /* Retrieves ForgotPassword URL - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static String getForgotPasswordUrl() {
        try{
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getForgotPasswordUrl();
        }catch (Exception e) {/*Fixed No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('LightningLoginFormController', 'getForgotPasswordUrl', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return null;
        }
    }
    /* Retrieves Authentication Configuration - Added as part of review now fix:Sunitha*/
    @TestVisible
    private static Auth.AuthConfiguration getAuthConfig(){
        Id networkId = Network.getNetworkId();
        Auth.AuthConfiguration authConfig = new Auth.AuthConfiguration(networkId,'');
        return authConfig;
    }
    /* Sets the Experience ID for the user - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    global static String setExperienceId(String expId) {
        // Return null if there is no error, else it will return the error message 
        try {
            if (expId != null) {
                Site.setExperienceId(expId);
            }
            return null; 
        } catch (Exception ex) {
            return ex.getMessage();            
        }
    }
    /* Retrieves picklist values - Added as part of review now fix:Sunitha*/
    @AuraEnabled
    public static Map<string,string> getPickListValueDynamically(string customObjInfo, string selectPicklistApi){ 
        try{   
            String objectAPIName = customObjInfo;
            SObjectType sObjType = ((SObject) Type.forName(objectAPIName).newInstance()).getSObjectType();
            SObject Object_name = sObjType.newSObject();
            Schema.DescribeSObjectResult objDescribe = Object_name.getSObjectType().getDescribe();     
            map < String, Schema.SObjectField > customFieldMap = objDescribe.fields.getMap();      
            list < Schema.PicklistEntry > custPickValues = customFieldMap.get(selectPicklistApi).getDescribe().getPickListValues();
           
            Map<string,string> picklistValues=new Map<string,string>();
       
            for (Schema.PicklistEntry myCustPick: custPickValues) {

                picklistValues.put(myCustPick.getLabel(),myCustPick.getValue());
            }
       
    return picklistValues ;
        }catch (Exception e) {/*Fixed No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('LightningLoginFormController', 'getPickListValueDynamically', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return null;
        }
    }
     /* Retrieves email domains - Added as part of review now fix:Sunitha*/
     @AuraEnabled
     public static  Map<string,string> getEmailDomains(){
        Map<string,string> EmailDomainsMap=new  Map<string,string>();
        try{
        Map<String, ERAP_Domain__mdt> mapDomains = ERAP_Domain__mdt.getAll();
        if(mapDomains!=null){
        for(String domainName: mapDomains.keySet()){
       
            EmailDomainsMap.put(mapDomains.get(domainName).Label, mapDomains.get(domainName).Domain_Name__c);
        
        }
        }
        }catch (Exception e) {/*Fixed No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('LightningLoginFormController', 'getEmailDomains', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
        return EmailDomainsMap;
    }
}