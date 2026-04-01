/*
------------------------------------------------
* @NAME             :   EA_BuildingCompletionPDFCtrl 
* @DESCRIPTION      :   Controller for Building-level Completion Report PDF.
*                       Supports visitType parameter:
*                       - 'Annual' (default): Shows Annual + Building & Common Area visits
*                       - 'Follow-up': Shows only Follow-up visits
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   11/03/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_BuildingCompletionPDFCtrl {
    
    // Building properties
    public Building__c buildingRecord { get; set; }
    public String buildingName { get; set; }
    public String scheduledDateFormatted { get; set; }
    public String closedDateFormatted { get; set; }
    public String visitIdsDisplay { get; set; }
    
    // Common Area Visit data
    public Visit commonAreaVisit { get; set; }
    public List<InspectionAssessmentInd> commonAreaFailedAssessments { get; set; }
    public List<InspectionAssessmentInd> commonAreaDispositionAssessments { get; set; }
    public Boolean hasCommonAreaVisit { get; set; }
    
    // Unit Visits data
    public List<UnitVisitWrapper> unitVisits { get; set; }
    public Boolean hasUnitVisits { get; set; }
    
    // Maps for assessment data (shared across all visits)
    public Map<Id, List<ContentVersion>> assessmentImagesMap { get; set; }
    public Map<Id, List<AssessmentIndValue>> assessmentValuesMap { get; set; }
    public Map<Id, String> assessmentAnswersMap { get; set; }
    public Map<Id, String> assessmentTaskNamesMap { get; set; }
    public Map<Id, String> assessmentQuestionNamesMap { get; set; }
    public Map<Id, String> assessmentCommentsMap { get; set; }
    public Map<Id, Boolean> hasImagesMap { get; set; }
    
    // Constructor
    public EA_BuildingCompletionPDFCtrl() {
        this.commonAreaFailedAssessments = new List<InspectionAssessmentInd>();
        this.commonAreaDispositionAssessments = new List<InspectionAssessmentInd>();
        this.unitVisits = new List<UnitVisitWrapper>();
        this.assessmentImagesMap = new Map<Id, List<ContentVersion>>();
        this.assessmentValuesMap = new Map<Id, List<AssessmentIndValue>>();
        this.assessmentAnswersMap = new Map<Id, String>();
        this.assessmentTaskNamesMap = new Map<Id, String>();
        this.assessmentQuestionNamesMap = new Map<Id, String>();
        this.assessmentCommentsMap = new Map<Id, String>();
        this.hasImagesMap = new Map<Id, Boolean>();
        this.hasCommonAreaVisit = false;
        this.hasUnitVisits = false;
    }
    
    // Visit type filter parameter (Annual or Follow-up)
    public String visitTypeFilter { get; set; }
    
    // Initialize page method called from VF page
    public void initializePage() {
        String buildingId = ApexPages.currentPage().getParameters().get('buildingId');
        // Get visitType parameter - defaults to 'Annual' if not specified
        this.visitTypeFilter = ApexPages.currentPage().getParameters().get('visitType');
        if (String.isBlank(this.visitTypeFilter)) {
            this.visitTypeFilter = 'Annual'; // Default to Annual + Building & Common Area
        }
        if (String.isNotBlank(buildingId)) {
            loadBuildingData(buildingId);
        }
    }
    
    // Load all data for the building
    private void loadBuildingData(String buildingId) {
        try {
            // Get building record
            List<Building__c> buildings = [
                SELECT Id, Name 
                FROM Building__c 
                WHERE Id = :buildingId 
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
            
            if (buildings.isEmpty()) {
                return;
            }
            
            this.buildingRecord = buildings[0];
            this.buildingName = this.buildingRecord.Name;
            
            // Get all completed visits for this building today
            Date todayDate = Date.today();
            DateTime startOfDay = DateTime.newInstance(todayDate, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(todayDate, Time.newInstance(23, 59, 59, 999));
            
            // Determine which visit types to query based on visitTypeFilter
            // visitType=Annual -> Query Annual + Building & Common Area
            // visitType=Follow-up -> Query only Follow-up
            List<String> visitTypesToQuery = new List<String>();
            if (this.visitTypeFilter == 'Follow-up') {
                visitTypesToQuery.add('Follow-up');
            } else {
                // Default: Annual + Building & Common Area
                visitTypesToQuery.add('Annual');
                visitTypesToQuery.add('Building & Common Area');
            }
            
            List<Visit> allVisits = [
                SELECT Id, Name, Status, PlannedVisitStartTime, ActualVisitEndTime,
                       Unit__c, Unit__r.Name, Inspection_Visit_Type__c, Building__c,
                       Provider__r.EA_Inspection_Provider_Contact_1__c,
                       Provider__r.EA_Inspection_Provider_Contact_2__c,
                       Provider__r.EA_Inspection_Provider_Contact_3__c,
                       Provider__r.EA_Inspection_Provider_Contact_4__c,
                       Provider__r.EA_Inspection_Provider_Contact_5__c,
                       Provider__r.EA_Inspection_Provider_Contact_6__c,
                       Provider__r.EA_Inspection_Provider_Contact_7__c
                FROM Visit 
                WHERE Status = 'Completed'
                AND Inspection_Visit_Type__c IN :visitTypesToQuery
                AND ActualVisitEndTime >= :startOfDay
                AND ActualVisitEndTime <= :endOfDay
                AND (Building__c = :buildingId OR Unit__r.Building__c = :buildingId)
                WITH SECURITY_ENFORCED
                ORDER BY Unit__r.Name NULLS FIRST
                LIMIT 500
            ];
            
            if (allVisits.isEmpty()) {
                return;
            }
            
            // Process visits and build display data
            processVisits(allVisits);
            
        } catch (Exception e) {
            System.debug('Error loading building data: ' + e.getMessage());
            CreateLogMessage.logMessageRecord('EA_BuildingCompletionPDFCtrl', 'loadBuildingData', 
                e.getMessage() + ' at line ' + e.getLineNumber(), 'ERROR');
        }
    }
    
    // Process all visits for the building
    private void processVisits(List<Visit> allVisits) {
        List<String> visitNames = new List<String>();
        DateTime earliestScheduled = null;
        DateTime latestClosed = null;
        List<InspectionAssessmentInd> allAssessments = new List<InspectionAssessmentInd>();
        Set<Id> allVisitIds = new Set<Id>();
        
        for (Visit v : allVisits) {
            visitNames.add(v.Name);
            allVisitIds.add(v.Id);
            
            // Track earliest scheduled and latest closed dates
            if (v.PlannedVisitStartTime != null) {
                if (earliestScheduled == null || v.PlannedVisitStartTime < earliestScheduled) {
                    earliestScheduled = v.PlannedVisitStartTime;
                }
            }
            if (v.ActualVisitEndTime != null) {
                if (latestClosed == null || v.ActualVisitEndTime > latestClosed) {
                    latestClosed = v.ActualVisitEndTime;
                }
            }
            
            // Separate common area vs unit visits
            if (v.Inspection_Visit_Type__c == 'Building & Common Area') {
                this.commonAreaVisit = v;
                this.hasCommonAreaVisit = true;
            } else if ((v.Inspection_Visit_Type__c == 'Annual' || v.Inspection_Visit_Type__c == 'Follow-up') && v.Unit__c != null) {
                // Both Annual and Follow-up visits are unit-level visits
                UnitVisitWrapper wrapper = new UnitVisitWrapper();
                wrapper.visit = v;
                wrapper.unitName = v.Unit__r.Name;
                wrapper.failedAssessments = new List<InspectionAssessmentInd>();
                wrapper.dispositionAssessments = new List<InspectionAssessmentInd>();
                this.unitVisits.add(wrapper);
            }
        }
        
        this.hasUnitVisits = !this.unitVisits.isEmpty();
        this.visitIdsDisplay = String.join(visitNames, ', ');
        this.scheduledDateFormatted = earliestScheduled != null ? 
            earliestScheduled.format('MM/dd/yyyy', 'America/New_York') : '';
        this.closedDateFormatted = latestClosed != null ? 
            latestClosed.format('MM/dd/yyyy', 'America/New_York') : '';
        
        // Get all assessments for all visits
        loadAssessmentsForVisits(allVisitIds);
    }
    
    // Load assessments for all visits
    private void loadAssessmentsForVisits(Set<Id> visitIds) {
        if (visitIds.isEmpty()) {
            return;
        }
        
        // Query all failed assessments
        List<InspectionAssessmentInd> failedAssessments = [
            SELECT Id, Name, AssessmentIndDefinition.Name, Comment__c, Result,
                   AssessmentTaskId, AssessmentTask.Name, TextFieldResponse, 
                   DecimalFieldResponse, Visit__c
            FROM InspectionAssessmentInd 
            WHERE Visit__c IN :visitIds 
            AND Result = 'Fail'
            AND AssessmentTask.Name != 'Disposition Details'
            WITH SECURITY_ENFORCED
            ORDER BY AssessmentIndDefinition.Name
            LIMIT 49999
        ];
        
        // Query all disposition assessments
        List<InspectionAssessmentInd> dispositionAssessments = [
            SELECT Id, Name, AssessmentIndDefinition.Name, Comment__c, Result,
                   AssessmentTaskId, AssessmentTask.Name, TextFieldResponse, 
                   DecimalFieldResponse, Visit__c
            FROM InspectionAssessmentInd 
            WHERE Visit__c IN :visitIds 
            AND AssessmentTask.Name = 'Disposition Details'
            WITH SECURITY_ENFORCED
            ORDER BY AssessmentIndDefinition.Name
            LIMIT 49999
        ];
        
        // Build maps for visit to assessments
        Map<Id, List<InspectionAssessmentInd>> visitToFailedMap = new Map<Id, List<InspectionAssessmentInd>>();
        Map<Id, List<InspectionAssessmentInd>> visitToDispositionMap = new Map<Id, List<InspectionAssessmentInd>>();
        
        for (Id visitId : visitIds) {
            visitToFailedMap.put(visitId, new List<InspectionAssessmentInd>());
            visitToDispositionMap.put(visitId, new List<InspectionAssessmentInd>());
        }
        
        for (InspectionAssessmentInd assessment : failedAssessments) {
            visitToFailedMap.get(assessment.Visit__c).add(assessment);
        }
        
        for (InspectionAssessmentInd assessment : dispositionAssessments) {
            visitToDispositionMap.get(assessment.Visit__c).add(assessment);
        }
        
        // Assign assessments to common area visit
        if (this.hasCommonAreaVisit && this.commonAreaVisit != null) {
            this.commonAreaFailedAssessments = visitToFailedMap.get(this.commonAreaVisit.Id);
            this.commonAreaDispositionAssessments = visitToDispositionMap.get(this.commonAreaVisit.Id);
        }
        
        // Assign assessments to unit visits
        for (UnitVisitWrapper wrapper : this.unitVisits) {
            wrapper.failedAssessments = visitToFailedMap.get(wrapper.visit.Id);
            wrapper.dispositionAssessments = visitToDispositionMap.get(wrapper.visit.Id);
            wrapper.hasFailedAssessments = !wrapper.failedAssessments.isEmpty();
            wrapper.hasDispositionAssessments = !wrapper.dispositionAssessments.isEmpty();
        }
        
        // Combine all assessments for processing
        List<InspectionAssessmentInd> allAssessments = new List<InspectionAssessmentInd>();
        allAssessments.addAll(failedAssessments);
        allAssessments.addAll(dispositionAssessments);
        
        if (!allAssessments.isEmpty()) {
            // Get assessment values and images
            this.assessmentValuesMap = getAssessmentValues(allAssessments);
            this.assessmentImagesMap = getAssessmentImages(allAssessments);
            
            // Process all assessment data
            for (InspectionAssessmentInd assessment : allAssessments) {
                // Process answer
                String answer = getAssessmentAnswer(assessment, this.assessmentValuesMap.get(assessment.Id));
                this.assessmentAnswersMap.put(assessment.Id, answer);
                
                // Process task name
                String taskName = (assessment.AssessmentTask?.Name != null) ? 
                    assessment.AssessmentTask.Name : 'No task assigned';
                this.assessmentTaskNamesMap.put(assessment.Id, taskName);
                
                // Process question name  
                String questionName = (assessment.AssessmentIndDefinition?.Name != null) ? 
                    assessment.AssessmentIndDefinition.Name : 'No question';
                this.assessmentQuestionNamesMap.put(assessment.Id, questionName);
                
                // Process comment (Notes column)
                String comment = String.isNotBlank(assessment.Comment__c) ? assessment.Comment__c : '';
                this.assessmentCommentsMap.put(assessment.Id, comment);
                
                // Process images check
                List<ContentVersion> images = this.assessmentImagesMap.get(assessment.Id);
                this.hasImagesMap.put(assessment.Id, images != null && !images.isEmpty());
            }
        }
    }
    
    // Get assessment values for assessments
    private Map<Id, List<AssessmentIndValue>> getAssessmentValues(List<InspectionAssessmentInd> assessments) {
        Map<Id, List<AssessmentIndValue>> valuesMap = new Map<Id, List<AssessmentIndValue>>();
        
        if (assessments.isEmpty()) {
            return valuesMap;
        }
        
        Set<Id> assessmentIds = new Set<Id>();
        for (InspectionAssessmentInd assessment : assessments) {
            assessmentIds.add(assessment.Id);
            valuesMap.put(assessment.Id, new List<AssessmentIndValue>());
        }
        
        try {
            List<AssessmentIndValue> assessmentValues = [
                SELECT Id, SourceObjectId, AssessmentIndDefinedValueId,
                       AssessmentIndDefinedValue.Name, AssessmentIndDefinedValue.Value
                FROM AssessmentIndValue 
                WHERE SourceObjectId IN :assessmentIds
                WITH SECURITY_ENFORCED
                ORDER BY AssessmentIndDefinedValue.Value
                LIMIT 49999
            ];
            
            for (AssessmentIndValue value : assessmentValues) {
                valuesMap.get(value.SourceObjectId).add(value);
            }
        } catch (Exception e) {
            System.debug('Error getting assessment values: ' + e.getMessage());
        }
        
        return valuesMap;
    }
    
    // Process assessment answers
    private String getAssessmentAnswer(InspectionAssessmentInd assessment, List<AssessmentIndValue> values) {
        if (values != null && !values.isEmpty()) {
            List<String> optionNames = new List<String>();
            for (AssessmentIndValue value : values) {
                if (value.AssessmentIndDefinedValue?.Value != null) {
                    optionNames.add(value.AssessmentIndDefinedValue.Value);
                }
            }
            if (!optionNames.isEmpty()) {
                return String.join(optionNames, ', ');
            }
        }
        
        if (String.isNotBlank(assessment.TextFieldResponse)) {
            return assessment.TextFieldResponse;
        }
        
        if (assessment.DecimalFieldResponse != null) {
            return String.valueOf(assessment.DecimalFieldResponse);
        }
        
        return 'No selection';
    }
    
    // Retrieve images associated with assessment indicators
    private Map<Id, List<ContentVersion>> getAssessmentImages(List<InspectionAssessmentInd> assessments) {
        Map<Id, List<ContentVersion>> imageMap = new Map<Id, List<ContentVersion>>();

        if (assessments == null || assessments.isEmpty()) {
            return imageMap;
        }

        Set<Id> indicatorIds = new Set<Id>();
        for (InspectionAssessmentInd ia : assessments) {
            if (ia.Id != null) {
                indicatorIds.add(ia.Id);
                imageMap.put(ia.Id, new List<ContentVersion>());
            }
        }
        
        if (indicatorIds.isEmpty()) {
            return imageMap;
        }

        try {
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId, LinkedEntityId, 
                       ContentDocument.LatestPublishedVersion.Id,
                       ContentDocument.LatestPublishedVersion.Title,
                       ContentDocument.LatestPublishedVersion.FileType
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :indicatorIds
                AND ContentDocument.LatestPublishedVersion.Id != null
            ];

            for (ContentDocumentLink link : links) {
                ContentVersion cv = new ContentVersion(
                    Id = link.ContentDocument.LatestPublishedVersion.Id,
                    ContentDocumentId = link.ContentDocumentId,
                    Title = link.ContentDocument.LatestPublishedVersion.Title
                );
                imageMap.get(link.LinkedEntityId).add(cv);
            }
        } catch (Exception e) {
            System.debug('Error getting assessment images: ' + e.getMessage());
        }

        return imageMap;
    }
    
    // Format report generation date
    public String getReportGeneratedDateFormatted() {
        return DateTime.now().format('MM/dd/yyyy hh:mm a', 'America/New_York');
    }
    
    // Wrapper class for unit visit data
    public class UnitVisitWrapper {
        public Visit visit { get; set; }
        public String unitName { get; set; }
        public List<InspectionAssessmentInd> failedAssessments { get; set; }
        public List<InspectionAssessmentInd> dispositionAssessments { get; set; }
        public Boolean hasFailedAssessments { get; set; }
        public Boolean hasDispositionAssessments { get; set; }
        
        public UnitVisitWrapper() {
            this.failedAssessments = new List<InspectionAssessmentInd>();
            this.dispositionAssessments = new List<InspectionAssessmentInd>();
            this.hasFailedAssessments = false;
            this.hasDispositionAssessments = false;
        }
    }
}