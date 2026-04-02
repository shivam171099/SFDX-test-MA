public with sharing class BRRoomReferralTriggerHandler {
    public static void updateReferralRoomNames(Set<Id> referralIds) {
        if (referralIds == null || referralIds.isEmpty()) return;

        // Map from Referral Id to a set of Room Names
        Map<Id, List<String>> referralToRoomNames = new Map<Id, List<String>>();
        for (BR_Room_Referral__c rr : [
            SELECT Referral__c, Room__r.Name
            FROM BR_Room_Referral__c
            WHERE Referral__c IN :referralIds
        ]) {
            if (!referralToRoomNames.containsKey(rr.Referral__c)) {
                referralToRoomNames.put(rr.Referral__c, new List<String>());
            }
            referralToRoomNames.get(rr.Referral__c).add(rr.Room__r.Name);
        }

        List<Referral__c> referralsToUpdate = new List<Referral__c>();
        for (Id refId : referralToRoomNames.keySet()) {
            String roomNames = String.join(referralToRoomNames.get(refId), ', ');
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