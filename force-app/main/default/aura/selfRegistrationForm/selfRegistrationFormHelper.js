({ 
    handleLogin: function (component, event, helpler) {
        
        
        var firstName = component.get('v.firstNameValue');
        var lastName = component.get('v.lastNameValue');
        var email = component.get('v.emailValue');
        var confirmemail = component.get('v.confirmEmailValue'); 
        var  recaptchaResponse= component.get('v.recaptchaResponse');
        var  SelectedUserType = component.get('v.SelectedUserType');
        var  SelectedOperateType = component.get('v.SelectedOperateType');
        var  SelectedLicenseType = component.get('v.SelectedLicenseType');
        var  selectedLanguage = component.get('v.Language');
        var  selectedDOB = component.get('v.dobValue');
        var  ssn = component.get('v.ssnValue');
        var validateData=true;
        var validateDataformat=true;
        var  selectedOrganization='';
        var Organizationvalue= component.get('v.Organization');
        if(Organizationvalue!=null && Organizationvalue!='' && Organizationvalue!=undefined){
            selectedOrganization=Organizationvalue;
        }
        else{
            selectedOrganization='';
        }
        
        
        var NameErrors = $A.get("$Label.c.Nameformat"); 
        var EmailMatchErrors = $A.get("$Label.c.EmailMatchMessage");  
        
        var orgDomainsMap = component.get('v.OrgDomainList');
        
        
        if(firstName==null || firstName=='' || firstName==undefined && !regName.test(regName) ){
            
            var inputCmpfn= component.find("firstname");
            
            validateData=false;
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.FirstNameErrorMessage")); 
            
            
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }   
        if(lastName==null || lastName=='' ||lastName==undefined){
            validateData=false;
            var inputCmpfn= component.find("lastname");
            inputCmpfn.setCustomValidity($A.get("$Label.c.LastNameErrorMessage")); 
            
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        let length = lastName.length;
        if(lastName!=null && lastName!='' && lastName!=undefined && length < 2 ){
            
            
            validateData=false;
            var inputCmpfn= component.find("lastname");
            inputCmpfn.setCustomValidity($A.get("Your entry is too short.")); 
            
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        if(SelectedUserType == 'Tenant'){
            if($A.util.isEmpty(selectedDOB) || $A.util.isUndefinedOrNull(selectedDOB) || !component.get('v.validdob')){
                validateData=false;
                var inputCmpdob= component.find("dob");
                inputCmpdob.focus();
                inputCmpdob.reportValidity();
            }
            if(component.find("noSSN").get("v.checked") == false){
                if($A.util.isEmpty(ssn) || $A.util.isUndefinedOrNull(ssn) || !component.get('v.validssn')){
                    validateData=false;
                    var inputCmpssn= component.find("SSN");
                    inputCmpssn.focus();
                    inputCmpssn.reportValidity();
                }
            }
        }
        
        if(email==null || email=='' || email==undefined){
            
            var inputCmpfn= component.find("email");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.EmailErrorMessage")); 
            
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
            
            validateData=false;
        }
        if(confirmemail==null || confirmemail=='' || confirmemail==undefined){
            
            var inputCmpfn= component.find("confirmemail");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.EmailConfirmationErrorMessage")); 
            
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
            validateData=false;
            
        }
        
        if(email!=confirmemail && confirmemail!=null && confirmemail!='' && confirmemail!=undefined ){
            
            var inputCmpfn= component.find("confirmemail");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.EmailConfirmationErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        
        
        
        if(selectedLanguage==null || selectedLanguage=='' || selectedLanguage==undefined || selectedLanguage=='None' ){
            
            validateData=false;
            
            var inputCmpfn= component.find("languageId");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.LanguageErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        
        if(SelectedUserType==null || SelectedUserType=='' || SelectedUserType==undefined){
            
            validateData=false;
            
            var inputCmpfn= component.find("userType");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.RoleErrorMessage"));
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        
        if((SelectedOperateType==null || SelectedOperateType=='' || SelectedOperateType==undefined) && (SelectedUserType!=null && SelectedUserType!='' && SelectedUserType!=undefined && (SelectedUserType=='Landlord/Owner' || SelectedUserType=='Property Manager'))){
            
            validateData=false;
            
            var inputCmpfn= component.find("operateType");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.OperateTypeErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        
        if(SelectedUserType!=null && SelectedUserType!='' && SelectedUserType!=undefined && SelectedUserType=='EA Shelter Provider/EA Diversion Worker' &&(selectedOrganization==null || selectedOrganization=='' || selectedOrganization==undefined) ){
            validateData=false;
            
            var inputCmpfn= component.find("organizationPicklist");
            
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.organizationErrorMessage"));
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
            
            
            var orgDomainsMap = component.get('v.OrgDomainList');
            
            
        }
        
        if(component.get('v.emailValue')!=null && !$A.util.isEmpty(component.get('v.Organization')) && !$A.util.isUndefined(component.get('v.Organization'))){
            var inputCmpEmail= component.find("email");    
            let emailDomainVal = component.get('v.emailValue');
            let getDomain = emailDomainVal.substring(emailDomainVal.indexOf('@') + 1);       
            var validateEmailDomain=true;
            for(let key of orgDomainsMap.keys()){
                
                if(orgDomainsMap[key].key!=null  && orgDomainsMap[key].value!=null && orgDomainsMap[key].value==getDomain && component.get('v.Organization')== orgDomainsMap[key].key ){
                    
                    validateEmailDomain=false;
                }
                
            }
            if(validateEmailDomain){
                inputCmpEmail.focus();
                inputCmpEmail.setCustomValidity($A.get("$Label.c.Invalid_Email_Domain")); 
                inputCmpEmail.reportValidity();
            }
            else{
                inputCmpEmail.focus();
                inputCmpEmail.setCustomValidity(''); 
                inputCmpEmail.reportValidity();
            }
        }  
        
        
        
        
        
        var regName = /^[a-zA-Z+.+\s+\-+'\'']+$/;
        
        if(validateData && firstName!=null && firstName!='' &&  firstName!=undefined && !regName.test(firstName) ){
            
            validateDataformat=false;
            var inputCmpfn= component.find("firstname");
            
            inputCmpfn.setCustomValidity($A.get("$Label.c.Nameformat"));
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();   
        }
        
        
        if(validateData && lastName!=null && lastName!='' &&  lastName!=undefined && !regName.test(lastName))
        {
            
            validateDataformat=false;
            var inputCmpln= component.find("lastname");
            
            inputCmpln.setCustomValidity($A.get("$Label.c.Nameformat"));
            inputCmpln.showHelpMessageIfInvalid();
            inputCmpln.focus();
            inputCmpln.reportValidity();   
        }
        
        if(validateData && validateDataformat ){
            var action = component.get("c.register");
            if(SelectedUserType == 'Tenant'){
                action.setParams({firstName:firstName, lastName:lastName,recaptchaResponse:recaptchaResponse,email:email,confirmEmail:confirmemail,userType:SelectedUserType,operateType:SelectedOperateType,communityPlusUser:SelectedLicenseType,language:selectedLanguage,organization:selectedOrganization,dateOfBirth:selectedDOB,ssn:ssn});
            }
            else{
                action.setParams({firstName:firstName, lastName:lastName,recaptchaResponse:recaptchaResponse,email:email,confirmEmail:confirmemail,userType:SelectedUserType,operateType:SelectedOperateType,communityPlusUser:SelectedLicenseType,language:selectedLanguage,organization:selectedOrganization});
            }
            
            
            action.setCallback(this, function(a){
                
                document.dispatchEvent(new Event("grecaptchaReset"));
                
                var rtnValue = a.getReturnValue();
                
                
                if ((rtnValue.startsWith('We have sent')) ) {
                    component.set("v.successMessage",rtnValue);
                    component.set("v.showLogin",false);
                    
                    
                    component.set("v.showError",false);
                    component.set("v.showSuccessMessage",true);
                    
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "message": "The user has been created successfully.",
                        duration:' 9000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                        
                    });
                    toastEvent.fire();
                }
                else{
                    component.set("v.errorMessage",rtnValue);
                    
                    component.set("v.showError",true);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message:rtnValue,
                        duration:' 9000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                }
            });
            $A.enqueueAction(action);
        }
    },
    
    
    getUserOrganization: function (component, event, helpler) {
        
        var action = component.get("c.getPickListValueDynamically");
        
        action.setParams({customObjInfo:'Account', selectPicklistApi:'WhichOrganizationDoYouWorkFor__c'});
        action.setCallback(this, function(a){
            
            var rtnValue = a.getReturnValue();
            
            if (rtnValue!=null) {
                
                var OrganizationMap = [];
                /*Replaced var with let- Added as part of review now fix:Sunitha*/
                for(let key in rtnValue){
                    
                    OrganizationMap.push({ value: rtnValue[key], label: key });
                }
                
                component.set("v.companyNames", OrganizationMap);
                
                component.set("v.showError",false);
            }
            else{
                component.set("v.errorMessage",rtnValue);
                component.set("v.showError",true);
            }
        });
        $A.enqueueAction(action);
    },
    getUserLanguages: function (component, event, helpler) {
        
        var action = component.get("c.getPickListValueDynamically");
        
        
        action.setParams({customObjInfo:'User', selectPicklistApi:'Language__c'});
        
        
        action.setCallback(this, function(a){
            
            var rtnValue = a.getReturnValue();
            
            console.log(rtnValue);
            if (rtnValue!=null) {
                
                var languageMap = [];
                /*Replaced var with let- Added as part of review now fix:Neha*/
                for(let key in rtnValue){
                    
                    languageMap.push({ value: rtnValue[key], label: key });
                }
                
                component.set("v.languagesList", languageMap);
                
                component.set("v.showError",false);
            }
            else{
                component.set("v.errorMessage",rtnValue);
                component.set("v.showError",true);
            }
        });
        $A.enqueueAction(action);
    },
    getOrgEmailDomains: function (component, event, helpler) {
        
        var action = component.get("c.getEmailDomains");
        
        action.setCallback(this, function(a){
            
            var rtnValue = a.getReturnValue();
            
            console.log(rtnValue);
            if (rtnValue!=null) {
                
                var orgDomainMap = [ ];
                //var orgDomainMap = new Map();
                /*Replaced var with let- Added as part of review now fix:Neha*/
                for(let key in rtnValue){
                    
                    orgDomainMap.push({key: key, value: rtnValue[key]});
                    
                }
                
                component.set("v.OrgDomainList", orgDomainMap);
                
                component.set("v.showError",false);
            }
            else{
                
                component.set("v.showError",true);
            }
        });
        $A.enqueueAction(action);
    },
})