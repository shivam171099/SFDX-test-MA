/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME             :   EA_AssessmentJunction_DataFix 
* @DESCRIPTION      :   Batch class to process Assessment records with status 'New' and create junction records
*                       between Assessment and PersonDisability__c based on EA_RequestedAccommodation__c matching
* @AUTHOR           :   Anshul Goel
* @DATE             :   03/10/2025(DD/MM/YYYY)
* MODIFICATION LOG:
* DEVELOPER                  DATE                        DESCRIPTION
* Anshul Goel                03/10/2025                  DHC-4877
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
*/
global class EA_AssessmentJunction_DataFix implements Database.Batchable<sObject> {
	global List<String> errorMessages = new List<String>();
    // Start Method to query Data
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Name, AssessmentStatus, EA_RequestedAccommodation__c, EA_ChildAssessmentCaseNumber__c,EA_ChildAssessmentCaseNumber__r.Renters_Contact__c, EA_PersonDisabilityChild__c ' +
                      'FROM Assessment WHERE AssessmentStatus != \'New\' AND EA_ChildAssessmentCaseNumber__c != null AND EA_PersonDisabilityChild__c != null WITH SECURITY_ENFORCED ';
        return Database.getQueryLocator(query);
    }
    // Execute Method to handle Logic
    global void execute(Database.BatchableContext bc, List<Assessment> assessments) {
        try {
            // Group assessments by case number
            Map<String, List<Assessment>> caseToAssessmentsMap = new Map<String, List<Assessment>>();
            List<EA_Disability_Assessment_Relationship__c> junctionRecords = new List<EA_Disability_Assessment_Relationship__c>();
            List<Assessment> DuplicateAssessments = new List<Assessment>();
            Set<String> caseNumbers = new Set<String>();
            List<Assessment> UpdateHOHForAssessmentList = new List<Assessment>();
            
            for(Assessment assess : assessments) {
                String caseNumber = assess.EA_ChildAssessmentCaseNumber__c;
                caseNumbers.add(caseNumber);
                if(!caseToAssessmentsMap.containsKey(caseNumber)) {
                    caseToAssessmentsMap.put(caseNumber, new List<Assessment>());
                }
                caseToAssessmentsMap.get(caseNumber).add(assess);
            }
            
            // Get all PersonDisability records for all cases in one query (moved outside loop)
            List<PersonDisability__c> allPersonDisabilities = [SELECT Id, EA_ReasonableAccomodationReason__c, Case__c, HouseholdMember__c
                   FROM PersonDisability__c WHERE Case__c IN :caseNumbers AND EA_ReasonableAccomodationReason__c != null WITH SECURITY_ENFORCED LIMIT 10000];
            
            // Group disabilities by case number and accommodation reason
            Map<String, Map<String, List<PersonDisability__c>>> caseToReasonToDisabilitiesMap = new Map<String, Map<String, List<PersonDisability__c>>>();
            
            for(PersonDisability__c pd : allPersonDisabilities) {
                String caseNumber = pd.Case__c;
                if(!caseToReasonToDisabilitiesMap.containsKey(caseNumber)) {
                    caseToReasonToDisabilitiesMap.put(caseNumber, new Map<String, List<PersonDisability__c>>());
                }
                
                if(pd.EA_ReasonableAccomodationReason__c != null) {
                    List<String> reasons = pd.EA_ReasonableAccomodationReason__c.split(';');
                    for(String reason : reasons) {
                        reason = reason.trim();
                        if(!caseToReasonToDisabilitiesMap.get(caseNumber).containsKey(reason)) {
                            caseToReasonToDisabilitiesMap.get(caseNumber).put(reason, new List<PersonDisability__c>());
                        }
                        caseToReasonToDisabilitiesMap.get(caseNumber).get(reason).add(pd);
                    }
                }
            }
           
            // Process each case to find unique assessments and create junction records
            for(String caseNumber : caseToAssessmentsMap.keySet()) {
                Map<String, Assessment> uniqueAssessments = new Map<String, Assessment>();
                // This Logic is created if we need requirment to delete duplicate assessments.
                for(Assessment assess : caseToAssessmentsMap.get(caseNumber)) {
	                String accommodationType = assess.EA_RequestedAccommodation__c;
	                if(!uniqueAssessments.containsKey(accommodationType)) {
	                    uniqueAssessments.put(accommodationType, assess);
	                }Else{
	                	DuplicateAssessments.add(assess);
	                }
	            }
	            
	            // Get the disabilities map for this case
                Map<String, List<PersonDisability__c>> reasonToDisabilitiesMap = caseToReasonToDisabilitiesMap.get(caseNumber);
                if(reasonToDisabilitiesMap == null) {
                    reasonToDisabilitiesMap = new Map<String, List<PersonDisability__c>>();
                }
	            
	            // Create junction records for matching assessments and disabilities
	            //for(Assessment assess : caseToAssessmentsMap.get(caseNumber)) {
	            for(Assessment assess : uniqueAssessments.Values()) {
	                String assessmentReason = assess.EA_RequestedAccommodation__c;
	                
	                if(reasonToDisabilitiesMap.containsKey(assessmentReason)) {
	                    for(PersonDisability__c matchingDisability : reasonToDisabilitiesMap.get(assessmentReason)) {
                            EA_Disability_Assessment_Relationship__c junctionRecord = new EA_Disability_Assessment_Relationship__c();
                            junctionRecord.Assessment__c = assess.Id;
                            junctionRecord.Disability_Information__c = matchingDisability.Id;
                            junctionRecords.add(junctionRecord);
	                    }
	                }
                    assess.EA_ChildAssessmentContactNumber__c = assess.EA_ChildAssessmentCaseNumber__r.Renters_Contact__c;
                    UpdateHOHForAssessmentList.add(assess);
	            }
	        }
	        // Insert junction records if any exist
            if(!junctionRecords.isEmpty() && Schema.sObjectType.EA_Disability_Assessment_Relationship__c.isCreateable()) {
                Insert junctionRecords;
            }
            If(!DuplicateAssessments.isEmpty()){
                Delete DuplicateAssessments;
            }
            If(!UpdateHOHForAssessmentList.isEmpty()){
                Update UpdateHOHForAssessmentList;
            }
        } catch(Exception e) {
            CreateLogMessage.logMessageRecord('execute', 'EA_AssessmentJunctionBatch', 'Error in execute method: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
        }
    }
    // finish Method to handle post execution logic
    global void finish(Database.BatchableContext bc) {
    	AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, CompletedDate FROM AsyncApexJob WHERE Id = :bc.getJobId()];
    	CreateLogMessage.logMessageRecord('finish', 'EA_AssessmentJunctionBatch', job.Status, 'INFO');
    }
}