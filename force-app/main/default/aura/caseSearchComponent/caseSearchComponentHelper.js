({
    handleSubmit: function (component, event, helpler) {
        let caseNumber = component.find("caseNumber").get("v.value");
        let lastName = component.find("lastName").get("v.value");
        let recaptchaResponse= component.get('v.recaptchaResponse');
       // conole.log(hardshipCheck);
        //Added by Aniruddha for field validtion DHC-2062, DHC-2070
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
            // recaptchaResponse:recaptchaResponse Added by Aniruddha for google recaptc secuirty check 30/3/2023
            action.setParams({caseNumber:caseNumber, lastName:lastName, recaptchaResponse:recaptchaResponse});
            action.setCallback(this, function(a){
                document.dispatchEvent(new Event("grecaptchaReset"));
                let rtnValue = JSON.parse(a.getReturnValue());//Removed Extra Semicolon as Review Now : Fix Neha
                console.log('rtnValue >> ' + rtnValue);
                 console.log('rtnValue.... >> ' + a.getReturnValue());
               // conole.log('hardship--->'+hardshipCheck);
                let status = Object.assign({}, rtnValue);
                
                
                // if (rtnValue.length <= 0) {
                //     component.set("v.onLoadPage",false);
                //     component.set("v.recordFound",false);
                //     component.set("v.showError",true);
                //     component.set("v.errorMsg",'No Case Found.');
                // }else {
                //     component.set("v.caseStatus",rtnValue[0].Field_2420__c);
                //     component.set("v.recordFound",true);
                //     component.set("v.onLoadPage",false);
                //     component.set("v.showError",false);
                // }

                // new condition
                console.log('sub status-->'+status.caseSubStatus);
                if(status.caseSubStatus === null || status.caseSubStatus === '' || rtnValue === 'No Case Found.'){ //Satyam modified this on 01/22/2025 as a part of review now rule "===" and "!==" should be used instead of "==" and "!="
                   component.set("v.showSubStatus", false); 
                }else{
                    component.set("v.showSubStatus", true); 
                }
                if (rtnValue === 'No Case Found.') { //Satyam modified this on 01/22/2025 as a part of review now rule "===" and "!==" should be used instead of "==" and "!="
                    component.set("v.onLoadPage", false);
                    component.set("v.recordFound", false);
                    component.set("v.showError", true);
                    component.set("v.errorMsg", 'No Case Found.');

                    
                }else {
                    //component.set("v.caseStatus",rtnValue);
                    component.set("v.caseStatus", status.caseStaus);
                    component.set("v.caseSubStatus", status.caseSubStatus);
                    component.set("v.recordFound", true);
                    component.set("v.onLoadPage", false);
                    component.set("v.showError", false);
                }
            });
            $A.enqueueAction(action);
        }
    },   
})