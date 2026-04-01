/** @description Service class for retrieving Shelter Location IDs from custom metadata */
public class ShelterLocationService {
    private static Map<String, Id> shelterCache = new Map<String, Id>();
    /** @description Returns the CSR Revere Site shelter location ID */
    @AuraEnabled(cacheable=true)
    public static Id getCSRRevereSiteId() {
        return getShelterLocationByName('CSR_Revere_Site');
    }
    
    /** @description Retrieves shelter location ID by reference key with caching */
    public static Id getShelterLocationId(String referenceKey) {
        String cacheKey = 'ref_' + referenceKey;
        if (shelterCache.containsKey(cacheKey)) {
            System.debug('Returning cached result for: ' + referenceKey);
            return shelterCache.get(cacheKey);
        }
        try {
            // Query Account with record type 'Program' and EA_Account_Name__c = referenceKey
            List<Account> shelters = [
                SELECT Id, EA_Account_Name__c, RecordType.DeveloperName
                FROM Account
                WHERE EA_Account_Name__c = :referenceKey AND RecordType.DeveloperName = 'Program'
                LIMIT 1
            ];
            if (!shelters.isEmpty()) {
                Id shelterId = shelters[0].Id;
                shelterCache.put(cacheKey, shelterId);
                System.debug('Found shelter Account for key ' + referenceKey + ': ' + shelterId);
                return shelterId;
            } else {
                System.debug('No shelter Account found for reference key: ' + referenceKey);
                return null;
            }
        } catch (Exception e) {
            System.debug('Error retrieving shelter Account by reference key: ' + e.getMessage());
            return null;
        }
    }
    
    /** @description Retrieves shelter location ID by metadata developer name */
    public static Id getShelterLocationByName(String metadataName) {
        String cacheKey = 'name_' + metadataName;
        if (shelterCache.containsKey(cacheKey)) {
            System.debug('Returning cached result for: ' + metadataName);
            return shelterCache.get(cacheKey);
        }
        try {
            // Query Account with record type 'Program' and EA_Account_Name__c = metadataName
            List<Account> shelters = [
                SELECT Id, EA_Account_Name__c, RecordType.DeveloperName
                FROM Account
                WHERE EA_Account_Name__c = :metadataName AND RecordType.DeveloperName = 'Program'
                LIMIT 1
            ];
            if (!shelters.isEmpty()) {
                Id shelterId = shelters[0].Id;
                shelterCache.put(cacheKey, shelterId);
                System.debug('Found shelter Account for name ' + metadataName + ': ' + shelterId);
                return shelterId;
            } else {
                System.debug('No shelter Account found for name: ' + metadataName);
                return null;
            }
        } catch (Exception e) {
            System.debug('Error retrieving shelter Account by name: ' + e.getMessage());
            return null;
        }
    }
    
    // Debug method to list all available records
    public static void debugAllShelterReferences() {
        try {
            List<Account> allShelters = [
                SELECT Id, EA_Account_Name__c, RecordType.DeveloperName
                FROM Account
                WHERE RecordType.DeveloperName = 'Program'
            ];
            System.debug('=== ALL SHELTER ACCOUNTS (PROGRAM) ===');
            System.debug('Total records: ' + allShelters.size());
            for(Account shelter : allShelters) {
                System.debug('Account Id: ' + shelter.Id);
                System.debug('EA_Account_Name__c: ' + shelter.EA_Account_Name__c);
                System.debug('RecordType: ' + shelter.RecordType.DeveloperName);
                System.debug('---');
            }
        } catch(Exception e) {
            System.debug('Error in debugAllShelterReferences: ' + e.getMessage());
        }
    }
}