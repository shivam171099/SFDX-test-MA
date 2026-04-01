global with Sharing class LightningLoginFormController {
    private static String recaptchaSecretKey = Label.GOOGLE_KEY;

    public LightningLoginFormController() {
        
    }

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
            system.debug('inside exception'+ex);
            return ex.getMessage();            
        }
    }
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

    private static boolean validateRecaptcha ( String recaptchaResponse){
        
        Boolean recaptchaApproved = false;
        string payload= 'secret=' + recaptchaSecretKey + '&response=' + recaptchaResponse;
        system.debug('payload'+payload);
        String response =   CommonCallout.callout(payload, 'GOOGLE_API');
       Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response);
        system.debug('result'+result);

            if (result.containsKey('success') && result.get('success') == true) {
                 recaptchaApproved = true;
            } else {
                recaptchaApproved = false;
            }
        return recaptchaApproved;
    }
   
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
            system.debug('inside exception'+ex);
            string error='apex exception'+ ex.getMessage();
            return error;            
        }
        
    }

    @AuraEnabled
    public static String eaRegister(Account account, Contact contact, User user, String recaptchaResponse) {
        try {
            String message = '';   
            boolean validate = validateRecaptcha(recaptchaResponse);
            if(validate){
            String userCreationKey = ERAPLoginController.createUserforRAFTnEA(account, contact, user);
            if(userCreationKey == 'User Created') {
                 message = 'An email verification has been sent to the provided email address';
            } else {
                 message = userCreationKey; 
            }
             return message;
            } else {
             return 'We could not verify your recaptcha challenge. Please try again.';
            } 
        } catch (Exception ex) {
            system.debug('inside exception'+ex);
            string error='apex exception'+ ex.getMessage();
            return error;      
        }
    }

    @AuraEnabled
    public static Boolean getIsUsernamePasswordEnabled() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getUsernamePasswordEnabled();
    }

    @AuraEnabled
    public static Boolean getIsSelfRegistrationEnabled() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getSelfRegistrationEnabled();
    }

    @AuraEnabled
    public static String getSelfRegistrationUrl() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        if (authConfig.getSelfRegistrationEnabled()) {
            return authConfig.getSelfRegistrationUrl();
        }
        return null;
    }

    @AuraEnabled
    public static String getForgotPasswordUrl() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getForgotPasswordUrl();
    }
    
    @TestVisible
    private static Auth.AuthConfiguration getAuthConfig(){
        Id networkId = Network.getNetworkId();
        Auth.AuthConfiguration authConfig = new Auth.AuthConfiguration(networkId,'');
        return authConfig;
    }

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
 @AuraEnabled
  public static Map<string,string> getPickListValueDynamically(string customObjInfo, string selectPicklistApi){ 
     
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
}
     @AuraEnabled
     public static  Map<string,string> getEmailDomains(){
    
        Map<string,string> EmailDomainsMap=new  Map<string,string>();
        Map<String, ERAP_Domain__mdt> mapDomains = ERAP_Domain__mdt.getAll();
        if(mapDomains!=null){
        for(String domainName: mapDomains.keySet()){
       
            EmailDomainsMap.put(mapDomains.get(domainName).Label, mapDomains.get(domainName).Domain_Name__c);
        
        }
        }
        return EmailDomainsMap;
    }
    
  
}