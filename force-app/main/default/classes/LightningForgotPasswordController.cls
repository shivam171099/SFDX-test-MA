/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  LightningForgotPasswordController
* @DESCRIPTION  :  Allows user to reset the password
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
global with Sharing class LightningForgotPasswordController {
    private static String recaptchaSecretKey = Label.GOOGLE_KEY;
    
    //Controller
    public LightningForgotPasswordController() {
        
    }
    
    /** 
* Checks recaptcha response and username is valid or not
* If valid sends email to reset the password
**/
    @AuraEnabled
    public static String forgotPassword(String username, String checkEmailUrl,string recaptchaResponse) {
        try {
            
            boolean validate = false;
            validate = validateRecaptcha(recaptchaResponse);
            
            
            if(validate){
                Site.forgotPassword(username);
                ApexPages.PageReference checkEmailRef = new PageReference(checkEmailUrl);
                if(!Site.isValidUsername(username)) {
                    return Label.Site.invalid_email;
                }
                aura.redirect(checkEmailRef);
                // return null;
            }else 
            {
                validate =false;
                return 'We could not verify your recaptcha challenge. Please try again.';
            }
            
            return null;
        }
        catch (Exception ex) {
            return ex.getMessage();
        }
    }
    
    /* Sets the Experience ID for the current Site context.*/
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
    
    /* Validates recaptcha resonse is success or not*/
    private static boolean validateRecaptcha ( String recaptchaResponse){
        
        Boolean recaptchaApproved = false;
        string payload= 'secret=' + recaptchaSecretKey + '&response=' + recaptchaResponse;
        
        String response;
        if (!Test.isRunningTest() ) {
            response =   CommonCallout.callout(payload, 'GOOGLE_API');
        }else{
            response ='{"success": true}';
        }
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response);
        
        // Mahesh: Removed Useless true checks
        if (result.containsKey('success') && (Boolean)result.get('success')) {
            recaptchaApproved = true;
        } else {
            recaptchaApproved = false;
        }
        return recaptchaApproved;
    }
}