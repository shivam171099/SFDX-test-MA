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
        let hardshipCheck = component.get('v.hardshipCheck');
        let extraordinaryCircmumstanceCheck = component.get('v.extraordinaryCircumstancesWaiver'); //DHC-5167 Extraordinary Circumstances Waiver upload doc
        let recaptchaResponse= component.get('v.recaptchaResponse');
        let validateData=true;
        let inputCmpfn;
        if(caseNumber===null || caseNumber==='' || caseNumber===undefined ){ //Satyam modified this on 01/22/2025 as a part of review now rule "===" and "!==" should be used instead of "==" and "!="
            inputCmpfn= component.find("caseNumber");
            validateData=false;
            inputCmpfn.setCustomValidity($A.get("$Label.c.CaseNumberErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }   
        if(lastName===null || lastName==='' ||lastName===undefined){ //Satyam modified this on 01/22/2025 as a part of review now rule "===" and "!==" should be used instead of "==" and "!="
            validateData=false;
            inputCmpfn= component.find("lastName");
            inputCmpfn.setCustomValidity($A.get("$Label.c.LegalBusinessNameErrorMessage")); 
            inputCmpfn.showHelpMessageIfInvalid();
            inputCmpfn.focus();
            inputCmpfn.reportValidity();
        }
        if(recaptchaResponse===null || recaptchaResponse==='' ||recaptchaResponse===undefined){ //Satyam modified this on 01/22/2025 as a part of review now rule "===" and "!==" should be used instead of "==" and "!="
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
                let returnValue = Object.assign({}, rtnValue);
                if (rtnValue.length <= 0 || rtnValue === 'No Case Found.') { //Satyam modified this on 01/22/2025 as a part of review now rule "===" and "!==" should be used instead of "==" and "!="
                    component.set("v.onLoadPage", false);
                    component.set("v.recordFound", false);
                    component.set("v.showError", true);
                    component.set("v.errorMsg", 'No Case Found.');
                }
                else {
                    let eligibleCaseStatus = $A.get("$Label.c.EligibleCaseStatusforFileUpload");
                    let eligibleCaseStatusList = eligibleCaseStatus.split(',');
                    if(!(eligibleCaseStatusList.includes(returnValue.Field_2420__c)) && !extraordinaryCircmumstanceCheck){
                        component.set("v.onLoadPage", false);
                        component.set("v.recordFound", false);
                        component.set("v.showError", true);
                        component.set("v.errorMsg", 'This Case is closed.');
                    }
                    else{
                        	//Updated to applicationType from applicantType as Field_1131__c holds Record Type of the case: modified as part of DHC-4731
                        	let applicationType = returnValue.Field_1131__c ;
                            let caseStatus = returnValue.Field_2420__c;
                            let caseSubStatusval = returnValue.caseSubStatus;
                            let navService = component.find( 'navService' );
                     	//DHC-4286-Hardship Doc Upload
                        if(component.get('v.hardshipCheck')){
                        	let pageReference = {  
                                type: 'comm__namedPage',  
                                attributes: {  
                                    pageName: 'uploaddocsanonymous' 
                                },  
                                state: {
                                    caseNumber: caseId,
                                    applicantType: 'Hardship',
                                    caseStatus: caseStatus
                                }
                            }; 
                            navService.navigate(pageReference);	    
                            
                        }
                        //DHC-5431(ADA Nexus Doc Upload)
                        else if(component.get('v.ADAnexus')){
                            console.log('If Its an ADA Component >> '+component.get('v.ADAnexus'));
                            if(returnValue.caseSubStatus == 'ADA Nexus Review'){
                                console.log('If Sub Status Nexus ADA >> '+caseSubStatusval);
                                let pageReference = {  
                                    type: 'comm__namedPage',  
                                    attributes: {  
                                        pageName: 'uploaddocsanonymous' 
                                    },  
                                    state: {
                                        caseNumber: caseId,
                                        applicantType: 'ADAnexus',
                                        caseStatus: caseStatus
                                    }
                                }; 
                                navService.navigate(pageReference);  
                            }else{
                                component.set("v.onLoadPage", false);
                                component.set("v.recordFound", false);
                                component.set("v.showError", true);
                                component.set("v.errorMsg", 'No Case Found.');
                            }   
                        }
                        //DHC-5167 Extraordinary Circumstances Waiver upload doc
                        else if(extraordinaryCircmumstanceCheck){
                            if(caseStatus == 'Family Placed' && returnValue.shelterExitDateWithin30Days == 'true'){
                                let pageReference = {  
                                type: 'comm__namedPage',  
                                attributes: {  
                                    pageName: 'uploaddocsanonymous' 
                                },  
                                state: {
                                    caseNumber: caseId,
                                    applicationType: 'ExtraordinaryCircumstancesWaiver',
                                    caseStatus: caseStatus
                                }
                            }; 
                            navService.navigate(pageReference);
                            }else{
                                component.set("v.onLoadPage", false);
                                component.set("v.recordFound", false);
                                component.set("v.showError", true);
                                component.set("v.errorMsg",$A.get("$Label.c.EA_UploadDocErrorForExtraordinaryWaiver	") );
                            }
                            
                        }
                         else{
                              
                            let pageReference = {  
                                type: 'comm__namedPage',  
                                attributes: {  
                                    pageName: 'uploaddocsanonymous' 
                                },  
                                state: {
                                    caseNumber: caseId,
                                    applicationType: applicationType,//Updated to applicationType from applicantType: modified as part of DHC-4731
                                    caseStatus: caseStatus
                                }
                            }; 
                            navService.navigate(pageReference);
                        }
                    }   
                }
            });
            $A.enqueueAction(action);
        }
    },       
})