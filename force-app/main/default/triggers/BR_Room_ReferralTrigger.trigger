trigger BR_Room_ReferralTrigger on BR_Room_Referral__c (after insert, after update, after delete, after undelete) {
    Set<Id> referralIds = new Set<Id>();

    if (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete) {
        for (BR_Room_Referral__c j : Trigger.new) {
            if (j.Referral__c != null) {
                referralIds.add(j.Referral__c);
            }
        }
    }
    if (Trigger.isDelete) {
        for (BR_Room_Referral__c j : Trigger.old) {
            if (j.Referral__c != null) {
                referralIds.add(j.Referral__c);
            }
        }
    }

    if (!referralIds.isEmpty()) {
        BRRoomReferralTriggerHandler.updateReferralRoomNames(referralIds);
    }
}