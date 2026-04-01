/*
------------------------------------------------
* @NAME             :   EA_InspectionCompletionPDFHandler 
* @DESCRIPTION      :   Creates PDF attachment for email
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   8/12/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_InspectionCompletionPDFHandler {
    
    // Properties for Visualforce page
    public Visit visitRecord { get; set; }
    public List<InspectionAssessmentInd> failedAssessments { get; set; }
    public List<InspectionAssessmentInd> dispositionAssessments { get; set; }
    public Map<Id, List<ContentVersion>> assessmentImagesMap { get; set; }
    public Map<Id, List<AssessmentIndValue>> assessmentValuesMap { get; set; }
    public Map<Id, String> assessmentAnswersMap { get; set; }
    public Map<Id, String> assessmentTaskNamesMap { get; set; }
    public Map<Id, String> assessmentQuestionNamesMap { get; set; }
    public Map<Id, Boolean> hasImagesMap { get; set; }
    
    // EST timezone date formatting methods to fix +1 day issue in production
    public String getScheduledDateFormatted() {
        if (visitRecord != null && visitRecord.PlannedVisitStartTime != null) {
            return visitRecord.PlannedVisitStartTime.format('MM/dd/yyyy', 'America/New_York');
        }
        return '';
    }
    
   // Formats the actual visit end time to EST timezone to prevent +1 day issues in production
    public String getClosedDateFormatted() {
        if (visitRecord != null && visitRecord.ActualVisitEndTime != null) {
            return visitRecord.ActualVisitEndTime.format('MM/dd/yyyy', 'America/New_York');
        }
        return '';
    }
    //Formats the current date and time for report generation timestamp in EST timezone
    public String getReportGeneratedDateFormatted() {
        return DateTime.now().format('MM/dd/yyyy hh:mm a', 'America/New_York');
    }
    
    // Constructor for VF page
    public EA_InspectionCompletionPDFHandler() {
        this.failedAssessments = new List<InspectionAssessmentInd>();
        this.dispositionAssessments = new List<InspectionAssessmentInd>();
        this.assessmentImagesMap = new Map<Id, List<ContentVersion>>();
        this.assessmentValuesMap = new Map<Id, List<AssessmentIndValue>>();
        this.assessmentAnswersMap = new Map<Id, String>();
        this.assessmentTaskNamesMap = new Map<Id, String>();
        this.assessmentQuestionNamesMap = new Map<Id, String>();
        this.hasImagesMap = new Map<Id, Boolean>();
    }
    
    // Initialize page method called from VF page
    public void initializePage() {
        String visitIdParam = ApexPages.currentPage().getParameters().get('visitId');
        if (String.isNotBlank(visitIdParam)) {
            try {
                // Validate parameter is a valid Salesforce ID to prevent XSS attacks
                Id visitId = Id.valueOf(visitIdParam);
                loadDataForVF(String.valueOf(visitId));
            } catch (StringException e) {
                // Invalid ID format - do not process
                System.debug('Invalid visitId parameter format');
            }
        }
    }
    
    // Load data for VF page - retrieves visit record, assessments, and builds maps for display
    private void loadDataForVF(String visitId) {
        try {
            // Get visit record
            this.visitRecord = [SELECT Id, Name, Status, Account.Name, PlannedVisitStartTime, ActualVisitEndTime, Unit__r.Name
                               FROM Visit 
                               WHERE Id = :visitId 
                               WITH SECURITY_ENFORCED
                               LIMIT 1];
            
            // Get failed and disposition assessments
            this.failedAssessments = getFailedAssessments(visitId);
            this.dispositionAssessments = getDispositionAssessments(visitId);
            
            // Combine lists for efficient processing
            List<InspectionAssessmentInd> allAssessments = new List<InspectionAssessmentInd>();
            allAssessments.addAll(this.failedAssessments);
            allAssessments.addAll(this.dispositionAssessments);
            
            if (allAssessments.isEmpty()) {
                return; // Exit early if no assessments
            }
            
            // Get assessment values and images in parallel
            this.assessmentValuesMap = getAssessmentValues(allAssessments);
            this.assessmentImagesMap = getAssessmentImages(allAssessments);
            
            // Initialize maps
            this.assessmentAnswersMap = new Map<Id, String>();
            this.assessmentTaskNamesMap = new Map<Id, String>();
            this.assessmentQuestionNamesMap = new Map<Id, String>();
            this.hasImagesMap = new Map<Id, Boolean>();
            
            // Process all assessment data in a single loop to build display maps
            for (InspectionAssessmentInd assessment : allAssessments) {
                // Process answer - optimized to avoid nested loop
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
                
                // Process images check
                List<ContentVersion> images = this.assessmentImagesMap.get(assessment.Id);
                this.hasImagesMap.put(assessment.Id, images != null && !images.isEmpty());
            }
            
        } catch (Exception e) {
            System.debug('Error loading VF data: ' + e.getMessage());
        }
    }
    
    // Process assessment answers by checking selected options, text response, or decimal response
    private String getAssessmentAnswer(InspectionAssessmentInd assessment, List<AssessmentIndValue> values) {
        // Check for selected options first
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
        
        // Check text response
        if (String.isNotBlank(assessment.TextFieldResponse)) {
            return assessment.TextFieldResponse;
        }
        
        // Check decimal response
        if (assessment.DecimalFieldResponse != null) {
            return String.valueOf(assessment.DecimalFieldResponse);
        }
        
        return 'No selection';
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
            // Initialize empty list for each assessment ID
            valuesMap.put(assessment.Id, new List<AssessmentIndValue>());
        }
        
        try {
            List<AssessmentIndValue> assessmentValues = [SELECT Id, SourceObjectId, AssessmentIndDefinedValueId,
                                                               AssessmentIndDefinedValue.Name, AssessmentIndDefinedValue.Value
                                                        FROM AssessmentIndValue 
                                                        WHERE SourceObjectId IN :assessmentIds
                                                        WITH SECURITY_ENFORCED
                                                        ORDER BY AssessmentIndDefinedValue.Value
                                                        LIMIT 49999];
            
            for (AssessmentIndValue value : assessmentValues) {
                valuesMap.get(value.SourceObjectId).add(value);
            }
        } catch (Exception e) {
            System.debug('Error getting assessment values: ' + e.getMessage());
        }
        
        return valuesMap;
    }
    
    // Send inspection completion email with PDF attachment for failed assessments
    @InvocableMethod(label='Send Inspection Email with PDF' description='Sends inspection completion email with PDF attachment for failed assessments')  
    public static void sendInspectionEmailWithPDF(List<Id> visitIds) {
        
        try {
            if (visitIds?.isEmpty() != false) {
                return;
            }
            
            // Query required data upfront
            OrgWideEmailAddress oweaList = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
            EmailTemplate emailTemp = [SELECT Id, Subject, Body FROM EmailTemplate WHERE DeveloperName = 'EA_Inspections_Completion_Notice' LIMIT 1];
            
            List<Visit> visitRecords = [SELECT Id, Name, Status, Account.Name, Unit__r.Name,
                                              Unit__r.Building__r.Name,
                                              Unit__r.EA_Program_Name__r.Name,
                                              Building__r.Name,
                                              Building__r.EA_Program_Name__r.Name,
                                              Inspection_Visit_Type__c,
                                              Provider__r.EA_Inspection_Provider_Contact_1__c,
                                              Provider__r.EA_Inspection_Provider_Contact_2__c,
                                              Provider__r.EA_Inspection_Provider_Contact_3__c,
                                              Provider__r.EA_Inspection_Provider_Contact_4__c,
                                              Provider__r.EA_Inspection_Provider_Contact_5__c,
                                              Provider__r.EA_Inspection_Provider_Contact_6__c,
                                              Provider__r.EA_Inspection_Provider_Contact_7__c,
                                              Provider__r.EA_Regional_Director_Contact__r.Email,
                                              Provider__r.EA_Contract_Manager__r.Email,
                                              Visitor.Email,
                                              Provider__r.Name
                                       FROM Visit 
                                       WHERE Id IN :visitIds 
                                       LIMIT 1];
            
            if (visitRecords.isEmpty() || oweaList == null || emailTemp == null) {
                return;
            }
            
            Visit visitRecord = visitRecords[0];
            
            // Check assessments early
            List<InspectionAssessmentInd> failedAssessments = getFailedAssessments(visitRecord.Id);
            List<InspectionAssessmentInd> dispositionAssessments = getDispositionAssessments(visitRecord.Id);
            
            if (failedAssessments.isEmpty() && dispositionAssessments.isEmpty()) {
                return; // No assessments to report
            }
            
            // Create email message
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setOrgWideEmailAddressId(oweaList.Id);
            mail.setSaveAsActivity(false);
            
            // Render the VF email template to get subject and body
            Id targetObjectId = getUserIdForEmail(visitRecord.Provider__r.EA_Regional_Director_Contact__r.Email);
            
            Messaging.SingleEmailMessage renderedEmail = Messaging.renderStoredEmailTemplate(
                emailTemp.Id, 
                targetObjectId,  // targetObjectId
                visitRecord.Id   // whatId (Visit)
            );
            
            String emailSubject = renderedEmail.getSubject();
            String htmlBody = renderedEmail.getHtmlBody();
            
            // Replace Building Name placeholder - use direct Building for Building & Common Area visits, otherwise use Unit's Building
            String buildingName = visitRecord.Inspection_Visit_Type__c == 'Building & Common Area' 
                ? visitRecord.Building__r?.Name 
                : visitRecord.Unit__r?.Building__r?.Name;
            htmlBody = htmlBody.replace('[BUILDING_NAME]', String.isNotBlank(buildingName) ? buildingName : 'N/A');
            
            // Replace Program Name placeholder - use direct Building's Program for Building & Common Area visits, otherwise use Unit's Program
            String programName = visitRecord.Inspection_Visit_Type__c == 'Building & Common Area' 
                ? visitRecord.Building__r?.EA_Program_Name__r?.Name 
                : visitRecord.Unit__r?.EA_Program_Name__r?.Name;
            htmlBody = htmlBody.replace('[PROGRAM_NAME]', String.isNotBlank(programName) ? programName : 'N/A');
            
            // Replace Unit Name section - hide for Building & Common Area visits
            if (visitRecord.Inspection_Visit_Type__c == 'Building & Common Area') {
                htmlBody = htmlBody.replace('[UNIT_NAME_SECTION]', '');
            } else {
                String unitNameHtml = '<b>Unit Name:</b> ' + (visitRecord.Unit__r?.Name != null ? visitRecord.Unit__r.Name : 'N/A') + ' <br/>';
                htmlBody = htmlBody.replace('[UNIT_NAME_SECTION]', unitNameHtml);
            }
            
            // Replace deficiency notice placeholder - show for all inspection types EXCEPT 24-Hour Follow-Up
            if (visitRecord.Inspection_Visit_Type__c != '24-Hour Follow-Up') {
                String deficiencyNotice = 'Please note that <b>all deficiencies must be corrected within 60 days of receiving the inspection report. If any listed deficiencies cannot be completed within this timeframe, it is your responsibility to submit an extension request in writing to your assigned Inspector and copy  the Director of Inspectional Services on your request.</b> A follow up inspection will be scheduled to confirm that all required corrections have been completed.<br/><br/>';
                htmlBody = htmlBody.replace('[DEFICIENCY_NOTICE]', deficiencyNotice);
            } else {
                // For 24-Hour Follow-Up, remove the placeholder (no deficiency notice)
                htmlBody = htmlBody.replace('[DEFICIENCY_NOTICE]', '');
            }
            
            mail.setSubject(emailSubject);
            mail.setHtmlBody(htmlBody);
            
            // Collect email addresses from provider contact fields
            List<String> toAddresses = collectProviderContactEmails(visitRecord);
            if (toAddresses.isEmpty()) {
                return; // No recipient emails available
            }
            
            List<String> ccAddresses = collectCcEmails(visitRecord);
            
            // Set email addresses
            mail.setToAddresses(toAddresses);
            if (!ccAddresses.isEmpty()) {
                mail.setCcAddresses(ccAddresses);
            }
            
            // Generate and attach PDF
            Blob pdfBlob = generateFailedAssessmentsPDF(visitRecord, failedAssessments);
            if (pdfBlob != null) {
                String fileName = 'Inspection_Completion_Report_' + visitRecord.Name + '.pdf';
                
                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.setFileName(fileName);
                attachment.setBody(pdfBlob);
                attachment.setContentType('application/pdf');
                mail.setFileAttachments(new List<Messaging.EmailFileAttachment>{attachment});
                
                // Attach PDF to Visit record
                try {
                    attachPDFToVisit(visitRecord.Id, pdfBlob, fileName);
                } catch (Exception attachEx) {
                    CreateLogMessage.logMessageRecord('InspectionCompletionPDFHandler', 'sendInspectionEmailWithPDF', 
                        'Failed to attach PDF to Visit: ' + attachEx.getMessage(), 'ERROR');
                }
            }
            
            // Send email
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail});
            
        } catch (Exception excp) {
            CreateLogMessage.logMessageRecord('InspectionCompletionPDFHandler', 'sendInspectionEmailWithPDF', 
                excp.getMessage() + '>>Line No.' + excp.getLineNumber(), 'ERROR');
        }
    }
    
    // Get user ID by email address for email template merge fields, with fallback to current user
    private static Id getUserIdForEmail(String email) {
        if (String.isNotBlank(email)) {
            List<User> targetUsers = [SELECT Id FROM User WHERE Email = :email AND IsActive = true LIMIT 1];
            if (!targetUsers.isEmpty()) {
                return targetUsers[0].Id;
            }
        }
        return UserInfo.getUserId(); // Default fallback
    }
    
    // Collect all non-blank provider inspection contact emails from the visit record
    private static List<String> collectProviderContactEmails(Visit visitRecord) {
        List<String> emails = new List<String>();
        String[] contactFields = new String[] {
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_1__c,
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_2__c,
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_3__c,
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_4__c,
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_5__c,
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_6__c,
            visitRecord.Provider__r.EA_Inspection_Provider_Contact_7__c
        };
        
        for (String email : contactFields) {
            if (String.isNotBlank(email)) {
                emails.add(email);
            }
        }
        return emails;
    }
    
    // Collect CC email addresses including Alberto's email and visit-related contacts
    private static List<String> collectCcEmails(Visit visitRecord) {
        List<String> ccEmails = new List<String>();
        
        if (String.isNotBlank(System.Label.EA_AlbertoEmail)) {
            ccEmails.add(System.Label.EA_AlbertoEmail);
        }
        
        String[] ccFields = new String[] {
            visitRecord.Provider__r.EA_Regional_Director_Contact__r.Email,
            visitRecord.Provider__r.EA_Contract_Manager__r.Email,
            visitRecord.Visitor.Email
        };
        
        for (String email : ccFields) {
            if (String.isNotBlank(email)) {
                ccEmails.add(email);
            }
        }
        return ccEmails;
    }
    
    // Get failed assessments for the visit
    private static List<InspectionAssessmentInd> getFailedAssessments(Id visitId) {
        return [SELECT Id, Name, AssessmentIndDefinition.Name, Comment__c, Result,
                       AssessmentTaskId, AssessmentTask.Name, TextFieldResponse, DecimalFieldResponse
                FROM InspectionAssessmentInd 
                WHERE Visit__c = :visitId 
                AND Result = 'Fail'
                AND AssessmentTask.Name != 'Disposition Details'
                WITH SECURITY_ENFORCED
                ORDER BY AssessmentIndDefinition.Name
                LIMIT 49999];
    }
    
    // Get disposition assessments (all results from Disposition Details task)
    private static List<InspectionAssessmentInd> getDispositionAssessments(Id visitId) {
        return [SELECT Id, Name, AssessmentIndDefinition.Name, Comment__c, Result,
                       AssessmentTaskId, AssessmentTask.Name, TextFieldResponse, DecimalFieldResponse
                FROM InspectionAssessmentInd 
                WHERE Visit__c = :visitId 
                AND AssessmentTask.Name = 'Disposition Details'
                WITH SECURITY_ENFORCED
                ORDER BY AssessmentIndDefinition.Name
                LIMIT 49999];
    }
    
    // Generate PDF with failed assessments using Visualforce page
    private static Blob generateFailedAssessmentsPDF(Visit visitRecord, List<InspectionAssessmentInd> failedAssessments) {
        try {
            // Generate PDF using Visualforce page
            PageReference pdfPage = Page.EA_InspectionReport;
            pdfPage.getParameters().put('visitId', visitRecord.Id);
            
            // Generate PDF
            Blob pdfBlob;
            if (Test.isRunningTest()) {
                pdfBlob = Blob.valueOf('Test PDF Content');
            } else {
                pdfBlob = pdfPage.getContentAsPDF();
            }
            
            return pdfBlob;
            
        } catch (Exception e) {
            System.debug('Error generating PDF: ' + e.getMessage());
            CreateLogMessage.logMessageRecord('InspectionCompletionPDFHandler', 'generateFailedAssessmentsPDF', e.getMessage(), 'ERROR');
            return null;
        }
    }
    
    
    // Retrieve images associated with assessment indicators using efficient single query approach
    private static Map<Id, List<ContentVersion>> getAssessmentImages(List<InspectionAssessmentInd> assessments) {
        Map<Id, List<ContentVersion>> imageMap = new Map<Id, List<ContentVersion>>();

        if (assessments?.isEmpty() != false) {
            return imageMap;
        }

        // Initialize image map and collect assessment IDs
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

        // Single query with JOIN to get all required data efficiently
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId, LinkedEntityId, 
                   ContentDocument.LatestPublishedVersion.Id,
                   ContentDocument.LatestPublishedVersion.Title,
                   ContentDocument.LatestPublishedVersion.FileType
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :indicatorIds
            AND ContentDocument.LatestPublishedVersion.Id != null
        ];

        // Single loop to build final map from query results
        for (ContentDocumentLink link : links) {
            ContentVersion cv = new ContentVersion(
                Id = link.ContentDocument.LatestPublishedVersion.Id,
                ContentDocumentId = link.ContentDocumentId,
                Title = link.ContentDocument.LatestPublishedVersion.Title
            );
            imageMap.get(link.LinkedEntityId).add(cv);
        }

        return imageMap;
    }
    
    // Method to attach PDF to Visit record
    private static void attachPDFToVisit(Id visitId, Blob pdfBlob, String fileName) {
        try {
            // Create ContentVersion record
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = fileName;
            contentVersion.PathOnClient = fileName;
            contentVersion.VersionData = pdfBlob;
            contentVersion.IsMajorVersion = true;
            
            insert contentVersion;
            
            // Get the ContentDocumentId from the inserted ContentVersion
            ContentVersion insertedVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];
            
            // Create ContentDocumentLink to link the document to the Visit record
            ContentDocumentLink contentDocLink = new ContentDocumentLink();
            contentDocLink.LinkedEntityId = visitId;
            contentDocLink.ContentDocumentId = insertedVersion.ContentDocumentId;
            contentDocLink.ShareType = 'V'; // Viewer permission
            contentDocLink.Visibility = 'AllUsers';
            
            insert contentDocLink;
            
        } catch (Exception e) {
            System.debug('Error attaching PDF to Visit: ' + e.getMessage());
            CreateLogMessage.logMessageRecord('InspectionCompletionPDFHandler', 'attachPDFToVisit', 
                'Failed to attach PDF to Visit: ' + e.getMessage(), 'ERROR');
        }
    }

    
}