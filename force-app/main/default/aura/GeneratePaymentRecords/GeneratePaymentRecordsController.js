({
    doInit : function(component, event, helper) {
        debugger;
        var action = component.get('c.createPaymentRecord');
        action.setParams({
            caseId : component.get('v.recordId')
        });
        action.setCallback(this,function(response){
            var responseValue = response.getReturnValue();
            console.log('the val'+ responseValue);
			component.set("v.showMessage",true);
			component.set("v.MessageText",responseValue);

        },'SUCCESS');
        $A.enqueueAction(action,false);
    }
})