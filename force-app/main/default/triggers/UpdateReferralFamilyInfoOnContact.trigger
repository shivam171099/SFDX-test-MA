trigger UpdateReferralFamilyInfoOnContact on Contact (after update) {
    // Trigger bypass toggle for controlled data loads.
    // If any URF_Setting__mdt record has Byp__c = true, skip all trigger logic below.
    if (!Test.isRunningTest()) {
        for (URF_Setting__mdt triggerSetting : URF_Setting__mdt.getAll().values()) {
            if (triggerSetting.Byp__c) {
                return;
            }
        }
    }

    // Find all Case_Family__c records linked to these Contacts
    Set<Id> contactIds = new Set<Id>();
    for (Contact c : Trigger.new) {
        contactIds.add(c.Id);
    }
    if (contactIds.isEmpty()) return;

    Set<Id> caseIds = new Set<Id>();
    for (Case_Family__c cf : [
        SELECT Case__c FROM Case_Family__c WHERE Contact__c IN :contactIds
    ]) {
        if (cf.Case__c != null) {
            caseIds.add(cf.Case__c);
        }
    }
    if (caseIds.isEmpty()) return;

    // Find all Referral__c records linked to these Cases
    List<Referral__c> referralsToUpdate = [
        SELECT Id FROM Referral__c WHERE BR_Case__c IN :caseIds
    ];
    if (!referralsToUpdate.isEmpty()) {
        // Perform a dummy update to fire the Referral trigger
        List<Referral__c> updates = new List<Referral__c>();
        for (Referral__c ref : referralsToUpdate) {
            updates.add(new Referral__c(Id = ref.Id));
        }
        update updates;
    }
}