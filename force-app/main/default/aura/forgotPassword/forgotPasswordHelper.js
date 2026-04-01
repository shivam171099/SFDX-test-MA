({
    qsToEventMap: {
        'expid'  : 'e.c:setExpId'
    },
    
    handleForgotPassword: function (component, event, helpler) {
        
        let  recaptchaResponse= component.get('v.recaptchaResponse');
        let username = component.find("username").get("v.value");
        let checkEmailUrl = component.get("v.checkEmailUrl");
         
        let action = component.get("c.forgotPassword");
        action.setParams({username:username, checkEmailUrl:checkEmailUrl, recaptchaResponse:recaptchaResponse});
        action.setCallback(this, function(a) {
            
             document.dispatchEvent(new Event("grecaptchaReset"));
   
             let rtnValue = a.getReturnValue();
             
          if (rtnValue != null && rtnValue.startsWith('Check the email') ) {
                component.set("v.successMessage", rtnValue);
                component.set("v.showError", false);
               
            }
            else{
                component.set("v.errorMessage", rtnValue);
                
                component.set("v.showError", true);
                
            }
        });
        $A.enqueueAction(action);
    
    },

    setBrandingCookie: function (component, event, helpler) {
        let expId = component.get("v.expid");
        if (expId) {
            let action = component.get("c.setExperienceId");
            action.setParams({expId:expId});
            action.setCallback(this, function(a){ });
            $A.enqueueAction(action);
        }
    }
})