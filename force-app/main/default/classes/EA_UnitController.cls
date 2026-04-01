/*
------------------------------------------------
* @NAME             :   EA_UnitController 
* @DESCRIPTION      :   Filters units based on visit types
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   03/02/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_UnitController {
    
    @InvocableMethod(label='Get Units with Annual Visits' description='Returns units that have at least one Annual visit')
    public static List<UnitWithAnnualVisitsResponse> getUnitsWithAnnualVisits(List<UnitWithAnnualVisitsRequest> requests) {
        List<UnitWithAnnualVisitsResponse> responses = new List<UnitWithAnnualVisitsResponse>();
        
        // Always return a response object so the flow can check hasUnits
        UnitWithAnnualVisitsResponse response = new UnitWithAnnualVisitsResponse();
        response.unitIds = new List<String>();
        response.unitNames = new List<String>();
        response.hasUnits = false;
        
        if (requests == null || requests.isEmpty()) {
            responses.add(response);
            return responses;
        }
        
        UnitWithAnnualVisitsRequest request = requests[0];
        
        if (String.isBlank(request.buildingId)) {
            responses.add(response);
            return responses;
        }
        
        try {
            // Get all units in the building that are not schedule confirmed
            List<Unit__c> allUnits = [
                SELECT Id, Name
                FROM Unit__c 
                WHERE Building__c = :request.buildingId
                AND EA_Schedule_Confirmed__c = false
                WITH SECURITY_ENFORCED
                LIMIT 1000
            ];
            
            if (allUnits.isEmpty()) {
                responses.add(response);
                return responses;
            }
            
            // Get unit IDs that have Annual visits
            Set<Id> unitIds = new Set<Id>();
            for (Unit__c unit : allUnits) {
                unitIds.add(unit.Id);
            }
            
            Set<Id> unitsWithAnnualVisits = new Set<Id>();
            List<Visit> annualVisits = [
                SELECT Unit__c
                FROM Visit 
                WHERE Unit__c IN :unitIds
                AND Inspection_Visit_Type__c = 'Annual'
                AND Status = 'Planned'
                WITH SECURITY_ENFORCED
                LIMIT 1000
            ];
            
            for (Visit visit : annualVisits) {
                unitsWithAnnualVisits.add(visit.Unit__c);
            }
            
            // Build response with units that have annual visits
            for (Unit__c unit : allUnits) {
                if (unitsWithAnnualVisits.contains(unit.Id)) {
                    response.unitIds.add(unit.Id);
                    response.unitNames.add(unit.Name);
                }
            }
            
            // Set hasUnits flag based on whether we found any units
            response.hasUnits = !response.unitIds.isEmpty();
            responses.add(response);
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('getUnitsWithAnnualVisits', 'EA_UnitController', 'Error in getUnitsWithAnnualVisits method: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
            throw new AuraHandledException('Error getting units with annual visits: ' + e.getMessage());
        }
        
        return responses;
    }
    
    public with sharing class UnitWithAnnualVisitsRequest {
        @InvocableVariable(label='Building ID' description='The ID of the building to get units from' required=true)
        public String buildingId;
    }
    
    public with sharing class UnitWithAnnualVisitsResponse {
        @InvocableVariable(label='Unit IDs' description='List of Unit IDs that have annual visits')
        public List<String> unitIds;
        
        @InvocableVariable(label='Unit Names' description='List of Unit Names that have annual visits')
        public List<String> unitNames;
        
        @InvocableVariable(label='Has Units' description='Boolean flag indicating if there are units with annual visits')
        public Boolean hasUnits;
    }
}