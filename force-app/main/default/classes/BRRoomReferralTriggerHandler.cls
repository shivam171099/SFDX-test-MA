public with sharing class BRRoomReferralTriggerHandler {
    public static void updateReferralRoomNames(Set<Id> referralIds) {
        if (referralIds == null || referralIds.isEmpty()) return;

        // Map from Referral Id to a set of Room Names
        Map<Id, Set<String>> referralToRoomNames = new Map<Id, Set<String>>();
        for (BR_Room_Referral__c j : [
            SELECT Id, Room__c, Room__r.Name, Referral__c
            FROM BR_Room_Referral__c
            WHERE Referral__c IN :referralIds
        ]) {
            if (j.Referral__c != null && j.Room__r != null && j.Room__r.Name != null) {
                if (!referralToRoomNames.containsKey(j.Referral__c)) {
                    referralToRoomNames.put(j.Referral__c, new Set<String>());
                }
                referralToRoomNames.get(j.Referral__c).add(j.Room__r.Name);
            }
        }

        List<Referral__c> referralsToUpdate = new List<Referral__c>();
        for (Id refId : referralToRoomNames.keySet()) {
            String roomNames = String.join(new List<String>(referralToRoomNames.get(refId)), ', ');
            referralsToUpdate.add(new Referral__c(
                Id = refId,
                Room_Associated_to_this_Referral_two__c = roomNames
            ));
        }
        if (!referralsToUpdate.isEmpty()) {
            update referralsToUpdate;
        }
    }
}