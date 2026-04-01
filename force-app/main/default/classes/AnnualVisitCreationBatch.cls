/*
------------------------------------------------
* @NAME             :   AnnualVisitCreationBatch 
* @DESCRIPTION      :   creates annual visits for units
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   11/11/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class AnnualVisitCreationBatch implements Database.Batchable<sObject> {
    // Start Method to query Data
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, EA_Bedrooms__c,EA_Program_Name__c,Location__c,Temp_Visitor_Id__c,
            EA_Program_Name__r.ParentId, Current_Head_of_Household__c,Head_of_Household_Phone__c,
            Annual_Inspection_Planned_Date__c
            FROM Unit__c 
            WHERE EA_Bedrooms__c != null 
            AND EA_Bedrooms__c >= 1 
            AND EA_Bedrooms__c <= 6  AND Annual_Inspections__c = 'Create Today' 
        ]);
    }
    // Execute Method to handle Logic
    public void execute(Database.BatchableContext bc, List<Unit__c> scope) {
        // Get InspectionType IDs
        Map<String, Id> inspectionTypeMap = new Map<String, Id>();
        for (InspectionType it : [SELECT Id, Name FROM InspectionType WHERE Name LIKE '%.Bedroom']) {
            inspectionTypeMap.put(it.Name, it.Id);
        }
        
        List<Visit> visitsToInsert = new List<Visit>();
        List<Unit__c> unitsToUpdate = new List<Unit__c>();
        
        for (Unit__c unit : scope) {
            String visitTypeName = unit.EA_Bedrooms__c.intValue() + '.Bedroom';
            Id visitTypeId = inspectionTypeMap.get(visitTypeName);
            
            if (visitTypeId != null) {
                Visit newVisit = new Visit();
                newVisit.Unit__c = unit.Id;
                newVisit.Program__c=unit.EA_Program_Name__c;
                newVisit.Inspection_Visit_Type__c='Annual';
                newVisit.PlaceId=unit.Location__c;
                newVisit.VisitTypeId = visitTypeId;
                newVisit.Provider__c=unit.EA_Program_Name__r.ParentId;
                newVisit.PlannedVisitStartTime=unit.Annual_Inspection_Planned_Date__c;//- client will be providing time
                //newVisit.Current_Head_of_Household__c=unit.Current_Head_of_Household__c;
                //newVisit.Head_of_Household_Phone__c=unit.Head_of_Household_Phone__c;
                newVisit.VisitorId= unit.Temp_Visitor_Id__c;
                newVisit.ContextId=unit.Id;
                newVisit.AccountId=unit.EA_Program_Name__c;
                visitsToInsert.add(newVisit);
                
                unit.Annual_Inspections__c = 'Created';
                unitsToUpdate.add(unit);
            }
        }
        
        if (!visitsToInsert.isEmpty()) {
            insert visitsToInsert;
        }
        
        if (!unitsToUpdate.isEmpty()) {
            update unitsToUpdate;
        }
    }
    // finish Method to handle post execution logic
    public void finish(Database.BatchableContext bc) {
         
    }

}