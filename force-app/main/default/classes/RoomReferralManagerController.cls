public without sharing class RoomReferralManagerController {
    @AuraEnabled(cacheable=true)
    public static List<BR_Room__c> getAvailableRooms(Id shelterProviderId) {
        // Use a hardcoded Program Id instead of custom metadata
        Id programId = '001eq00000qHvf8AAC'; // TODO: Replace with the actual Program Id you want to use
        List<BR_Room__c> rooms = [
            SELECT Id, Name, BR_Room_Type__c, BR_Room_Status__c, BR_Maximum_Occupancy__c, BR_Available_Occupancy__c
            FROM BR_Room__c
            WHERE Program__c = :programId
            AND BR_Room_Status__c = 'Available'
        ];
        System.debug('getAvailableRooms: programId=' + programId + ', rooms found=' + rooms.size());
        return rooms;
    }

    @AuraEnabled(cacheable=true)
    public static List<BR_Room__c> getReferredRooms(Id caseId) {
        // Step 1: Get all Referral Ids for the Case
        List<Referral__c> referrals = [
            SELECT Id FROM Referral__c WHERE BR_Case__c = :caseId
        ];
        Set<Id> referralIds = new Set<Id>();
        for (Referral__c ref : referrals) {
            referralIds.add(ref.Id);
        }
        if (referralIds.isEmpty()) {
            System.debug('getReferredRooms: caseId=' + caseId + ', no referrals found.');
            return new List<BR_Room__c>();
        }

        // Step 2: Get all Room Ids from BR_Room_Referral__c for those Referral Ids
        List<BR_Room_Referral__c> roomReferrals = [
            SELECT Room__c FROM BR_Room_Referral__c WHERE Referral__c IN :referralIds
        ];
        Set<Id> roomIds = new Set<Id>();
        for (BR_Room_Referral__c rr : roomReferrals) {
            roomIds.add(rr.Room__c);
        }
        if (roomIds.isEmpty()) {
            System.debug('getReferredRooms: caseId=' + caseId + ', no reserved rooms found.');
            return new List<BR_Room__c>();
        }

        // Step 3: Get all BR_Room__c records for those Room Ids
        List<BR_Room__c> reservedRooms = [
            SELECT Id, Name, BR_Room_Type__c, BR_Room_Status__c
            FROM BR_Room__c
            WHERE Id IN :roomIds
        ];
        System.debug('getReferredRooms: caseId=' + caseId + ', reservedRooms found=' + reservedRooms.size());
        return reservedRooms;
    }

    @AuraEnabled
    public static String reserveRooms(Id caseId, List<Id> roomIds) {
        // 1. Query all referrals for this case
        List<Referral__c> referrals = [
            SELECT Id, Referral_Status__c
            FROM Referral__c
            WHERE BR_Case__c = :caseId
        ];
        Referral__c referral;
        Boolean isNewReferral = false;
        Boolean needNewReferral = true;
        for (Referral__c ref : referrals) {
            if (ref.Referral_Status__c != 'Checked Out') {
                referral = ref;
                needNewReferral = false;
                break;
            }
        }
        if (needNewReferral) {
            // Query the related Case to get the Program (Account)
            Case c = [
                SELECT Id, EA_Program__c
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
            ];

            // If you need provider emails, query Account (Program) for those fields
            String email1 = null;
            String email2 = null;
            String email3 = null;
            String email4 = null;
            if (c.EA_Program__c != null) {
                Account program = [
                    SELECT EA_Program_LOS_Notice_Recipient_1__c, EA_Program_LOS_Notice_Recipient_2__c, EA_Program_LOS_Notice_Recipient_3__c, EA_Program_LOS_Notice_Recipient_4__c
                    FROM Account
                    WHERE Id = :c.EA_Program__c
                    LIMIT 1
                ];
                email1 = program.EA_Program_LOS_Notice_Recipient_1__c;
                email2 = program.EA_Program_LOS_Notice_Recipient_2__c;
                email3 = program.EA_Program_LOS_Notice_Recipient_3__c;
                email4 = program.EA_Program_LOS_Notice_Recipient_4__c;
            }

            referral = new Referral__c(
                BR_Case__c = caseId,
                Referral_Status__c = 'Pending Check-In',
                Program__c = c.EA_Program__c, // <-- Set from Case field
                BR_Referral_Start_Date__c = Date.today(),
                Shelter_Provider_Email_1__c = email1,
                Shelter_Provider_Email_2__c = email2,
                Shelter_Provider_Email_3__c = email3,
                Shelter_Provider_Email_4__c = email4
            );
            insert referral;
            isNewReferral = true;
        }

        // 2. Find already associated rooms to avoid duplicate junctions
        Set<Id> alreadyAssociatedRoomIds = new Set<Id>();
        if (referral != null) {
            for (BR_Room_Referral__c rr : [
                SELECT Room__c FROM BR_Room_Referral__c WHERE Referral__c = :referral.Id
            ]) {
                alreadyAssociatedRoomIds.add(rr.Room__c);
            }
        }

        // 3. Create Room Referral junctions for new rooms and update room statuses
        List<BR_Room_Referral__c> junctions = new List<BR_Room_Referral__c>();
        List<BR_Room__c> roomsToUpdate = new List<BR_Room__c>();
        for (Id roomId : roomIds) {
            if (!alreadyAssociatedRoomIds.contains(roomId)) {
                junctions.add(new BR_Room_Referral__c(Room__c = roomId, Referral__c = referral.Id));
                roomsToUpdate.add(new BR_Room__c(Id = roomId, BR_Room_Status__c = 'Reserved'));
            }
        }
        if (!junctions.isEmpty()) {
            insert junctions;
        }
        if (!roomsToUpdate.isEmpty()) {
            update roomsToUpdate;
        }

        // --- Update EA_UnitRoomNumber__c on the Case with only rooms from the current referral ---
        List<BR_Room_Referral__c> currentRoomRefs = [
            SELECT Room__r.Name FROM BR_Room_Referral__c WHERE Referral__c = :referral.Id
        ];
        List<String> roomNames = new List<String>();
        for (BR_Room_Referral__c rr : currentRoomRefs) {
            if (rr.Room__r.Name != null) {
                roomNames.add(rr.Room__r.Name);
            }
        }
        String newRoomInfo = String.join(roomNames, ', ');
        // Update the Case with the new room info
        update new Case(Id = caseId, EA_UnitRoomNumber__c = newRoomInfo);
        // --- End block ---

        return 'Referral and Room Reservations created/updated successfully!';
    }

    @AuraEnabled
    public static String cancelReferral(Id roomReferralId, Id roomId) {
        // Find the related Referral and Case
        BR_Room_Referral__c rr = [
            SELECT Id, Referral__c, Referral__r.BR_Case__c
            FROM BR_Room_Referral__c
            WHERE Id = :roomReferralId
            LIMIT 1
        ];
        Id caseId = rr.Referral__r.BR_Case__c;
        Id referralId = rr.Referral__c;

        // Delete the room referral
        delete rr;

        // Update room status
        update new BR_Room__c(Id = roomId, BR_Room_Status__c = 'Available');

        // Query all remaining reserved rooms for this referral
        List<BR_Room_Referral__c> remainingRefs = [
            SELECT Room__r.Name
            FROM BR_Room_Referral__c
            WHERE Referral__c = :referralId
        ];

        // Build a comma-separated list of room names
        String newRoomInfo = '';
        if (!remainingRefs.isEmpty()) {
            List<String> roomNames = new List<String>();
            for (BR_Room_Referral__c ref : remainingRefs) {
                if (ref.Room__r.Name != null) {
                    roomNames.add(ref.Room__r.Name);
                }
            }
            newRoomInfo = String.join(roomNames, ', ');
        }

        // Update EA_UnitRoomNumber__c on the Case
        if (caseId != null) {
            Case c = new Case(Id = caseId, EA_UnitRoomNumber__c = newRoomInfo);
            update c;
        }

        return 'Referral cancelled, room status updated, and unit number updated!';
    }

    @AuraEnabled
    public static String cancelSelectedRooms(List<Id> roomIds) {
        // Find all Room Referral junctions for these rooms
        List<BR_Room_Referral__c> junctions = [
            SELECT Id, Referral__c, Referral__r.BR_Case__c
            FROM BR_Room_Referral__c
            WHERE Room__c IN :roomIds
        ];
        Map<Id, Set<Id>> caseToReferralIds = new Map<Id, Set<Id>>();
        for (BR_Room_Referral__c rr : junctions) {
            if (rr.Referral__r.BR_Case__c != null) {
                if (!caseToReferralIds.containsKey(rr.Referral__r.BR_Case__c)) {
                    caseToReferralIds.put(rr.Referral__r.BR_Case__c, new Set<Id>());
                }
                caseToReferralIds.get(rr.Referral__r.BR_Case__c).add(rr.Referral__c);
            }
        }

        if (!junctions.isEmpty()) {
            delete junctions;
        }
        // Update room statuses
        List<BR_Room__c> roomsToUpdate = new List<BR_Room__c>();
        for (Id roomId : roomIds) {
            roomsToUpdate.add(new BR_Room__c(Id = roomId, BR_Room_Status__c = 'Available'));
        }
        if (!roomsToUpdate.isEmpty()) {
            update roomsToUpdate;
        }

        // For each affected Case, check if any reserved rooms remain
        List<Case> casesToUpdate = new List<Case>();
        for (Id caseId : caseToReferralIds.keySet()) {
            // Get all remaining room referrals for this case (via all its referrals)
            List<BR_Room_Referral__c> remainingRefs = [
                SELECT Room__r.Name
                FROM BR_Room_Referral__c
                WHERE Referral__c IN :caseToReferralIds.get(caseId)
            ];
            String newRoomInfo = '';
            if (!remainingRefs.isEmpty()) {
                List<String> roomNames = new List<String>();
                for (BR_Room_Referral__c ref : remainingRefs) {
                    if (ref.Room__r.Name != null) {
                        roomNames.add(ref.Room__r.Name);
                    }
                }
                newRoomInfo = String.join(roomNames, ', ');
            }
            casesToUpdate.add(new Case(Id = caseId, EA_UnitRoomNumber__c = newRoomInfo));
        }
        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }

        return 'Selected rooms have been cancelled, are now available, and unit numbers updated.';
    }

    @AuraEnabled(cacheable=true)
    public static Id getCaseIdForReferral(Id referralId) {
        Referral__c ref = [SELECT BR_Case__c FROM Referral__c WHERE Id = :referralId LIMIT 1];
        return ref.BR_Case__c;
    }

    @AuraEnabled(cacheable=true)
    public static List<BR_Room__c> getRoomsForReferral(Id referralId) {
        // Example implementation: return all rooms linked to the referral
        List<BR_Room_Referral__c> roomReferrals = [
            SELECT Room__c FROM BR_Room_Referral__c WHERE Referral__c = :referralId
        ];
        Set<Id> roomIds = new Set<Id>();
        for (BR_Room_Referral__c rr : roomReferrals) {
            roomIds.add(rr.Room__c);
        }
        if (roomIds.isEmpty()) {
            return new List<BR_Room__c>();
        }
        return [
            SELECT Id, Name, BR_Room_Type__c, BR_Room_Status__c
            FROM BR_Room__c
            WHERE Id IN :roomIds
        ];
    }

}