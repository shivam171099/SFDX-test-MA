/*
---------------------------------------------------------------------------------
* @NAME             :   FollowUpVisitController 
* @DESCRIPTION      :   Creates a Follow-Up Visit
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   10/10/2025(DD/MM/YYYY)
* - - - - - - - - - - ------------------------------------------------------------
* MODIFICATION LOG:
* - - - - - - - - - - -----------------------------------------------------------
* DEVELOPER         DATE            DESCRIPTION
* - - - - - - - - - - --------------------------------------------------------------
* Mahesh            27/03/2026      Added validateFollowUpYes() method to validate:
*                                   1. Prevent duplicate planned follow-up visits for same Unit/Building
*                                   2. Prevent follow-up when all inspections passed
* Sunitha           01/04/2026      DHC-5590: Allow new follow-up when previous follow-up is Abandoned
*                                   1. Exclude Abandoned follow-ups from duplicate check
*                                   2. Re-throw exceptions to display errors in UI
* - - - - - - - - - - ----------------------------------------------------------------------
*/
public with sharing class FollowUpVisitController {
    // method to create FollowUp with Parent Answers
    @AuraEnabled
    public static void createFollowUpwithParentAnswers(Id parentVisitId,String followUpNeeded, Date followUpDate) {
        try {
            //Fetch parent visit record
            //Fixed as part of CURD Violation : Mahesh
            Visit originalVisit =[
                Select Id, Follow_Up_Needed__c,Unit__c,VisitTypeId,Status,
                PlannedVisitStartTime,ContextId,PlaceId,VisitorId,Follow_Up_Date__c, X24_Hour_Violation__c,
                Inspection_Visit_Type__c,Provider__c,AccountId, Building__c
                from Visit where Id=:parentVisitId WITH SECURITY_ENFORCED LIMIT 1 
            ];
            
            /*if(originalVisit.Status != 'Completed' && originalVisit.Status != 'Abandoned'){
                throw new AuraHandledException('Follow-Up can only be created when Visit is Completed or Abandoned');
             }*/
            
            if(originalVisit.Status!='Completed'){
                throw new AuraHandledException('Follow-Up can only be created when Visit is completed');
            }
            
            //DHC-5590: Exclude Abandoned follow-ups from duplicate check - allows creating new follow-up when previous was abandoned
            Integer followUpCount =[Select COUNT() from Visit where ParentVisitId=:parentVisitId AND Status != 'Abandoned' WITH SECURITY_ENFORCED LIMIT 1];
            if(followUpCount>0){
                throw new AuraHandledException('A Follow-Up visit already exists');
            }
        
            
            List<AssessmentTask> parentAssessmentTasks = [
                Select Id,	ParentId from AssessmentTask 
                where ParentId =:parentVisitId WITH SECURITY_ENFORCED  LIMIT 49999];
            
            
            List<InspectionAssessmentInd> parentIndicators = [
                Select Id,AssessmentTaskId from InspectionAssessmentInd where 
                AssessmentTaskId IN :parentAssessmentTasks WITH SECURITY_ENFORCED  LIMIT 49999
                
            ];
            
            
            List<AssessmentIndValue> parentValues =[
                Select Id,	Visit__c, AssessmentIndDefinedValueId,AssessmentIndDefinedValue.Value,AssessmentIndDefinedValue.Name,SourceObjectId from 
                AssessmentIndValue where SourceObjectId IN:parentIndicators WITH SECURITY_ENFORCED  LIMIT 49999
            ];
            
            
            Boolean has24HourViolation=false;
            for(AssessmentIndValue record:parentValues){
                if(record.AssessmentIndDefinedValue.Value=='24-Hour Violation'){
                    has24HourViolation=true;
                    break;
                }
            }
            
            originalVisit.Follow_Up_Needed__c =followUpNeeded;
            originalVisit.Follow_Up_Date__c=followUpDate;
            originalVisit.X24_Hour_Violation__c=has24HourViolation?true:false;
            //Fixed as part of CURD Violation : Mahesh
            if(Schema.sObjectType.Visit.isUpdateable()){
                update originalVisit;
            } else {
                throw new AuraHandledException('Insufficient permissions to update Visit record. Please contact your administrator.');
            }
            
            Visit followUpVisit;
            //Create Follow-Up Visit
            if(followUpNeeded=='Yes'){
                followUpVisit = new Visit(
                ParentVisitId=originalVisit.Id,
                PlannedVisitStartTime=followUpDate,
                VisitTypeId=originalVisit.VisitTypeId,
                ContextId=originalVisit.ContextId,
                Unit__c=originalVisit.Unit__c,
                Building__c=originalVisit.Building__c, 
                PlaceId=originalVisit.PlaceId,
                VisitorId=originalVisit.VisitorId,
                Inspection_Visit_Type__c=originalVisit.X24_Hour_Violation__c?'24-Hour Follow-Up':'Follow-up',
                Provider__c= originalVisit.Provider__c,
                AccountId= originalVisit.AccountId
            );
            //Fixed as part of CURD Violation : Mahesh
            if(Schema.sObjectType.Visit.isCreateable()){
                insert followUpVisit;
            } else {
                throw new AuraHandledException('Insufficient permissions to create Follow-Up Visit. Please contact your administrator.');
            }
            }
        
            //Call Queueable class
            if(followUpVisit!=null && !test.isRunningTest()){
                System.enqueueJob(new FollowUpCopyJob(parentVisitId,followUpVisit.Id));
            }
        } catch(AuraHandledException ahe) {
            //DHC-5590: Re-throw AuraHandledException directly to preserve original message
            CreateLogMessage.logMessageRecord('createFollowUpwithParentAnswers', 'FollowUpVisitController', 'Error in createFollowUpwithParentAnswers method: ' + ahe.getMessage() + ' at line ' + ahe.getLineNumber(), 'ERROR');
            throw ahe;
        } catch(Exception e) {
            CreateLogMessage.logMessageRecord('createFollowUpwithParentAnswers', 'FollowUpVisitController', 'Error in createFollowUpwithParentAnswers method: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
            //DHC-5590: Re-throw other exceptions as AuraHandledException so errors display in UI
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Method to validate Follow-Up Yes selection (Unit and Building level)
    @AuraEnabled
    public static String validateFollowUpYes(Id parentVisitId) {
        try {
            // Get the unit and building from the parent visit
            Visit parentVisit = [
                SELECT Id, Unit__c, Building__c 
                FROM Visit 
                WHERE Id = :parentVisitId 
                WITH SECURITY_ENFORCED 
                LIMIT 1
            ];
            
            // Validation 1: Check for existing planned follow-up
            // If Unit__c is populated, check at unit level
            // If Unit__c is null, check at building level
            if (parentVisit.Unit__c != null) {
                // Unit-level check
                Integer plannedCount = [
                    SELECT COUNT() 
                    FROM Visit 
                    WHERE Unit__c = :parentVisit.Unit__c 
                    AND Status = 'Planned'
                    AND ParentVisitId != null
                    WITH SECURITY_ENFORCED 
                    LIMIT 1
                ];
                if (plannedCount > 0) {
                    return 'There is already a planned follow up visit for this unit.';
                }
            } else if (parentVisit.Building__c != null) {
                // Building-level check (when Unit__c is null)
                Integer plannedCount = [
                    SELECT COUNT() 
                    FROM Visit 
                    WHERE Building__c = :parentVisit.Building__c 
                    AND Unit__c = null
                    AND Status = 'Planned'
                    AND ParentVisitId != null
                    WITH SECURITY_ENFORCED 
                    LIMIT 1
                ];
                if (plannedCount > 0) {
                    return 'There is already a planned follow up visit for this building.';
                }
            }
            
            // Validation 2: Check if all inspections passed (same for unit and building)
            Integer totalCount = [
                SELECT COUNT() 
                FROM InspectionAssessmentInd 
                WHERE AssessmentTask.ParentId = :parentVisitId
                WITH SECURITY_ENFORCED
                LIMIT 49999
            ];
            
            if (totalCount > 0) {
                Integer passedCount = [
                    SELECT COUNT() 
                    FROM InspectionAssessmentInd 
                    WHERE AssessmentTask.ParentId = :parentVisitId 
                    AND Result = 'Pass'
                    WITH SECURITY_ENFORCED
                    LIMIT 49999
                ];
                
                if (totalCount == passedCount) {
                    return 'You do not need to schedule a follow-up because all inspection questions are marked as "PASS"';
                }
            }
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('validateFollowUpYes', 'FollowUpVisitController', 
                'Error in validateFollowUpYes method: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
        }
        
        return ''; // Empty string = validation passed
    }
    
    //Method to check Failed Inspections
    @AuraEnabled
    public static Boolean checkFailedInspections(Id parentVisitId){
        Integer failedCount;
        try {
                failedCount = [
                    Select COUNT() from InspectionAssessmentInd 
                    where AssessmentTask.ParentId=:parentVisitId and Result='Fail'
                    WITH SECURITY_ENFORCED LIMIT 1
                ];
        } catch(Exception e) {
            CreateLogMessage.logMessageRecord('checkFailedInspections', 'FollowUpVisitController', 'Error in checkFailedInspections method: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
        }
        return failedCount > 0;
    }
    
    // DHC-5368: Added method to update visit times and send building-level email notifications
    @InvocableMethod(label='Update Visit Scheduled Times' description='Updates PlannedVisitStartTime for visits based on selected unit IDs with 10-minute intervals between units')
    public static void updateVisitTimes(List<VisitSchedulingRequest> requests) {
        if (requests == null || requests.isEmpty()) {
            return;
        }
        
        VisitSchedulingRequest request = requests[0];
        
        if (String.isBlank(request.selectedUnitIds) || request.visitDateTime == null) {
            return;
        }
        
        try {
            // Parse the semicolon-separated string into a list
            List<String> selectedUnitIds = request.selectedUnitIds.split(';');
            
            if (selectedUnitIds.isEmpty()) {
                return;
            }
            
            // Query visits for the selected units - only Annual visits
            List<Visit> visitsToUpdate = [
                SELECT Id, Unit__c, PlannedVisitStartTime 
                FROM Visit 
                WHERE Unit__c IN :selectedUnitIds
                AND Inspection_Visit_Type__c = 'Annual'
                WITH SECURITY_ENFORCED
                LIMIT 1000
            ];
            System.debug('visitsToUpdate'+visitsToUpdate);
            
            if (visitsToUpdate.isEmpty()) {
                return;
            }
            
            // Create a map to track which unit index each unit ID corresponds to
            // This ensures visits for the same unit get the same time offset
            Map<String, Integer> unitIdToIndex = new Map<String, Integer>();
            for (Integer i = 0; i < selectedUnitIds.size(); i++) {
                unitIdToIndex.put(selectedUnitIds[i], i);
            }
            
            // Update the PlannedVisitStartTime for all matching visits
            // Each unit gets a 10-minute offset based on its position in the selection order
            // Unit 1: base time, Unit 2: base time + 10 mins, Unit 3: base time + 20 mins, etc.
            for (Visit visit : visitsToUpdate) {
                Integer unitIndex = unitIdToIndex.get(visit.Unit__c);
                if (unitIndex != null) {
                    // Add 10 minutes for each unit after the first one
                    Integer minutesToAdd = unitIndex * 10;
                    visit.PlannedVisitStartTime = request.visitDateTime.addMinutes(minutesToAdd);
                } else {
                    // Fallback to base time if unit not found in map
                    visit.PlannedVisitStartTime = request.visitDateTime;
                }
            }
            
            // Perform bulk update of visits
            //Fixed as part of CURD Violation : Mahesh
            if(Schema.sObjectType.Visit.isUpdateable()){
                update visitsToUpdate;
            } else {
                throw new AuraHandledException('Insufficient permissions to update Visit records. Please contact your administrator.');
            }
            
            // Update the EA_Schedule_Confirmed__c flag on the units to prevent future rescheduling
            List<Unit__c> unitsToUpdate = [
                SELECT Id, EA_Schedule_Confirmed__c
                FROM Unit__c 
                WHERE Id IN :selectedUnitIds
                WITH SECURITY_ENFORCED
                LIMIT 1000
            ];
            
            if (!unitsToUpdate.isEmpty()) {
                for (Unit__c unit : unitsToUpdate) {
                    unit.EA_Schedule_Confirmed__c = true;
                }
                //Fixed as part of CURD Violation : Mahesh
                if(Schema.sObjectType.Unit__c.isUpdateable()){
                    update unitsToUpdate;
                } else {
                    throw new AuraHandledException('Insufficient permissions to update Unit records. Please contact your administrator.');
                }
            }
            
            // Send building-level email notifications for annual visit scheduling
            // Provider gets ONE consolidated email with all units listed
            // Each HOH gets individual email in their preferred language
            List<Id> visitIds = new List<Id>();
            for (Visit v : visitsToUpdate) {
                visitIds.add(v.Id);
            }
            
            if (!visitIds.isEmpty()) {
                // Extract date from DateTime for the email
                Date scheduledDate = request.visitDateTime.date();
                
                // Call the email handler to send notifications
                // Provider emails are pulled from Building__c.EA_Program_Name__r.ParentId (Account)
                EA_CaseEmailHandler.sendBuildingLevelNotifications(
                    visitIds, 
                    request.buildingId,
                    request.buildingName, 
                    request.buildingAddress, 
                    scheduledDate
                );
            }
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('updateVisitTimes', 'FollowUpVisitController', 'Error in updateVisitTimes method: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
            throw new AuraHandledException('Error updating visits: ' + e.getMessage());
        }
    }
    
    public class VisitSchedulingRequest {
        @InvocableVariable(label='Selected Unit IDs' description='Semicolon-separated string of Unit IDs selected in the flow' required=true)
        public String selectedUnitIds;
        
        @InvocableVariable(label='Visit Date Time' description='The date and time for the visit' required=true)
        public DateTime visitDateTime;
        
        @InvocableVariable(label='Building ID' description='ID of the Building record for provider email lookup' required=false)
        public Id buildingId;
        
        @InvocableVariable(label='Building Name' description='Name of the building for email notifications' required=false)
        public String buildingName;
        
        @InvocableVariable(label='Building Address' description='Address of the building for email notifications' required=false)
        public String buildingAddress;
    }
    
}