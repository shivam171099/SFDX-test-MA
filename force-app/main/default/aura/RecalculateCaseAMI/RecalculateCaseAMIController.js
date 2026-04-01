({
	doInit : function(component, event, helper) {
        let action = component.get('c.updateCaseAMI');
        action.setParams({
            caseId : component.get('v.recordId')
        });
        action.setCallback(this, function(response){
            let responseValue = response.getReturnValue();
            console.log('the val'+ responseValue);
			component.set("v.showMessage", true);
			component.set("v.MessageText", responseValue);
            $A.get('e.force:refreshView').fire();
        }, 'SUCCESS');
        $A.enqueueAction(action, false);
	}
})