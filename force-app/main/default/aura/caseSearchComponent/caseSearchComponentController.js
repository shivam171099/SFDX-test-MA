({
    initialize: function(component, event, helper) {
        document.addEventListener("grecaptchaVerified", function(e) {
            component.set('v.recaptchaResponse', e.detail.response);
            //check with dev 
            let myButton = component.find("submitButton");
            myButton.set('v.disabled', false);
            component.set('v.isDisable', false);
        });
        
        document.addEventListener("grecaptchaExpired", function() {
            component.set('v.recaptchaResponse', 'Expired');
            let myButton = component.find("submitButton");
            myButton.set('v.disabled', true);
            component.set('v.isDisable', true);
        }); 
    },
    
    onRender: function (component, event, helper){ 
        document.dispatchEvent(new CustomEvent("grecaptchaRender", { "detail" : { element: 'recaptchaCheckbox'} }));
    },
    handleSubmit: function (component, event, helper) {
        helper.handleSubmit(component, event, helper);
    },
    handleUpload : function (component, event, helper) {
        let caseId = component.find("caseNumber").get("v.value");
        
        //Added by Aniruddha for field validtion DHC-2062, DHC-2070
        let caseNumber = component.find("caseNumber").get("v.value");
        let lastName = component.find("lastName").get("v.value");
        let  recaptchaResponse= component.get('v.recaptchaResponse');
        let validateData=true;
        let inputCmpfn;
        if(caseNumber==null || caseNumber=='' || caseNumber==undefined ){
            inputCmpfn= component.find("caseNumber");
            validateData=false;
            inputCmpfn.setCustomValidity($A.get("$Label.c.CaseNumberErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }   
        if(lastName==null || lastName=='' ||lastName==undefined){
            validateData=false;
            inputCmpfn= component.find("lastName");
            inputCmpfn.setCustomValidity($A.get("$Label.c.LegalBusinessNameErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        if(recaptchaResponse==null || recaptchaResponse=='' ||recaptchaResponse==undefined){
            validateData=false;
            component.set("v.errorMessage", '* We could not verify your recaptcha challenge. Please try again.');
            component.set("v.showError1", true);
        }
        
        if(validateData){
            let action = component.get("c.caseSearchGuest");
            action.setParams({caseNumber:caseNumber, lastName:lastName, recaptchaResponse:recaptchaResponse});
            action.setCallback(this, function(a){
                document.dispatchEvent(new Event("grecaptchaReset"));
                let rtnValue = JSON.parse(a.getReturnValue()); 
                console.log('rtnValue.... >> ' + rtnValue);
                let returnValue = Object.assign({}, rtnValue);
              
                if (rtnValue.length <= 0 || rtnValue == 'No Case Found.') {
                    component.set("v.onLoadPage", false);
                    component.set("v.recordFound", false);
                    component.set("v.showError", true);
                    component.set("v.errorMsg", 'No Case Found.');
                }
                else {
                    let eligibleCaseStatus = $A.get("$Label.c.EligibleCaseStatusforFileUpload");
                    let eligibleCaseStatusList = eligibleCaseStatus.split(',');
                    console.log('eligibleCaseStatusList >> ' + JSON.stringify(eligibleCaseStatusList));
                    console.log('rtnValue[0] >> ' + JSON.stringify(rtnValue));
                    if(!(eligibleCaseStatusList.includes(returnValue.Field_2420__c))){
                        component.set("v.onLoadPage", false);
                        component.set("v.recordFound", false);
                        component.set("v.showError", true);
                        component.set("v.errorMsg", 'This Case is closed.');
                    }
                    else{
                        let applicantType = returnValue.Field_1131__c ;
                        let caseStatus = returnValue.Field_2420__c;
                        let navService = component.find( 'navService' );  
                        let pageReference = {  
                            type: 'comm__namedPage',  
                            attributes: {  
                                pageName: 'uploaddocsanonymous' 
                            },  
                            state: {
                                caseNumber: caseId,
                                applicantType: applicantType,
                                caseStatus: caseStatus
                            }
                        }; 
                        navService.navigate(pageReference);
                    }   
                }
            });
            $A.enqueueAction(action);
        }
    },       
})