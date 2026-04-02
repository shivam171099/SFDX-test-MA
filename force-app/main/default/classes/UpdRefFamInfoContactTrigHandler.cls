// DHC-5482: Handles post-update Contact processing to sync related Referral records.
public without sharing class UpdRefFamInfoContactTrigHandler {
    // DHC-5482: Entry point invoked by Contact after-update trigger.
    public void handleAfterUpdate(List<Contact> updatedContacts) {
        // DHC-5482: Exit early when trigger payload is null.
        // DHC-5482: Exit early when trigger payload is empty.
        if (updatedContacts == null || updatedContacts.isEmpty()) {
            // DHC-5482: Stop processing because there are no Contacts to evaluate.
            return;
        }

        // DHC-5482: Prepare a bulk-safe set to store Contact Ids from Trigger.new.
        Set<Id> contactIds = new Set<Id>();
        // DHC-5482: Loop through each updated Contact from trigger context.
        for (Contact contactRecord : updatedContacts) {
            // DHC-5482: Add current Contact Id to the set for later SOQL filtering.
            contactIds.add(contactRecord.Id);
        }

        // DHC-5482: Prepare a bulk-safe set to collect related Case Ids.
        Set<Id> caseIds = new Set<Id>();
        // DHC-5482: Query Case_Family__c rows that connect updated Contacts to Cases.
        for (Case_Family__c caseFamily : [
            SELECT Case__c FROM Case_Family__c WHERE Contact__c IN :contactIds
        ]) {
            // DHC-5482: Only keep non-null Case Ids before adding to the set.
            if (caseFamily.Case__c != null) {
                // DHC-5482: Add related Case Id for downstream referral query.
                caseIds.add(caseFamily.Case__c);
            }
        }
        // DHC-5482: Exit early when no related Cases were found.
        if (caseIds.isEmpty()) {
            // DHC-5482: Stop processing because no Case-linked Referral can exist.
            return;
        }

        // DHC-5482: Query referrals linked to the collected Case Ids.
        List<Referral__c> referralsToUpdate = [
            SELECT Id FROM Referral__c WHERE BR_Case__c IN :caseIds
        ];
        // DHC-5482: Exit early when no matching referrals are found.
        if (referralsToUpdate.isEmpty()) {
            // DHC-5482: Stop processing because there are no referrals to touch.
            return;
        }

        // DHC-5482: Prepare a list of lightweight referral updates for DML.
        List<Referral__c> updates = new List<Referral__c>();
        // DHC-5482: Iterate through queried referrals and build minimal stub records.
        for (Referral__c referralRecord : referralsToUpdate) {
            // DHC-5482: Add referral stub record with Id only to trigger downstream automation.
            updates.add(new Referral__c(Id = referralRecord.Id));
        }
        // DHC-5482: Execute bulk update once to trigger downstream referral logic.
        update updates;
    }
}