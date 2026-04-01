({
    initialize: function(component, event, helper) {
        debugger;
        
        document.addEventListener("grecaptchaVerified", function(e) {
            component.set('v.recaptchaResponse', e.detail.response);
            let myButton = component.find("submitButton");
            myButton.set('v.disabled', false);
        });
        
        document.addEventListener("grecaptchaExpired", function() {
            component.set('v.recaptchaResponse', 'Expired');
            let myButton = component.find("submitButton");
            myButton.set('v.disabled', true);
        }); 
         component.set('v.SelectedUserType','Landlord Advocate');
        helper.getUserOrganization(component, event, helper);
        helper.getUserLanguages(component, event, helper);
        helper.getOrgEmailDomains(component, event, helper);
    },
    
    onRender: function (component, event, helper){ 
        document.dispatchEvent(new CustomEvent("grecaptchaRender", { "detail" : { element: 'recaptchaCheckbox'} }));
    },
    handleLogin: function (component, event, helpler) {
        helpler.handleLogin(component, event, helpler);
    },
    onKeyUp: function(component, event, helpler){
        
        //checks for "enter" key
        if (event.getParam('keyCode')===13) {
            helpler.handleLogin(component, event, helpler);
        }
    },
    valueChangedFirstName : function(component, event, helper) {
        var selectedValue=  event.getSource().get("v.value");  
        if(!$A.util.isEmpty(selectedValue) && !$A.util.isUndefined(selectedValue)){
            component.set('v.firstNameValue',selectedValue);
            var inputCmpfn= component.find("firstname");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    
    valueChangedLastName : function(component, event, helper) {
        var selectedValue=  event.getSource().get("v.value");
        if(!$A.util.isEmpty(selectedValue) && !$A.util.isUndefined(selectedValue)){
            
            component.set('v.lastNameValue',selectedValue);
            var inputCmpfn= component.find("lastname");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    
    
    valueChangedEmail : function(component, event, helper) {
        
        var cmpEvent = component.getEvent("validateEmail"); 
        
        cmpEvent.setParams({"email" :'' }); 
        
        cmpEvent.fire(); 
        var selectedValue=  event.getSource().get("v.value");
        
        
        if(!$A.util.isEmpty(selectedValue) && !$A.util.isUndefined(selectedValue)){
            
            component.set('v.emailValue',selectedValue);
            var inputCmpfn= component.find("email");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
        
    },
    
    
    valueChangedConfirmEmail : function(component, event, helper) {
        var emaileventvalue = event.getParam("email"); 
        var EmailMatchError = $A.get("$Label.c.EmailMatchMessage");  
        var inputCmp= component.find("confirmemail");
        var confirmEmailval=inputCmp.get("v.value");
        
        var inputCmp2= component.find("email");
        var emailvalue=inputCmp2.get("v.value");
        
        if(!$A.util.isEmpty(confirmEmailval) && !$A.util.isUndefined(confirmEmailval)){
            
            component.set('v.confirmEmailValue',confirmEmailval);
            var inputCmpfn= component.find("confirmemail");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
        // Fixed Review Now Violation : Mahesh
        if(confirmEmailval!==component.get('v.emailValue')){
            
            inputCmp.setCustomValidity(EmailMatchError); 
            inputCmp.reportValidity();
            
        }
        else{
            component.set('v.confirmEmailValue',confirmEmailval); 
            EmailMatchError='';
            inputCmp.setCustomValidity(EmailMatchError); 
            inputCmp.reportValidity();
            inputCmp2.setCustomValidity(EmailMatchError); 
        }
        
    },
    changeLang : function(component, event, helper) {
        
        var selectedValue=  event.getSource().get("v.value");
        
        if(!$A.util.isEmpty(selectedValue) && !$A.util.isUndefined(selectedValue)){
            
            component.set('v.langNameValue',selectedValue);
            var inputCmpfn= component.find("languageId");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
        
    },
    handleLicenseChange : function(component, event, helper) {
        
        var selectedValue=  event.getSource().get("v.value");
        
        
        if(!$A.util.isEmpty(selectedValue) && !$A.util.isUndefined(selectedValue)){
            
            component.set('v.SelectedLicenseType',selectedValue);
            var inputCmpfn= component.find("languageSelect");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    handleOperateChange : function(component, event, helper) {
        
        var selectedValue=  event.getSource().get("v.value");
        
        if(!$A.util.isEmpty(selectedValue) && !$A.util.isUndefined(selectedValue)){
            
            component.set('v.SelectedOperateType',selectedValue);
            var inputCmpfn= component.find("operateType");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
        
    },
    
    
    
    handleChange: function (component, event) {
        component.set('v.selectedOrganization','');
        
        var changeValue = event.getParam("value");
        
        if(!$A.util.isEmpty(changeValue) && !$A.util.isUndefined(changeValue)){
            
            component.set('v.SelectedUserType',changeValue);
            var inputCmpfn= component.find("userType");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
        // Fixed Review Now Violation : Mahesh
        if(changeValue==='Landlord/Owner' || changeValue==='Property Manager')
        {  
            component.set('v.showUserTypes',true);
            component.set('v.showOrg',false);
            
        }
        else if(changeValue==='EA Shelter Provider/EA Diversion Worker'){
            component.set('v.showOrg',true);
            component.set('v.showUserTypes',false);
            
        }
        
            else{
                component.set('v.showOrg',false);
                component.set('v.showUserTypes',false);
                
                changeValue='';
            }
    },
    handleOrganizationChange: function (component, event) {
        
        var changeValue= component.find("organizationPicklist").get("v.value");
        // Fixed Review Now Violation: Mahesh
        if(!$A.util.isEmpty(changeValue) && !$A.util.isUndefined(changeValue) && changeValue!=='None'){
            
            component.set('v.Organization',changeValue);
            var inputCmpfn= component.find("organizationPicklist");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    handleChangeLang: function (component, event) {
        
        
        var changeValue= component.find("languageId").get("v.value");
        // Fixed Review Now Violation : Mahesh
        if(!$A.util.isEmpty(changeValue) && !$A.util.isUndefined(changeValue) && changeValue!=='None'){
            
            component.set('v.Language',changeValue);
            var inputCmpfn= component.find("languageId");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    
})