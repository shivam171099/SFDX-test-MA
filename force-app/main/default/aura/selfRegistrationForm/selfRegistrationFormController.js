({
    initialize: function(component, event, helper) {
        //debugger;
        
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
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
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
        component.set('v.showDOBandSSN',false);
        component.set('v.showUserTypes',false);
        component.set('v.showOrg',false);
        var changeValue = event.getParam("value");
        
        if(!$A.util.isEmpty(changeValue) && !$A.util.isUndefined(changeValue)){
            
            component.set('v.SelectedUserType',changeValue);
            var inputCmpfn= component.find("userType");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        if(changeValue==='Landlord/Owner' || changeValue==='Property Manager')
        {  
            component.set('v.showUserTypes',true);
            component.set('v.showOrg',false);
            
        }
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        else if(changeValue==='EA Shelter Provider/EA Diversion Worker'){
            component.set('v.showOrg',true);
            component.set('v.showUserTypes',false);
            
        }
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        else if(changeValue==='Tenant'){
            component.set('v.showDOBandSSN',true);
            component.set('v.dobValue', '');
            component.set('v.ssnValue', '');
            component.set('v.SSNrequired', '');
            component.set('v.disableSSN',false);
            }
        else{
            component.set('v.showOrg',false);
            component.set('v.showUserTypes',false);
            changeValue='';
            }
    },
    handleOrganizationChange: function (component, event) {
        
        var changeValue= component.find("organizationPicklist").get("v.value");
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        if(!$A.util.isEmpty(changeValue) && !$A.util.isUndefined(changeValue) && changeValue!=='None'){
            
            component.set('v.Organization',changeValue);
            var inputCmpfn= component.find("organizationPicklist");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    handleChangeLang: function (component, event) {
        
        
        var changeValue= component.find("languageId").get("v.value");
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        if(!$A.util.isEmpty(changeValue) && !$A.util.isUndefined(changeValue) && changeValue!=='None'){
            
            component.set('v.Language',changeValue);
            var inputCmpfn= component.find("languageId");
            inputCmpfn.setCustomValidity("");
            inputCmpfn.reportValidity();
            
        }
    },
    
    handleSSNcheckboxchange: function (component, event) {
        var changedValue= component.find("noSSN").get("v.checked");
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        if(changedValue === true){
            component.set('v.SSNrequired',false);
            component.set('v.disableSSN',true);
            var inputCmpssn= component.find("SSN");
            component.set("v.ssnValue",'');
            inputCmpssn.setCustomValidity("");
            inputCmpssn.reportValidity();
        }
        else{
            component.set('v.SSNrequired',true);
            component.set('v.disableSSN',false);
        }
    },
    
    valueChangedDateofBirth : function (component, event,helpler) {
        component.set("v.dobValue", component.find("dob").get("v.value"));
        
        var inputCmpdob= component.find("dob");
        inputCmpdob.setCustomValidity('') ;
        var chckvalididty = inputCmpdob.get("v.validity");
        if(!chckvalididty.valid){
            inputCmpdob.setCustomValidity($A.get("$Label.c.ERR03"));
        }
        inputCmpdob.reportValidity();
        
        if(chckvalididty.valid){
            if(!$A.util.isEmpty(component.find("dob").get("v.value")) || !$A.util.isUndefinedOrNull(component.find("dob").get("v.value"))){
                var todayformatted = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
                var dateofbirth = component.get("v.dobValue");
                var birthyear = Number(dateofbirth.substring(0, 4));
                var today = new Date();
                var year = today.getFullYear();
                var Age = year-birthyear;
                
                if(dateofbirth > todayformatted ){
                    inputCmpdob.setCustomValidity($A.get("$Label.c.ERR04"));
                    inputCmpdob.showHelpMessageIfInvalid();
                    inputCmpdob.focus();
                    inputCmpdob.reportValidity();
                    component.set("v.validdob",false);
                }
                else if(Age < 16 || Age > 116){
                    inputCmpdob.setCustomValidity($A.get("$Label.c.ERR003"));
                    inputCmpdob.showHelpMessageIfInvalid();
                    inputCmpdob.focus();
                    inputCmpdob.reportValidity();
                    component.set("v.validdob",false);
                }
                    else{
                        inputCmpdob.setCustomValidity("");
                        inputCmpdob.reportValidity();
                        component.set("v.validdob",true);
                    }
            }
            else{
                inputCmpdob.setCustomValidity("");
                inputCmpdob.reportValidity();
                component.set("v.validdob",false);
            }
        } 
    },
    
    valueChangedSSN : function (component, event) {
        component.set("v.ssnValue", component.find("SSN").get("v.value"));
        
        var changedValue = component.get("v.ssnValue");
        var regName = /^[0-9]*$/;
        var inputCmpssn= component.find("SSN");
        var regSSNValidation = /(\d)\1{8}|^123456789$/;
        /*Replaced "==" and "!=" with "===" and "!==" - Added as part of review now fix:Sunitha*/
        if(changedValue === '' || changedValue === null){
            inputCmpssn.setCustomValidity("");
            inputCmpssn.reportValidity();
            component.set("v.validssn",false);
        }
        else if(regSSNValidation.test(changedValue)){
            console.log('new regex test');
            inputCmpssn.setCustomValidity($A.get("$Label.c.ERR02"));
            inputCmpssn.showHelpMessageIfInvalid();
            inputCmpssn.focus();
            inputCmpssn.reportValidity();
            component.set("v.validssn",false);
        }
        else if(!regName.test(changedValue) || changedValue.length < 9){
            inputCmpssn.setCustomValidity($A.get("$Label.c.ERR02"));
            inputCmpssn.showHelpMessageIfInvalid();
            inputCmpssn.focus();
            inputCmpssn.reportValidity();
            component.set("v.validssn",false);
        }
            else{
                inputCmpssn.setCustomValidity("");
                inputCmpssn.reportValidity();
                component.set("v.validssn",true);
            } 
    },

    // handleOnKeyDown : function (component, event){
    //     component.set("v.ssnValue", component.find("SSN").get("v.value"));
        
    //     var changedValue = component.get("v.ssnValue");

    //     console.log(changedValue);
    // },
})