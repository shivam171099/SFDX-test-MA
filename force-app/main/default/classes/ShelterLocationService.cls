public class ShelterLocationService {
    private static Map<String, Id> shelterCache = new Map<String, Id>();
    @AuraEnabled(cacheable=true)
    public static Id getCSRRevereSiteId() {
        return getShelterLocationByName('CSR_Revere_Site');
    }
    
    public static Id getShelterLocationId(String referenceKey) {
        String cacheKey = 'ref_' + referenceKey;
        
        if (shelterCache.containsKey(cacheKey)) {
            System.debug('Returning cached result for: ' + referenceKey);
            return shelterCache.get(cacheKey);
        }
        
        try {
            // Query by Reference_Key__c field
            List<Shelter_Location_Reference__mdt> references = [
                SELECT Shelter_Location_ID__c, Label, DeveloperName
                FROM Shelter_Location_Reference__mdt 
                WHERE Reference_Key__c = :referenceKey 
                LIMIT 1
            ];
            
            if (!references.isEmpty() && references[0].Shelter_Location_ID__c != null) {
                Id shelterId = Id.valueOf(references[0].Shelter_Location_ID__c);
                shelterCache.put(cacheKey, shelterId);
                System.debug('Found shelter ID for key ' + referenceKey + ': ' + shelterId);
                return shelterId;
            } else {
                System.debug('No shelter found for reference key: ' + referenceKey);
                return null;
            }
            
        } catch (Exception e) {
            System.debug('Error retrieving shelter location by reference key: ' + e.getMessage());
            return null;
        }
    }
    
    public static Id getShelterLocationByName(String metadataName) {
        String cacheKey = 'name_' + metadataName;
        
        if (shelterCache.containsKey(cacheKey)) {
            System.debug('Returning cached result for: ' + metadataName);
            return shelterCache.get(cacheKey);
        }
        
        try {
            // First try getInstance
            Shelter_Location_Reference__mdt reference = 
                Shelter_Location_Reference__mdt.getInstance(metadataName);
            
            if (reference != null && reference.Shelter_Location_ID__c != null) {
                Id shelterId = Id.valueOf(reference.Shelter_Location_ID__c);
                shelterCache.put(cacheKey, shelterId);
                System.debug('Found shelter ID via getInstance for ' + metadataName + ': ' + shelterId);
                return shelterId;
            }
            
            // Fallback to SOQL
            List<Shelter_Location_Reference__mdt> references = [
                SELECT Shelter_Location_ID__c, Label 
                FROM Shelter_Location_Reference__mdt 
                WHERE DeveloperName = :metadataName 
                LIMIT 1
            ];
            
            if (!references.isEmpty() && references[0].Shelter_Location_ID__c != null) {
                Id shelterId = Id.valueOf(references[0].Shelter_Location_ID__c);
                shelterCache.put(cacheKey, shelterId);
                System.debug('Found shelter ID via SOQL for ' + metadataName + ': ' + shelterId);
                return shelterId;
            }
            
            System.debug('No shelter found for metadata name: ' + metadataName);
            return null;
            
        } catch (Exception e) {
            System.debug('Error retrieving shelter location by name: ' + e.getMessage());
            return null;
        }
    }
    
    // Debug method to list all available records
    public static void debugAllShelterReferences() {
        try {
            List<Shelter_Location_Reference__mdt> allRecords = [
                SELECT Id, Label, DeveloperName, Reference_Key__c, Shelter_Location_ID__c 
                FROM Shelter_Location_Reference__mdt
            ];
            
            System.debug('=== ALL SHELTER LOCATION REFERENCES ===');
            System.debug('Total records: ' + allRecords.size());
            
            for(Shelter_Location_Reference__mdt record : allRecords) {
                System.debug('Label: ' + record.Label);
                System.debug('DeveloperName: ' + record.DeveloperName);
                System.debug('Reference Key: ' + record.Reference_Key__c);
                System.debug('Shelter Location ID: ' + record.Shelter_Location_ID__c);
                System.debug('---');
            }
        } catch(Exception e) {
            System.debug('Error in debugAllShelterReferences: ' + e.getMessage());
        }
    }
}