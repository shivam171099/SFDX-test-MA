trigger ReferralRoomNumberSync on Referral__c (before insert, before update, after insert, after update) {
    // Add validation logic for before context
    if (Trigger.isBefore) {
        for (Referral__c ref : Trigger.new) {
            // Requirement 1: Validate Reservation Start Date exists on Check-In status change
            if (Trigger.isUpdate) {
                Referral__c oldRef = Trigger.oldMap.get(ref.Id);
                // Check if status is changing to 'Checked In'
                if (ref.Referral_Status__c == 'Checked In' && oldRef.Referral_Status__c != 'Checked In') {
                    if (ref.BR_Referral_Start_Date__c == null) {
                        ref.Referral_Status__c.addError('Reservation Start Date is required when changing status to Checked In.');
                    }
                }
                
                // Requirement 2: Validate Reservation End Date exists when status changes to Check-Out
                if (ref.Referral_Status__c == 'Checked Out' && oldRef.Referral_Status__c != 'Checked Out') {
                    if (ref.BR_Reservation_End_Date__c == null) {
                        ref.Referral_Status__c.addError('Reservation End Date is required when changing status to Checked Out.');
                    }
                    // Requirement 3: Validate Reservation End Reason exists when status changes to Check-Out
                    if (String.isBlank(ref.Reservation_End_Reason__c)) {
                        ref.Referral_Status__c.addError('Reservation End Reason is required when changing status to Checked Out.');
                    }
                }
            }
            
            // Additional requirement: Ensure Reservation Start Date is always populated for status updates
            if (Trigger.isUpdate && ref.BR_Referral_Start_Date__c == null) {
                ref.BR_Referral_Start_Date__c.addError('Reservation Start Date is required and cannot be empty.');
            }
            
            // New Requirement: Reservation End Date cannot be before Reservation Start Date
            if (ref.BR_Reservation_End_Date__c != null && ref.BR_Referral_Start_Date__c != null) {
                if (ref.BR_Reservation_End_Date__c < ref.BR_Referral_Start_Date__c) {
                    ref.BR_Reservation_End_Date__c.addError('Reservation End Date cannot be before Reservation Start Date');
                }
            }
        }
    }
    
    // Existing after context logic
    if (Trigger.isAfter) {
        if (ReferralTriggerHandler.isExecuting) return;
        ReferralTriggerHandler.isExecuting = true;

        Set<Id> caseIds = new Set<Id>();
        Map<Id, Referral__c> referralByCase = new Map<Id, Referral__c>();
        Set<Id> checkedOutReferralIds = new Set<Id>();

        // Collect related Case Ids and identify checked out referrals
        for (Referral__c ref : Trigger.new) {
            if (ref.BR_Case__c != null) {
                caseIds.add(ref.BR_Case__c);
                referralByCase.put(ref.BR_Case__c, ref);
            }
            
            // Check if referral status changed to Checked Out
            if (Trigger.isUpdate) {
                Referral__c oldRef = Trigger.oldMap.get(ref.Id);
                if (ref.Referral_Status__c == 'Checked Out' && oldRef.Referral_Status__c != 'Checked Out') {
                    checkedOutReferralIds.add(ref.Id);
                }
            }
        }

        // Handle room status updates for checked out referrals
        if (!checkedOutReferralIds.isEmpty()) {
            updateRoomStatusForCheckedOutReferrals(checkedOutReferralIds);
        }

        if (caseIds.isEmpty()) {
            ReferralTriggerHandler.isExecuting = false;
            return;
        }

    // Query Cases
    Map<Id, Case> caseMap = new Map<Id, Case>([
        SELECT Id, Status, EA_Case_Sub_Status__c, EA_Priority__c, 
               EA_TransferReason__c, EA_Pending_Transfer__c
        FROM Case
        WHERE Id IN :caseIds
    ]);

    List<Case> casesToUpdate = new List<Case>();

    for (Id caseId : caseIds) {
        Referral__c ref = referralByCase.get(caseId);
        Case c = caseMap.get(caseId);
        if (c == null || ref == null) continue;

        Boolean changed = false;

        // Debug logs for current referral and case
        System.debug('Processing Case: ' + caseId);
        System.debug('Referral Status: ' + ref.Referral_Status__c);
        System.debug('Room Associated: ' + ref.Room_Associated_to_this_Referral_two__c);
        System.debug('Case Status before: ' + c.Status);
        System.debug('Case Sub Status before: ' + c.EA_Case_Sub_Status__c);

        // 1. Pending Check-In logic
        if (ref.Referral_Status__c == 'Pending Check-In') {
            System.debug('Pending Check-In logic triggered');
            if (c.Status != 'Placement Offered') {
                c.Status = 'Placement Offered';
                changed = true;
                System.debug('Case Status updated to Placement Offered');
            }
            if (String.isBlank(c.EA_Case_Sub_Status__c)) {
                c.EA_Case_Sub_Status__c = 'CSR Waiver';
                changed = true;
                System.debug('Case Sub Status updated to CSR Waiver');
            }
        }

        // 2. Checked In logic
        if (ref.Referral_Status__c == 'Checked In') {
            System.debug('Checked In logic triggered');
            if (c.Status != 'Family Placed') {
                c.Status = 'Family Placed';
                changed = true;
                System.debug('Case Status updated to Family Placed');
            }
            // Maintain SubStatus
            if (c.EA_Priority__c == '4') {
                if (c.EA_TransferReason__c != 'CSR to Rapid Shelter') { // <-- updated value
                    c.EA_TransferReason__c = 'CSR to Rapid Shelter';   // <-- updated value
                    changed = true;
                    System.debug('Transfer Reason updated to CSR to Rapid Shelter');
                }
                if (!c.EA_Pending_Transfer__c) {
                    c.EA_Pending_Transfer__c = true;
                    changed = true;
                    System.debug('Pending Transfer set to true');
                }
            } else if (c.EA_Priority__c == '1' || c.EA_Priority__c == '2' || c.EA_Priority__c == '3') {
                if (c.EA_TransferReason__c != 'CSR to Bridge Shelter') {
                    c.EA_TransferReason__c = 'CSR to Bridge Shelter';
                    changed = true;
                    System.debug('Transfer Reason updated to CSR to Bridge');
                }
                if (!c.EA_Pending_Transfer__c) {
                    c.EA_Pending_Transfer__c = true;
                    changed = true;
                    System.debug('Pending Transfer set to true');
                }
            }
        }

        // 3. Checked Out logic
        if (
            ref.Referral_Status__c == 'Checked Out' &&
            ref.Reservation_End_Reason__c != 'Transfer to EA Bridge Shelter' &&
            ref.Reservation_End_Reason__c != 'Transfer to EA Rapid Shelter'
        ) {
            System.debug('Checked Out logic triggered');
            if (c.Status != 'Family Exited') {
                c.Status = 'Family Exited';
                changed = true;
                System.debug('Case Status updated to Family Exited');
            }
            // Maintain SubStatus
            if (c.EA_Pending_Transfer__c) {
                c.EA_Pending_Transfer__c = false;
                changed = true;
                System.debug('Pending Transfer set to false');
            }
        }

        if (changed) {
            System.debug('Case will be updated: ' + c);
            casesToUpdate.add(c);
        } else {
            System.debug('No changes for Case: ' + caseId);
        }
    }

    if (!casesToUpdate.isEmpty()) {
        System.debug('Updating cases: ' + casesToUpdate);
        // Use partial DML
        Database.SaveResult[] saveResults = Database.update(casesToUpdate, false);
        for (Integer i = 0; i < saveResults.size(); i++) {
            if (!saveResults[i].isSuccess()) {
                
                for (Database.Error err : saveResults[i].getErrors()) {
                    System.debug('Case update failed for Id=' + casesToUpdate[i].Id + ' Error: ' + err.getMessage());
                    try {
                        CreateLogMessage.logMessageRecord('ReferralRoomNumberSync', 'updateCases', 'Case Id: ' + casesToUpdate[i].Id + ' Error: ' + err.getMessage(), 'ERROR');
                    } catch (Exception logEx) {
                        System.debug('Failed to write log for Case update error: ' + logEx.getMessage());
                    }
                }
            }
        }
    } else {
        System.debug('No cases to update.');
    }
    ReferralTriggerHandler.isExecuting = false;
    }
    
    /**
     * Updates room status from Reserved to Available when referrals are checked out
     */
    private static void updateRoomStatusForCheckedOutReferrals(Set<Id> checkedOutReferralIds) {
        System.debug('Processing room status updates for checked out referrals: ' + checkedOutReferralIds);
        
        // Query BR_Room_Referral__c junction records to find associated rooms
        List<BR_Room_Referral__c> roomReferrals = [
            SELECT Id, Room__c, Room__r.BR_Room_Status__c, Room__r.Name
            FROM BR_Room_Referral__c 
            WHERE Referral__c IN :checkedOutReferralIds
            AND Room__c != null
            AND Room__r.BR_Room_Status__c = 'Reserved'
        ];
        
        System.debug('Found ' + roomReferrals.size() + ' reserved rooms associated with checked out referrals');
        
        if (roomReferrals.isEmpty()) {
            System.debug('No reserved rooms found to update');
            return;
        }
        
        // Collect room IDs that need status update
        Set<Id> roomIdsToUpdate = new Set<Id>();
        for (BR_Room_Referral__c roomRef : roomReferrals) {
            roomIdsToUpdate.add(roomRef.Room__c);
            System.debug('Room to update: ' + roomRef.Room__r.Name + ' (ID: ' + roomRef.Room__c + ')');
        }
        
        // Update room status from Reserved to Available
        List<BR_Room__c> roomsToUpdate = new List<BR_Room__c>();
        for (Id roomId : roomIdsToUpdate) {
            roomsToUpdate.add(new BR_Room__c(
                Id = roomId,
                BR_Room_Status__c = 'Available'
            ));
        }
        
        if (!roomsToUpdate.isEmpty()) {
            try {
                update roomsToUpdate;
                System.debug('Successfully updated ' + roomsToUpdate.size() + ' rooms from Reserved to Available status');
            } catch (Exception e) {
                System.debug('Error updating room statuses: ' + e.getMessage());
                // Log the error but don't prevent the main transaction from completing
            }
        }
    }
}