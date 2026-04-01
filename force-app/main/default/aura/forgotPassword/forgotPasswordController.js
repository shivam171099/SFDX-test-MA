({
    handleForgotPassword: function (component, event, helpler) {
       
        helpler.handleForgotPassword(component, event, helpler);
      
    },
    onKeyUp: function(component, event, helpler){
    //checks for "enter" key
        if (event.getParam('keyCode')===13) {
            helpler.handleForgotPassword(component, event, helpler);
        }
    },
    
    setExpId: function (component, event, helper) {
        let expId = event.getParam('expid');
        if (expId) {
            component.set("v.expid", expId);
        }
        helper.setBrandingCookie(component, event, helper);
    },

    initialize: function(component, event, helper) {
       
        
         document.addEventListener("grecaptchaVerified", function(e) {
            component.set('v.recaptchaResponse',  e.detail.response);
            let myButton = component.find("submitButton");
            myButton.set('v.disabled', false);
        });
        
        document.addEventListener("grecaptchaExpired", function() {
            let myButton = component.find("submitButton");
            myButton.set('v.disabled', true);
        }); 
             
        $A.get("e.siteforce:registerQueryEventMap").setParams({"qsToEvent" : helper.qsToEventMap}).fire();
    },
 onRender: function (component, event, helper){ 
        document.dispatchEvent(new CustomEvent("grecaptchaRender", { "detail" : { element: 'recaptchaCheckbox'} }));
    },
})