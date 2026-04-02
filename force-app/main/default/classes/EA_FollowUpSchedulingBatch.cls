/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME             :   EA_FollowUpSchedulingBatch 
* @DESCRIPTION      :   Batch class to send building-level Follow-up visit scheduling notifications.
*                       - Finds Follow-up visits created TODAY
*                       - Groups by Building
*                       - Sends ONE consolidated email to Provider per building with list of units
*                       - Sends individual emails to each HOH in their preferred language
*                       - Uses same templates as Annual scheduling notices
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   16/03/2026(DD/MM/YYYY)
* @CR               :   DHC-5368
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_FollowUpSchedulingBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    private Integer successCount = 0;
    private Integer errorCount = 0;
    private List<String> errorMessages = new List<String>();
    
    // Email template constants - reusing same templates as Annual
    private static final String ENGLISH_TEMPLATE = 'Inspection_Visit_scheduled_Notification';
    private static final String BUILDING_LEVEL_PROVIDER_TEMPLATE = 'EA_Building_Level_Provider_Notice';
    
    // Language-specific template mapping for HOH
    private static final Map<String, String> LANGUAGE_TEMPLATES = new Map<String, String>{
        'es' => 'Inspection_Visit_scheduled_Notification_Spanish',
        'ht' => 'Inspection_Visit_scheduled_Notification_Haitian_Creole',
        'pt_BR' => 'Inspection_Visit_scheduled_Notification_Cape_Verdean_Creole',
        'pt_PT' => 'Inspection_Visit_scheduled_Notification_Portugese'
    };
    
    // Start method - Query distinct buildings with Follow-up visits created today
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // First, collect building IDs from Follow-up visits created today
        Set<Id> buildingIdsWithFollowUps = getBuildingIdsWithFollowUpVisits();
        
        // Query buildings using the collected IDs
        return Database.getQueryLocator([
            SELECT Id, Name,
                   EA_Program_Name__r.ParentId,
                   EA_Program_Name__r.Parent.Name,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_1__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_2__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_3__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_4__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_5__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_6__c,
                   EA_Program_Name__r.Parent.EA_Inspection_Provider_Contact_7__c,
                   Location__r.VisitorAddress.Street,
                   Location__r.VisitorAddress.City,
                   Location__r.VisitorAddress.State,
                   Location__r.VisitorAddress.PostalCode
            FROM Building__c
            WHERE Id IN :buildingIdsWithFollowUps
        ]);
    }
    
    // Helper method to get building IDs with Follow-up visits created today
    private Set<Id> getBuildingIdsWithFollowUpVisits() {
        Set<Id> buildingIds = new Set<Id>();
        
        Date todayDate = Date.today();
        
        // DEBUG: Log date being used
        System.debug('=== EA_FollowUpSchedulingBatch DEBUG ===');
        System.debug('Today Date: ' + todayDate);
        
        // Get buildings from Follow-up visits created today
        // Follow-up visits are linked to Units, which are linked to Buildings
        List<Visit> followUpVisits = [
            SELECT Unit__r.Building__c, Name, CreatedDate, Status, Inspection_Visit_Type__c, Unit__r.Name
            FROM Visit 
            WHERE Inspection_Visit_Type__c = 'Follow-up'
            AND CreatedDate = TODAY
            AND Status = 'Planned'
            AND Unit__r.Building__c != null
            AND EA_Building_Level_Scheduled__c = false
            LIMIT 10000
        ];
        
        System.debug('Follow-up Visits found: ' + followUpVisits.size());
        for (Visit v : followUpVisits) {
            System.debug('  - Visit: ' + v.Name + ', Unit: ' + v.Unit__r?.Name + ', Building: ' + v.Unit__r?.Building__c + ', CreatedDate: ' + v.CreatedDate);
            if (v.Unit__r?.Building__c != null) {
                buildingIds.add(v.Unit__r.Building__c);
            }
        }
        
        System.debug('Total unique buildings found: ' + buildingIds.size());
        System.debug('Building IDs: ' + buildingIds);
        
        return buildingIds;
    }
    
    // Execute method - Process each building
    public void execute(Database.BatchableContext bc, List<Building__c> scope) {
        System.debug('=== EA_FollowUpSchedulingBatch EXECUTE ===');
        System.debug('Scope size: ' + scope.size());
        
        if (scope.isEmpty()) {
            System.debug('Scope is empty, returning');
            return;
        }
        
        // Collect all building IDs
        Set<Id> buildingIds = new Set<Id>();
        Map<Id, Building__c> buildingMap = new Map<Id, Building__c>();
        for (Building__c building : scope) {
            buildingIds.add(building.Id);
            buildingMap.put(building.Id, building);
            System.debug('Processing building: ' + building.Name + ' (Id: ' + building.Id + ')');
        }
        
        // Query all Follow-up visits for all buildings in scope created today
        List<Visit> allVisits = [
            SELECT Id, Name, Status, PlannedVisitStartTime, CreatedDate,
                   Unit__c, Unit__r.Name, Unit__r.Building__c, Inspection_Visit_Type__c,
                   Current_Head_of_Household__c,
                   Current_Head_of_Household__r.Email,
                   Current_Head_of_Household__r.Case__r.Languages__c
            FROM Visit 
            WHERE Inspection_Visit_Type__c = 'Follow-up'
            AND CreatedDate = TODAY
            AND Status = 'Planned'
            AND Unit__r.Building__c IN :buildingIds
            AND EA_Building_Level_Scheduled__c = false
            ORDER BY Unit__r.Building__c, Unit__r.Name
            LIMIT 10000
        ];
        
        System.debug('Execute - All Follow-up visits found: ' + allVisits.size());
        
        // Build map of building ID to visits
        Map<Id, List<Visit>> buildingToVisitsMap = new Map<Id, List<Visit>>();
        for (Id buildingId : buildingIds) {
            buildingToVisitsMap.put(buildingId, new List<Visit>());
        }
        
        for (Visit v : allVisits) {
            Id targetBuildingId = v.Unit__r?.Building__c;
            if (targetBuildingId != null && buildingToVisitsMap.containsKey(targetBuildingId)) {
                buildingToVisitsMap.get(targetBuildingId).add(v);
            }
        }
        
        // Query org-wide email and templates ONCE
        OrgWideEmailAddress owea = getOrgWideEmailAddress();
        Map<String, Id> hohTemplates = getHOHTemplates();
        EmailTemplate providerTemplate = getProviderTemplate();
        
        // Collect data for bulk operations
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        List<Task> tasksToCreate = new List<Task>();
        List<Visit> visitsToUpdate = new List<Visit>();
        
        // Process each building
        for (Building__c building : scope) {
            try {
                System.debug('=== Processing Building: ' + building.Name + ' ===');
                List<Visit> buildingVisits = buildingToVisitsMap.get(building.Id);
                
                if (buildingVisits == null || buildingVisits.isEmpty()) {
                    System.debug('No Follow-up visits found for building ' + building.Name + ', skipping');
                    continue;
                }
                
                System.debug('Found ' + buildingVisits.size() + ' Follow-up visits for building ' + building.Name);
                
                // Get provider emails from building
                List<String> providerEmails = getProviderEmailsFromBuilding(building);
                
                // Collect unique unit names
                Set<String> unitNamesSet = new Set<String>();
                for (Visit v : buildingVisits) {
                    if (v.Unit__r != null && String.isNotBlank(v.Unit__r.Name)) {
                        unitNamesSet.add(v.Unit__r.Name);
                    }
                }
                List<String> unitNames = new List<String>(unitNamesSet);
                
                // Get scheduled date from first visit
                Date scheduledDate = buildingVisits[0].PlannedVisitStartTime != null ? 
                    buildingVisits[0].PlannedVisitStartTime.date() : Date.today();
                
                // 1. Send ONE consolidated email to Provider
                if (!providerEmails.isEmpty() && !unitNames.isEmpty() && providerTemplate != null && owea != null) {
                    Messaging.SingleEmailMessage providerEmail = createProviderEmail(
                        building, providerEmails, unitNames, scheduledDate, providerTemplate, owea
                    );
                    if (providerEmail != null) {
                        emailsToSend.add(providerEmail);
                        
                        // Create task for provider email
                        Task providerTask = new Task();
                        providerTask.Subject = 'Email: Building-Level Follow-up Inspection Scheduling Notice - Provider';
                        providerTask.Status = 'Completed';
                        providerTask.OwnerId = System.Label.AdminIdTaskcreation;
                        providerTask.WhatId = buildingVisits[0].Id;
                        providerTask.Description = 'Sent building-level Follow-up scheduling notice to provider for ' + unitNames.size() + ' units in ' + building.Name;
                        tasksToCreate.add(providerTask);
                    }
                }
                
                // 2. Send individual emails to each HOH in their preferred language
                for (Visit v : buildingVisits) {
                    if (String.isNotBlank(v.Current_Head_of_Household__r?.Email) && v.Current_Head_of_Household__c != null) {
                        // Determine language for HOH
                        String language = v.Current_Head_of_Household__r.Case__r?.Languages__c;
                        String templateName = ENGLISH_TEMPLATE;
                        
                        if (String.isNotBlank(language) && LANGUAGE_TEMPLATES.containsKey(language)) {
                            templateName = LANGUAGE_TEMPLATES.get(language);
                        }
                        
                        // Get template ID
                        Id templateId = hohTemplates.get(templateName);
                        if (templateId != null && owea != null) {
                            // Create HOH email using template
                            Messaging.SingleEmailMessage hohEmail = Messaging.renderStoredEmailTemplate(
                                templateId, v.Current_Head_of_Household__c, v.Id);
                            hohEmail.setToAddresses(new List<String>{v.Current_Head_of_Household__r.Email});
                            hohEmail.setOrgWideEmailAddressId(owea.Id);
                            hohEmail.setTreatTargetObjectAsRecipient(false);
                            hohEmail.setSaveAsActivity(false);
                            emailsToSend.add(hohEmail);
                            
                            // Create task for HOH email
                            Task hohTask = new Task();
                            hohTask.Subject = 'Email: Follow-up Inspection Scheduling Notice - HOH';
                            hohTask.Status = 'Completed';
                            hohTask.OwnerId = System.Label.AdminIdTaskcreation;
                            hohTask.WhatId = v.Id;
                            hohTask.Description = 'Sent Follow-up scheduling notice to HOH for unit ' + v.Unit__r?.Name + ' in language: ' + (String.isNotBlank(language) ? language : 'English');
                            tasksToCreate.add(hohTask);
                        }
                    }
                    
                    // Mark visit as building-level scheduled to prevent duplicate emails
                    Visit visitToUpdate = new Visit(Id = v.Id);
                    visitToUpdate.EA_Building_Level_Scheduled__c = true;
                    visitsToUpdate.add(visitToUpdate);
                }
                
                successCount++;
                
            } catch (Exception e) {
                errorCount++;
                errorMessages.add('Building ' + building.Name + ': ' + e.getMessage());
                CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'execute', 
                    'Error processing building ' + building.Name + ': ' + e.getMessage() + 
                    ' at line ' + e.getLineNumber(), 'ERROR');
            }
        }
        
        // Update visits with building-level flag
        if (!visitsToUpdate.isEmpty()) {
            try {
                update visitsToUpdate;
            } catch (Exception e) {
                CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'execute', 
                    'Error updating visits: ' + e.getMessage(), 'ERROR');
            }
        }
        
        // Send all emails
        System.debug('=== Email Sending Summary ===');
        System.debug('Total emails to send: ' + emailsToSend.size());
        if (!emailsToSend.isEmpty()) {
            try {
                List<Messaging.SendEmailResult> results = Messaging.sendEmail(emailsToSend, false);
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
                CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'execute', 
                    'Error sending emails: ' + e.getMessage(), 'ERROR');
            }
        } else {
            System.debug('No emails to send!');
        }
        
        // Create tasks using flow
        if (!tasksToCreate.isEmpty()) {
            try {
                Map<String, Object> params = new Map<String, Object>();
                params.put('TaskList', tasksToCreate);
                Flow.Interview.EA_Create_Task_For_Email_Notifications taskFlow = 
                    new Flow.Interview.EA_Create_Task_For_Email_Notifications(params);
                taskFlow.start();
            } catch (Exception e) {
                CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'execute', 
                    'Error creating tasks: ' + e.getMessage(), 'ERROR');
            }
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
    
    // Get HOH email templates
    private Map<String, Id> getHOHTemplates() {
        Map<String, Id> templateMap = new Map<String, Id>();
        
        Set<String> templateNames = new Set<String>{ENGLISH_TEMPLATE};
        templateNames.addAll(LANGUAGE_TEMPLATES.values());
        
        try {
            for (EmailTemplate template : [SELECT Id, DeveloperName FROM EmailTemplate 
                                         WHERE DeveloperName IN :templateNames 
                                         AND IsActive = true WITH SECURITY_ENFORCED]) {
                templateMap.put(template.DeveloperName, template.Id);
            }
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'getHOHTemplates', 
                                            e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
        
        return templateMap;
    }
    
    // Get provider email template
    private EmailTemplate getProviderTemplate() {
        List<EmailTemplate> templates = [
            SELECT Id, HtmlValue, Subject 
            FROM EmailTemplate 
            WHERE DeveloperName = :BUILDING_LEVEL_PROVIDER_TEMPLATE 
            AND IsActive = true 
            WITH SECURITY_ENFORCED 
            LIMIT 1
        ];
        return templates.isEmpty() ? null : templates[0];
    }
    
    // Get provider emails from building
    private List<String> getProviderEmailsFromBuilding(Building__c building) {
        List<String> emails = new List<String>();
        
        String[] providerEmails = new String[] {
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_1__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_2__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_3__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_4__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_5__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_6__c,
            building.EA_Program_Name__r?.Parent?.EA_Inspection_Provider_Contact_7__c
        };
        
        for (String email : providerEmails) {
            if (String.isNotBlank(email)) {
                emails.add(email);
            }
        }
        
        return emails;
    }
    
    // Create provider email with consolidated unit list
    private Messaging.SingleEmailMessage createProviderEmail(
        Building__c building, 
        List<String> providerEmails, 
        List<String> unitNames, 
        Date scheduledDate,
        EmailTemplate providerTemplate,
        OrgWideEmailAddress owea
    ) {
        try {
            // Render the template with Building record to get merge field values
            Messaging.SingleEmailMessage renderedEmail = Messaging.renderStoredEmailTemplate(
                providerTemplate.Id, 
                UserInfo.getUserId(),
                building.Id
            );
            
            // Get the rendered HTML body and replace placeholders
            String htmlBody = renderedEmail.getHtmlBody();
            
            // Format scheduled date
            String formattedDate = scheduledDate != null ? 
                String.valueOf(scheduledDate.month()).leftPad(2, '0') + '/' + 
                String.valueOf(scheduledDate.day()).leftPad(2, '0') + '/' + 
                String.valueOf(scheduledDate.year()) : '';
            
            // Build unit list HTML
            String unitListHtml = '';
            for (String unitName : unitNames) {
                unitListHtml += unitName + '<br/>';
            }
            
            // Build building address from Location fields
            String buildingAddress = getBuildingAddress(building);
            
            // Replace placeholders
            htmlBody = htmlBody.replace('[SCHEDULED_DATE]', formattedDate);
            htmlBody = htmlBody.replace('[UNIT_LIST_PLACEHOLDER]', unitListHtml);
            htmlBody = htmlBody.replace('[BUILDING_ADDRESS]', buildingAddress);
            
            // Create provider email with modified body
            Messaging.SingleEmailMessage providerEmail = new Messaging.SingleEmailMessage();
            providerEmail.setToAddresses(providerEmails);
            providerEmail.setSubject('NOTICE OF HEALTH & SAFETY FITNESS INSPECTIONS');
            providerEmail.setHtmlBody(htmlBody);
            providerEmail.setOrgWideEmailAddressId(owea.Id);
            providerEmail.setSaveAsActivity(false);
            
            return providerEmail;
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'createProviderEmail', 
                'Error creating provider email for building ' + building.Name + ': ' + e.getMessage(), 'ERROR');
            return null;
        }
    }
    
    // Build building address from Location fields
    private String getBuildingAddress(Building__c building) {
        List<String> addressParts = new List<String>();
        if (building.Location__r?.VisitorAddress?.Street != null) {
            addressParts.add(building.Location__r.VisitorAddress.Street);
        }
        if (building.Location__r?.VisitorAddress?.City != null) {
            addressParts.add(building.Location__r.VisitorAddress.City);
        }
        if (building.Location__r?.VisitorAddress?.State != null) {
            addressParts.add(building.Location__r.VisitorAddress.State);
        }
        if (building.Location__r?.VisitorAddress?.PostalCode != null) {
            addressParts.add(building.Location__r.VisitorAddress.PostalCode);
        }
        return addressParts.isEmpty() ? 'N/A' : String.join(addressParts, ', ');
    }
    
    // Finish method - Log completion status
    public void finish(Database.BatchableContext bc) {
        String message = 'Follow-up Scheduling Notice Batch completed. ' +
                        'Success: ' + successCount + ', Errors: ' + errorCount;
        
        if (!errorMessages.isEmpty()) {
            message += '. Error details: ' + String.join(errorMessages, '; ');
        }
        
        System.debug(message);
        
        if (errorCount > 0) {
            CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'finish', 
                message, 'WARNING');
        } else {
            CreateLogMessage.logMessageRecord('EA_FollowUpSchedulingBatch', 'finish', 
                message, 'INFO');
        }
    }
}