({
    doInit:function(component, event, helper){
     let lang = window.location.href.split("=").pop();
     component.find("preferredLang").set('v.value', lang); 
    },
    handleDone : function(component, event, helper) {
        let action = component.get('c.updateLanguage');
        let selectedLan = component.find("preferredLang").get("v.value");
        action.setParams({
            preferredLang : selectedLan
        });
        action.setCallback(this, function(response){
            let alteredUrl = '';
            if(response.getState() === 'SUCCESS') {
                let responseValue = response.getReturnValue();
                if(responseValue){
                    alteredUrl = window.location.hostname = '/s/?language=' + selectedLan;
                    window.location.replace(alteredUrl);
                }
            } else {
                alteredUrl = window.location.hostname = '/s/?language=' + selectedLan;
                window.location.replace(alteredUrl);
            } 
        });
        $A.enqueueAction(action, false);
    },
})