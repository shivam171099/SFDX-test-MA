/*
------------------------------------------------
* @NAME             :   EA_BuildingCompletionBatch 
* @DESCRIPTION      :   Batch class to send building-level completion reports.
*                       Sends TWO SEPARATE emails per building when applicable:
*                       1. Annual + Building & Common Area PDF (one email)
*                       2. Follow-up PDF (separate email)
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   11/03/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_BuildingCompletionBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    private Integer successCount = 0;
    private Integer errorCount = 0;
    private List<String> errorMessages = new List<String>();
    
    // Start method - Query distinct buildings with completed Annual visits today
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // First, collect building IDs from both sources
        Set<Id> buildingIdsWithVisits = getBuildingIdsWithCompletedVisits();
        
        // Query buildings using the collected IDs
        return Database.getQueryLocator([
            SELECT Id, Name
            FROM Building__c
            WHERE Id IN :buildingIdsWithVisits
        ]);
    }
    
    // Helper method to get building IDs with completed visits today
    private Set<Id> getBuildingIdsWithCompletedVisits() {
        Set<Id> buildingIds = new Set<Id>();
        
        Date todayDate = Date.today();
        DateTime startOfDay = DateTime.newInstance(todayDate, Time.newInstance(0, 0, 0, 0));
        DateTime endOfDay = DateTime.newInstance(todayDate, Time.newInstance(23, 59, 59, 999));
        
        // DEBUG: Log date range being used
        System.debug('=== EA_BuildingCompletionBatch DEBUG ===');
        System.debug('Today Date: ' + todayDate);
        System.debug('Start of Day: ' + startOfDay);
        System.debug('End of Day: ' + endOfDay);
        
        // Get buildings from Common Area visits
        List<Visit> commonAreaVisits = [
            SELECT Building__c, Name, ActualVisitEndTime, Status, Inspection_Visit_Type__c
            FROM Visit 
            WHERE Status = 'Completed'
            AND Inspection_Visit_Type__c = 'Building & Common Area'
            AND ActualVisitEndTime >= :startOfDay
            AND ActualVisitEndTime <= :endOfDay
            AND Building__c != null
            LIMIT 10000
        ];
        
        System.debug('Common Area Visits found: ' + commonAreaVisits.size());
        for (Visit v : commonAreaVisits) {
            System.debug('  - Visit: ' + v.Name + ', Building: ' + v.Building__c + ', ActualVisitEndTime: ' + v.ActualVisitEndTime);
            buildingIds.add(v.Building__c);
        }
        
        // Get buildings from Unit Annual visits
        List<Visit> annualVisits = [
            SELECT Unit__r.Building__c, Name, ActualVisitEndTime, Status, Inspection_Visit_Type__c, Unit__r.Name
            FROM Visit 
            WHERE Status = 'Completed'
            AND Inspection_Visit_Type__c = 'Annual'
            AND ActualVisitEndTime >= :startOfDay
            AND ActualVisitEndTime <= :endOfDay
            AND Unit__r.Building__c != null
            LIMIT 10000
        ];
        
        System.debug('Annual Unit Visits found: ' + annualVisits.size());
        for (Visit v : annualVisits) {
            System.debug('  - Visit: ' + v.Name + ', Unit: ' + v.Unit__r?.Name + ', Building: ' + v.Unit__r?.Building__c + ', ActualVisitEndTime: ' + v.ActualVisitEndTime);
            if (v.Unit__r?.Building__c != null) {
                buildingIds.add(v.Unit__r.Building__c);
            }
        }
        
        // Get buildings from Unit Follow-up visits
        List<Visit> followUpVisits = [
            SELECT Unit__r.Building__c, Name, ActualVisitEndTime, Status, Inspection_Visit_Type__c, Unit__r.Name
            FROM Visit 
            WHERE Status = 'Completed'
            AND Inspection_Visit_Type__c = 'Follow-up'
            AND ActualVisitEndTime >= :startOfDay
            AND ActualVisitEndTime <= :endOfDay
            AND Unit__r.Building__c != null
            LIMIT 10000
        ];
        
        System.debug('Follow-up Unit Visits found: ' + followUpVisits.size());
        for (Visit v : followUpVisits) {
            System.debug('  - Visit: ' + v.Name + ', Unit: ' + v.Unit__r?.Name + ', Building: ' + v.Unit__r?.Building__c + ', ActualVisitEndTime: ' + v.ActualVisitEndTime);
            if (v.Unit__r?.Building__c != null) {
                buildingIds.add(v.Unit__r.Building__c);
            }
        }
        
        System.debug('Total unique buildings found: ' + buildingIds.size());
        System.debug('Building IDs: ' + buildingIds);
        
        return buildingIds;
    }
    
    // Execute method - Process each building with bulkified queries
    public void execute(Database.BatchableContext bc, List<Building__c> scope) {
        System.debug('=== EA_BuildingCompletionBatch EXECUTE ===');
        System.debug('Scope size: ' + scope.size());
        
        if (scope.isEmpty()) {
            System.debug('Scope is empty, returning');
            return;
        }
        
        // Collect all building IDs
        Set<Id> buildingIds = new Set<Id>();
        Map<Id, String> buildingNameMap = new Map<Id, String>();
        for (Building__c building : scope) {
            buildingIds.add(building.Id);
            buildingNameMap.put(building.Id, building.Name);
            System.debug('Processing building: ' + building.Name + ' (Id: ' + building.Id + ')');
        }
        
        // Query buildings with Provider emails from EA_Program_Name__r.Parent (Building-level Provider)
        // Also query Location for address
        Map<Id, Building__c> buildingWithProviderMap = new Map<Id, Building__c>([
            SELECT Id, Name,
                   EA_Program_Name__r.Name,
                   EA_Program_Name__r.ParentId,
                   EA_Program_Name__r.Parent.Name,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_1__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_2__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_3__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_4__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_5__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_6__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_7__c,
                   EA_Program_Name__r.Parent.EA_Regional_Director_Contact__r.Email,
                   EA_Program_Name__r.Parent.EA_Contract_Manager__r.Email,
                   Location__r.EA_Street_PO_Box__c,
                   Location__r.EA_City__c,
                   Location__r.EA_State__c,
                   Location__r.EA_Country__c,
                   Location__r.EA_Zip_Code__c
            FROM Building__c 
            WHERE Id IN :buildingIds
        ]);
        
        System.debug('Buildings with Provider data queried: ' + buildingWithProviderMap.size());
        
        // Query all visits for all buildings in scope ONCE
        Date todayDate = Date.today();
        DateTime startOfDay = DateTime.newInstance(todayDate, Time.newInstance(0, 0, 0, 0));
        DateTime endOfDay = DateTime.newInstance(todayDate, Time.newInstance(23, 59, 59, 999));
        
        // Query Annual + Building & Common Area visits
        List<Visit> annualVisits = [
            SELECT Id, Name, Status, PlannedVisitStartTime, ActualVisitEndTime,
                   Unit__c, Unit__r.Name, Unit__r.Building__c, Inspection_Visit_Type__c, Building__c,
                   Provider__c, VisitorId,
                   Provider__r.EA_Inspection_Provider_Contact_1__c,
                   Provider__r.EA_Inspection_Provider_Contact_2__c,
                   Provider__r.EA_Inspection_Provider_Contact_3__c,
                   Provider__r.EA_Inspection_Provider_Contact_4__c,
                   Provider__r.EA_Inspection_Provider_Contact_5__c,
                   Provider__r.EA_Inspection_Provider_Contact_6__c,
                   Provider__r.EA_Inspection_Provider_Contact_7__c,
                   Provider__r.EA_Regional_Director_Contact__r.Email,
                   Provider__r.EA_Contract_Manager__r.Email
            FROM Visit 
            WHERE Status = 'Completed'
            AND Inspection_Visit_Type__c IN ('Annual', 'Building & Common Area')
            AND ActualVisitEndTime >= :startOfDay
            AND ActualVisitEndTime <= :endOfDay
            AND (Building__c IN :buildingIds OR Unit__r.Building__c IN :buildingIds)
            ORDER BY Building__c, Unit__r.Name NULLS FIRST
            LIMIT 10000
        ];
        
        System.debug('Execute - Annual/B&CA visits found: ' + annualVisits.size());
        
        // Query Follow-up visits separately
        List<Visit> followUpVisits = [
            SELECT Id, Name, Status, PlannedVisitStartTime, ActualVisitEndTime,
                   Unit__c, Unit__r.Name, Unit__r.Building__c, Inspection_Visit_Type__c, Building__c,
                   Provider__c, VisitorId,
                   Provider__r.EA_Inspection_Provider_Contact_1__c,
                   Provider__r.EA_Inspection_Provider_Contact_2__c,
                   Provider__r.EA_Inspection_Provider_Contact_3__c,
                   Provider__r.EA_Inspection_Provider_Contact_4__c,
                   Provider__r.EA_Inspection_Provider_Contact_5__c,
                   Provider__r.EA_Inspection_Provider_Contact_6__c,
                   Provider__r.EA_Inspection_Provider_Contact_7__c,
                   Provider__r.EA_Regional_Director_Contact__r.Email,
                   Provider__r.EA_Contract_Manager__r.Email
            FROM Visit 
            WHERE Status = 'Completed'
            AND Inspection_Visit_Type__c = 'Follow-up'
            AND ActualVisitEndTime >= :startOfDay
            AND ActualVisitEndTime <= :endOfDay
            AND Unit__r.Building__c IN :buildingIds
            ORDER BY Unit__r.Building__c, Unit__r.Name NULLS FIRST
            LIMIT 10000
        ];
        
        System.debug('Execute - Follow-up visits found: ' + followUpVisits.size());
        
        // Combine all visits for visitor email lookup
        List<Visit> allVisits = new List<Visit>();
        allVisits.addAll(annualVisits);
        allVisits.addAll(followUpVisits);
        
        // Query visitor emails separately (polymorphic field not supported with SECURITY_ENFORCED)
        Set<Id> visitorIds = new Set<Id>();
        for (Visit v : allVisits) {
            if (v.VisitorId != null) {
                visitorIds.add(v.VisitorId);
            }
        }
        
        Map<Id, String> visitorEmailMap = new Map<Id, String>();
        if (!visitorIds.isEmpty()) {
            for (User u : [SELECT Id, Email FROM User WHERE Id IN :visitorIds]) {
                visitorEmailMap.put(u.Id, u.Email);
            }
        }
        
        // Build map of building ID to Annual/B&CA visits
        Map<Id, List<Visit>> buildingToAnnualVisitsMap = new Map<Id, List<Visit>>();
        for (Id buildingId : buildingIds) {
            buildingToAnnualVisitsMap.put(buildingId, new List<Visit>());
        }
        
        for (Visit v : annualVisits) {
            Id targetBuildingId = v.Building__c != null ? v.Building__c : v.Unit__r?.Building__c;
            if (targetBuildingId != null && buildingToAnnualVisitsMap.containsKey(targetBuildingId)) {
                buildingToAnnualVisitsMap.get(targetBuildingId).add(v);
            }
        }
        
        // Build map of building ID to Follow-up visits
        Map<Id, List<Visit>> buildingToFollowUpVisitsMap = new Map<Id, List<Visit>>();
        for (Id buildingId : buildingIds) {
            buildingToFollowUpVisitsMap.put(buildingId, new List<Visit>());
        }
        
        for (Visit v : followUpVisits) {
            Id targetBuildingId = v.Unit__r?.Building__c;
            if (targetBuildingId != null && buildingToFollowUpVisitsMap.containsKey(targetBuildingId)) {
                buildingToFollowUpVisitsMap.get(targetBuildingId).add(v);
            }
        }
        
        // Debug: Log visits per building
        for (Id bId : buildingIds) {
            System.debug('Building ' + bId + ' has ' + buildingToAnnualVisitsMap.get(bId).size() + ' Annual/B&CA visits and ' + 
                        buildingToFollowUpVisitsMap.get(bId).size() + ' Follow-up visits');
        }
        
        // Query org-wide email and template ONCE
        OrgWideEmailAddress owea = getOrgWideEmailAddress();
        EmailTemplate emailTemplate = getEmailTemplate();
        
        // Collect data for bulk operations
        List<ContentVersion> contentVersionsToInsert = new List<ContentVersion>();
        Map<Id, Blob> buildingToPdfMap = new Map<Id, Blob>();
        Map<Id, String> buildingToFileNameMap = new Map<Id, String>();
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        
        // Process each building - generate SEPARATE PDFs for Annual and Follow-up visits
        for (Building__c building : scope) {
            try {
                System.debug('=== Processing Building: ' + building.Name + ' ===');
                List<Visit> annualBuildingVisits = buildingToAnnualVisitsMap.get(building.Id);
                List<Visit> followUpBuildingVisits = buildingToFollowUpVisitsMap.get(building.Id);
                
                Boolean hasAnnualVisits = annualBuildingVisits != null && !annualBuildingVisits.isEmpty();
                Boolean hasFollowUpVisits = followUpBuildingVisits != null && !followUpBuildingVisits.isEmpty();
                
                if (!hasAnnualVisits && !hasFollowUpVisits) {
                    System.debug('No visits found for building ' + building.Name + ', skipping');
                    continue;
                }
                
                System.debug('Found ' + (hasAnnualVisits ? annualBuildingVisits.size() : 0) + ' Annual/B&CA visits and ' + 
                            (hasFollowUpVisits ? followUpBuildingVisits.size() : 0) + ' Follow-up visits for building ' + building.Name);
                
                // Collect email addresses from BUILDING-LEVEL Provider (not Visit-level)
                Set<String> toAddressesSet = new Set<String>();
                Set<String> ccAddressesSet = new Set<String>();
                
                // Get provider emails from Building -> EA_Program_Name__r.Parent (Building-level Provider)
                Building__c buildingWithProvider = buildingWithProviderMap.get(building.Id);
                if (buildingWithProvider != null) {
                    collectBuildingProviderEmails(buildingWithProvider, toAddressesSet);
                    collectBuildingCcEmails(buildingWithProvider, ccAddressesSet);
                    System.debug('Collected Building-level Provider emails from: ' + buildingWithProvider.EA_Program_Name__r?.Parent?.Name);
                }
                
                // Collect visitor emails from ALL visits (for CC)
                if (hasAnnualVisits) {
                    for (Visit v : annualBuildingVisits) {
                        collectVisitorEmails(v, ccAddressesSet, visitorEmailMap);
                    }
                }
                if (hasFollowUpVisits) {
                    for (Visit v : followUpBuildingVisits) {
                        collectVisitorEmails(v, ccAddressesSet, visitorEmailMap);
                    }
                }
                
                System.debug('TO addresses collected: ' + toAddressesSet);
                System.debug('CC addresses collected: ' + ccAddressesSet);
                
                if (toAddressesSet.isEmpty()) {
                    System.debug('WARNING: No recipient emails found for building: ' + building.Name);
                    CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'execute', 
                        'No recipient emails found for building: ' + building.Name, 'WARNING');
                    continue;
                }
                
                // ========== EMAIL 1: Annual + Building & Common Area PDF ==========
                if (hasAnnualVisits) {
                    System.debug('Generating Annual PDF for building: ' + building.Name);
                    Blob annualPdfBlob = generateBuildingPDF(building.Id, 'Annual');
                    if (annualPdfBlob == null) {
                        System.debug('ERROR: Failed to generate Annual PDF for building: ' + building.Name);
                        CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'execute', 
                            'Failed to generate Annual PDF for building: ' + building.Name, 'ERROR');
                        errorCount++;
                    } else {
                        System.debug('Annual PDF generated successfully, size: ' + annualPdfBlob.size() + ' bytes');
                        
                        // Store PDF - format: Building_Inspection_Completion_Report_BuildingName.pdf
                        String annualFileName = 'Building_Inspection_Completion_Report_' + 
                                         building.Name.replaceAll('[^a-zA-Z0-9]', '_') + '.pdf';
                        System.debug('Generated Annual filename: ' + annualFileName);
                        buildingToPdfMap.put(building.Id, annualPdfBlob);
                        buildingToFileNameMap.put(building.Id, annualFileName);
                        
                        // Create ContentVersion for bulk insert
                        ContentVersion cvAnnual = new ContentVersion();
                        cvAnnual.Title = annualFileName;
                        cvAnnual.PathOnClient = annualFileName;
                        cvAnnual.VersionData = annualPdfBlob;
                        cvAnnual.IsMajorVersion = true;
                        contentVersionsToInsert.add(cvAnnual);
                        
                        // Find a sample visit for email creation (prefer Building & Common Area visit)
                        Visit sampleVisit = annualBuildingVisits[0];
                        for (Visit v : annualBuildingVisits) {
                            if (v.Inspection_Visit_Type__c == 'Building & Common Area' && v.Provider__c != null) {
                                sampleVisit = v;
                                break;
                            }
                        }
                        if (sampleVisit.Provider__c == null) {
                            for (Visit v : annualBuildingVisits) {
                                if (v.Provider__c != null) {
                                    sampleVisit = v;
                                    break;
                                }
                            }
                        }
                        System.debug('Using sample visit for Annual email: ' + sampleVisit.Name);
                        
                        // Prepare Annual email
                        Messaging.SingleEmailMessage annualMail = createEmailMessage(
                            building.Id, building.Name, annualPdfBlob, annualFileName,
                            new List<String>(toAddressesSet), 
                            new List<String>(ccAddressesSet),
                            sampleVisit, owea, emailTemplate, buildingWithProvider
                        );
                        
                        if (annualMail != null) {
                            emailsToSend.add(annualMail);
                            System.debug('Annual Email prepared - TO: ' + toAddressesSet);
                        } else {
                            System.debug('ERROR: createEmailMessage returned null for Annual email, building: ' + building.Name);
                        }
                        
                        successCount++;
                    }
                }
                
                // ========== EMAIL 2: Follow-up PDF (SEPARATE EMAIL) ==========
                if (hasFollowUpVisits) {
                    System.debug('Generating Follow-up PDF for building: ' + building.Name);
                    Blob followUpPdfBlob = generateBuildingPDF(building.Id, 'Follow-up');
                    if (followUpPdfBlob == null) {
                        System.debug('ERROR: Failed to generate Follow-up PDF for building: ' + building.Name);
                        CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'execute', 
                            'Failed to generate Follow-up PDF for building: ' + building.Name, 'ERROR');
                        errorCount++;
                    } else {
                        System.debug('Follow-up PDF generated successfully, size: ' + followUpPdfBlob.size() + ' bytes');
                        
                        // Store PDF - format: Building_FollowUp_Completion_Report_BuildingName.pdf
                        String followUpFileName = 'Building_FollowUp_Completion_Report_' + 
                                         building.Name.replaceAll('[^a-zA-Z0-9]', '_') + '.pdf';
                        System.debug('Generated Follow-up filename: ' + followUpFileName);
                        
                        // Create ContentVersion for bulk insert
                        ContentVersion cvFollowUp = new ContentVersion();
                        cvFollowUp.Title = followUpFileName;
                        cvFollowUp.PathOnClient = followUpFileName;
                        cvFollowUp.VersionData = followUpPdfBlob;
                        cvFollowUp.IsMajorVersion = true;
                        contentVersionsToInsert.add(cvFollowUp);
                        
                        // Find a sample visit for email creation
                        Visit sampleFollowUpVisit = followUpBuildingVisits[0];
                        for (Visit v : followUpBuildingVisits) {
                            if (v.Provider__c != null) {
                                sampleFollowUpVisit = v;
                                break;
                            }
                        }
                        System.debug('Using sample visit for Follow-up email: ' + sampleFollowUpVisit.Name);
                        
                        // Prepare Follow-up email (SEPARATE from Annual email)
                        Messaging.SingleEmailMessage followUpMail = createEmailMessage(
                            building.Id, building.Name, followUpPdfBlob, followUpFileName,
                            new List<String>(toAddressesSet), 
                            new List<String>(ccAddressesSet),
                            sampleFollowUpVisit, owea, emailTemplate, buildingWithProvider
                        );
                        
                        if (followUpMail != null) {
                            emailsToSend.add(followUpMail);
                            System.debug('Follow-up Email prepared - TO: ' + toAddressesSet);
                        } else {
                            System.debug('ERROR: createEmailMessage returned null for Follow-up email, building: ' + building.Name);
                        }
                        
                        successCount++;
                    }
                }
                
            } catch (Exception e) {
                errorCount++;
                errorMessages.add('Building ' + building.Name + ': ' + e.getMessage());
                CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'execute', 
                    'Error processing building ' + building.Name + ': ' + e.getMessage() + 
                    ' at line ' + e.getLineNumber(), 'ERROR');
            }
        }
        
        // Bulk insert ContentVersions
        if (!contentVersionsToInsert.isEmpty()) {
            try {
                insert contentVersionsToInsert;
                
                // Create ContentDocumentLinks
                createContentDocumentLinks(contentVersionsToInsert, scope, buildingToFileNameMap);
            } catch (Exception e) {
                CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'execute', 
                    'Error inserting content versions: ' + e.getMessage(), 'ERROR');
            }
        }
        
        // Send all emails
        System.debug('=== Email Sending Summary ===');
        System.debug('Total emails to send: ' + emailsToSend.size());
        if (!emailsToSend.isEmpty()) {
            try {
                List<Messaging.SendEmailResult> results = Messaging.sendEmail(emailsToSend);
                for (Integer i = 0; i < results.size(); i++) {
                    Messaging.SendEmailResult result = results[i];
                    if (result.isSuccess()) {
                        System.debug('Email ' + i + ' sent successfully');
                    } else {
                        System.debug('Email ' + i + ' failed: ' + result.getErrors()[0].getMessage());
                    }
                }
            } catch (Exception e) {
                System.debug('ERROR sending emails: ' + e.getMessage());
                CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'execute', 
                    'Error sending emails: ' + e.getMessage(), 'ERROR');
            }
        } else {
            System.debug('No emails to send!');
        }
    }
    
    // Get org-wide email address
    private OrgWideEmailAddress getOrgWideEmailAddress() {
        List<OrgWideEmailAddress> oweaList = [
            SELECT Id, Address 
            FROM OrgWideEmailAddress 
            WHERE Address = :Label.EA_OrgWideEmailAddress 
            LIMIT 1
        ];
        return oweaList.isEmpty() ? null : oweaList[0];
    }
    
    // Get email template
    private EmailTemplate getEmailTemplate() {
        List<EmailTemplate> templates = [
            SELECT Id, Subject, Body 
            FROM EmailTemplate 
            WHERE DeveloperName = 'EA_Building_Completion_Notice' 
            LIMIT 1
        ];
        return templates.isEmpty() ? null : templates[0];
    }
    
    // Collect provider contact emails from BUILDING level (EA_Program_Name__r.Parent)
    private void collectBuildingProviderEmails(Building__c building, Set<String> emails) {
        if (building.EA_Program_Name__r?.Parent != null) {
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_1__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_1__c);
            }
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_2__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_2__c);
            }
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_3__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_3__c);
            }
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_4__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_4__c);
            }
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_5__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_5__c);
            }
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_6__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_6__c);
            }
            if (String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_7__c)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_7__c);
            }
        }
    }
    
    // Collect CC email addresses from BUILDING level (Regional Director, Contract Manager)
    private void collectBuildingCcEmails(Building__c building, Set<String> emails) {
        // Add Alberto email from custom label
        if (String.isNotBlank(System.Label.EA_AlbertoEmail)) {
            emails.add(System.Label.EA_AlbertoEmail);
        }
        
        if (building.EA_Program_Name__r?.Parent != null) {
            if (building.EA_Program_Name__r.Parent.EA_Regional_Director_Contact__r != null && 
                String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Regional_Director_Contact__r.Email)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Regional_Director_Contact__r.Email);
            }
            if (building.EA_Program_Name__r.Parent.EA_Contract_Manager__r != null && 
                String.isNotBlank(building.EA_Program_Name__r.Parent.EA_Contract_Manager__r.Email)) {
                emails.add(building.EA_Program_Name__r.Parent.EA_Contract_Manager__r.Email);
            }
        }
    }
    
    // Collect visitor emails from visits (for CC)
    private void collectVisitorEmails(Visit v, Set<String> emails, Map<Id, String> visitorEmailMap) {
        if (v.VisitorId != null && visitorEmailMap.containsKey(v.VisitorId)) {
            String visitorEmail = visitorEmailMap.get(v.VisitorId);
            if (String.isNotBlank(visitorEmail)) {
                emails.add(visitorEmail);
            }
        }
    }
    
    // Generate PDF for building with optional visitType filter
    // visitType: 'Annual' (default) = Annual + Building & Common Area visits
    // visitType: 'Follow-up' = Follow-up visits only
    private Blob generateBuildingPDF(Id buildingId, String visitType) {
        try {
            PageReference pdfPage = Page.EA_BuildingCompletionReport;
            pdfPage.getParameters().put('buildingId', buildingId);
            // Pass visitType parameter to VF page controller
            if (String.isNotBlank(visitType)) {
                pdfPage.getParameters().put('visitType', visitType);
            }
            
            Blob pdfBlob;
            if (Test.isRunningTest()) {
                pdfBlob = Blob.valueOf('Test PDF Content - ' + visitType);
            } else {
                pdfBlob = pdfPage.getContentAsPDF();
            }
            
            return pdfBlob;
        } catch (Exception e) {
            System.debug('Error generating PDF: ' + e.getMessage());
            CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'generateBuildingPDF', 
                e.getMessage(), 'ERROR');
            return null;
        }
    }
    
    // Overloaded method for backward compatibility (defaults to Annual)
    private Blob generateBuildingPDF(Id buildingId) {
        return generateBuildingPDF(buildingId, 'Annual');
    }
    
    // Create email message using VF email template
    private Messaging.SingleEmailMessage createEmailMessage(
        Id buildingId, String buildingName, Blob pdfBlob, String fileName,
        List<String> toAddresses, List<String> ccAddresses,
        Visit sampleVisit, OrgWideEmailAddress owea, EmailTemplate emailTemplate,
        Building__c buildingWithProvider
    ) {
        try {
            System.debug('=== createEmailMessage START for building: ' + buildingName + ' ===');
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            if (owea != null) {
                mail.setOrgWideEmailAddressId(owea.Id);
                System.debug('OrgWideEmailAddress set: ' + owea.Address);
            } else {
                System.debug('WARNING: OrgWideEmailAddress is null');
            }
            
            if (emailTemplate == null) {
                System.debug('ERROR: EmailTemplate is null');
                CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'createEmailMessage', 
                    'EmailTemplate is null for building ' + buildingName, 'ERROR');
                return null;
            }
            System.debug('EmailTemplate Id: ' + emailTemplate.Id);
            
            // Render the VF email template EA_Building_Completion_Notice
            Id targetUserId = UserInfo.getUserId();
            System.debug('Rendering template with targetUserId: ' + targetUserId + ', whatId: ' + buildingId);
            
            Messaging.SingleEmailMessage renderedEmail = Messaging.renderStoredEmailTemplate(
                emailTemplate.Id, 
                targetUserId,  // targetObjectId
                buildingId     // whatId (Building__c)
            );
            
            String emailSubject = renderedEmail.getSubject();
            String htmlBody = renderedEmail.getHtmlBody();
            System.debug('Template rendered - Subject: ' + emailSubject);
            System.debug('Template rendered - HTML Body length: ' + (htmlBody != null ? htmlBody.length() : 0));
            
            if (htmlBody == null) {
                System.debug('ERROR: Rendered HTML body is null');
                CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'createEmailMessage', 
                    'Rendered HTML body is null for building ' + buildingName, 'ERROR');
                return null;
            }
            
            // Replace [COMPLETION_DATE] placeholder with actual date
            htmlBody = htmlBody.replace('[COMPLETION_DATE]', Date.today().format());
            
            // Replace [UNIT_NAMES] placeholder with unit names from visits
            System.debug('Getting unit names for building: ' + buildingWithProvider.Id);
            String unitNamesDisplay = getUnitNamesFromVisits(buildingWithProvider.Id);
            System.debug('Unit names retrieved: ' + unitNamesDisplay);
            
            if (String.isNotBlank(unitNamesDisplay)) {
                htmlBody = htmlBody.replace('[UNIT_NAMES]', unitNamesDisplay);
            } else {
                // Hide unit names line if no units (building-level only visit)
                htmlBody = htmlBody.replace('[UNIT_NAMES]', '');
            }
            
            // Replace [BUILDING_ADDRESS] placeholder with building address from Location
            String buildingAddress = getBuildingAddress(buildingWithProvider);
            htmlBody = htmlBody.replace('[BUILDING_ADDRESS]', String.isNotBlank(buildingAddress) ? buildingAddress : 'N/A');
            
            System.debug('Email placeholders replaced - Unit Names: ' + unitNamesDisplay + ', Address: ' + buildingAddress);
            
            // The deficiency notice text is already in the VF email template
            // This batch only processes Annual and Building & Common Area visits (not 24-Hour Follow-Up)
            // So the deficiency notice should always be shown for these visit types
            
            mail.setSubject(emailSubject);
            mail.setHtmlBody(htmlBody);
            mail.setSaveAsActivity(false);
            
            // Set recipients
            System.debug('Setting TO addresses: ' + toAddresses);
            mail.setToAddresses(toAddresses);
            if (!ccAddresses.isEmpty()) {
                System.debug('Setting CC addresses: ' + ccAddresses);
                mail.setCcAddresses(ccAddresses);
            }
            
            // Attach PDF
            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            attachment.setFileName(fileName);
            attachment.setBody(pdfBlob);
            attachment.setContentType('application/pdf');
            mail.setFileAttachments(new List<Messaging.EmailFileAttachment>{attachment});
            
            System.debug('=== createEmailMessage SUCCESS for building: ' + buildingName + ' ===');
            return mail;
            
        } catch (Exception e) {
            System.debug('ERROR creating email: ' + e.getMessage() + ' at line ' + e.getLineNumber());
            System.debug('Stack trace: ' + e.getStackTraceString());
            CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'createEmailMessage', 
                'Error creating email for building ' + buildingName + ': ' + e.getMessage() + 
                ' at line ' + e.getLineNumber(), 'ERROR');
            return null;
        }
    }
    
    // Get unit names from visits for a building (comma-separated list)
    private String getUnitNamesFromVisits(Id buildingId) {
        // Query visits for this building to get unit names
        Date todayDate = Date.today();
        DateTime startOfDay = DateTime.newInstance(todayDate, Time.newInstance(0, 0, 0, 0));
        DateTime endOfDay = DateTime.newInstance(todayDate, Time.newInstance(23, 59, 59, 999));
        
        List<Visit> visits = [
            SELECT Unit__r.Name
            FROM Visit 
            WHERE Status = 'Completed'
            AND Inspection_Visit_Type__c IN ('Annual', 'Building & Common Area')
            AND ActualVisitEndTime >= :startOfDay
            AND ActualVisitEndTime <= :endOfDay
            AND (Building__c = :buildingId OR Unit__r.Building__c = :buildingId)
            AND Unit__r.Name != null
            ORDER BY Unit__r.Name
            LIMIT 1000
        ];
        
        Set<String> uniqueUnitNames = new Set<String>();
        for (Visit v : visits) {
            if (v.Unit__r != null && String.isNotBlank(v.Unit__r.Name)) {
                uniqueUnitNames.add(v.Unit__r.Name);
            }
        }
        
        if (uniqueUnitNames.isEmpty()) {
            return '';
        }
        
        List<String> sortedUnitNames = new List<String>(uniqueUnitNames);
        sortedUnitNames.sort();
        return String.join(sortedUnitNames, ', ');
    }
    
    // Get Building Address from Location custom fields
    private String getBuildingAddress(Building__c building) {
        if (building == null) {
            return '';
        }
        
        List<String> addressParts = new List<String>();
        
        try {
            if (building.Location__r != null) {
                // Access individual custom fields on Location (EA_ prefix)
                if (String.isNotBlank((String)building.Location__r.get('EA_Street_PO_Box__c'))) {
                    addressParts.add((String)building.Location__r.get('EA_Street_PO_Box__c'));
                }
                if (String.isNotBlank((String)building.Location__r.get('EA_City__c'))) {
                    addressParts.add((String)building.Location__r.get('EA_City__c'));
                }
                if (String.isNotBlank((String)building.Location__r.get('EA_State__c'))) {
                    addressParts.add((String)building.Location__r.get('EA_State__c'));
                }
                if (String.isNotBlank((String)building.Location__r.get('EA_Zip_Code__c'))) {
                    addressParts.add((String)building.Location__r.get('EA_Zip_Code__c'));
                }
                if (String.isNotBlank((String)building.Location__r.get('EA_Country__c'))) {
                    addressParts.add((String)building.Location__r.get('EA_Country__c'));
                }
            }
        } catch (Exception e) {
            System.debug('Error getting building address: ' + e.getMessage());
        }
        
        return String.join(addressParts, ', ');
    }
    
    // Create ContentDocumentLinks for all inserted ContentVersions
    private void createContentDocumentLinks(List<ContentVersion> contentVersions, 
                                           List<Building__c> buildings,
                                           Map<Id, String> buildingToFileNameMap) {
        if (contentVersions.isEmpty()) {
            return;
        }
        
        // Get ContentDocumentIds
        Set<Id> cvIds = new Set<Id>();
        for (ContentVersion cv : contentVersions) {
            cvIds.add(cv.Id);
        }
        
        Map<String, Id> fileNameToDocIdMap = new Map<String, Id>();
        for (ContentVersion cv : [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id IN :cvIds]) {
            fileNameToDocIdMap.put(cv.Title, cv.ContentDocumentId);
        }
        
        // Create links
        List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();
        for (Building__c building : buildings) {
            String fileName = buildingToFileNameMap.get(building.Id);
            if (fileName != null && fileNameToDocIdMap.containsKey(fileName)) {
                ContentDocumentLink link = new ContentDocumentLink();
                link.LinkedEntityId = building.Id;
                link.ContentDocumentId = fileNameToDocIdMap.get(fileName);
                link.ShareType = 'V';
                link.Visibility = 'AllUsers';
                linksToInsert.add(link);
            }
        }
        
        if (!linksToInsert.isEmpty()) {
            insert linksToInsert;
        }
    }
    
    // Finish method - Log completion status
    public void finish(Database.BatchableContext bc) {
        String message = 'Building Completion Report Batch completed. ' +
                        'Success: ' + successCount + ', Errors: ' + errorCount;
        
        if (!errorMessages.isEmpty()) {
            message += '. Error details: ' + String.join(errorMessages, '; ');
        }
        
        System.debug(message);
        
        if (errorCount > 0) {
            CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'finish', 
                message, 'WARNING');
        } else {
            CreateLogMessage.logMessageRecord('EA_BuildingCompletionBatch', 'finish', 
                message, 'INFO');
        }
    }
}