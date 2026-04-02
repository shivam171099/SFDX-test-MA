trigger EA_PersonDisabilityTrigger on PersonDisability__c (before Insert, before update) {
    Id profileId=userinfo.getProfileId();
    String profileName=[Select Id,Name from Profile where Id=:profileId].Name;    
    if((FeatureManagement.checkPermission('EA_ADAC') || profileName == 'System Administrator') || Test.isRunningTest()){
        if (Trigger.isBefore && Trigger.isInsert) {
            EA_PersonDisabilityController.filterReasonableAccomodations(Trigger.new, null); //Updated Method name in main class to follow Camel casing as part of Review now Blocker Violation "Method names should comply with a naming convention."
        } else if (Trigger.isBefore && Trigger.isUpdate) {
            EA_PersonDisabilityController.filterReasonableAccomodations(Trigger.new, Trigger.oldMap);//Updated Method name in main class to follow Camel casing as part of Review now Blocker Violation "Method names should comply with a naming convention."
        }
    }
}