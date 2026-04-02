//Trigger on Case Family to run duplicate rules for associated contacts
trigger EA_CaseFamilyTrigger on Case_Family__c (after insert) {
    new EA_CaseFamilyTriggerHandler().run();
}