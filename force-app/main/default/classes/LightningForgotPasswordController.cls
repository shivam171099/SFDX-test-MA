global with Sharing class LightningForgotPasswordController {
    private static String recaptchaSecretKey = Label.GOOGLE_KEY;
    public LightningForgotPasswordController() {

    }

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
    
     private static boolean validateRecaptcha ( String recaptchaResponse){
        
        Boolean recaptchaApproved = false;
        string payload= 'secret=' + recaptchaSecretKey + '&response=' + recaptchaResponse;
        
        String response =   CommonCallout.callout(payload, 'GOOGLE_API');
       Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response);
      

            if (result.containsKey('success') && result.get('success') == true) {
                 recaptchaApproved = true;
            } else {
                recaptchaApproved = false;
            }
        return recaptchaApproved;
    }
}