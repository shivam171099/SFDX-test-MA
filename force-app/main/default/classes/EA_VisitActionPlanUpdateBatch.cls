/*
------------------------------------------------
* @NAME             :   EA_VisitActionPlanUpdateBatch 
* @DESCRIPTION      :   Updates action plan on visits whose status is planned
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   14/01/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public with sharing class EA_VisitActionPlanUpdateBatch implements Database.Batchable<sObject> {
    
    /** @description Returns query locator for visits with Planned status */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, VisitTypeId, Inspection_Visit_Type__c
            FROM Visit 
            WHERE Status = 'Planned' 
            AND Inspection_Visit_Type__c != 'Follow-up' 
            AND Inspection_Visit_Type__c != '24-Hour Follow-Up'
          
        ]);
    }
    
    /** @description Processes visits and recreates action plans from templates */
    public void execute(Database.BatchableContext bc, List<Visit> scope) {
        Set<Id> visitIds = new Set<Id>();
        Set<Id> visitTypeIds = new Set<Id>();
        
        for (Visit visitRecord : scope) {
            visitIds.add(visitRecord.Id);
            if (visitRecord.VisitTypeId != null) {
                visitTypeIds.add(visitRecord.VisitTypeId);
            }
        }
        
        if (visitTypeIds.isEmpty()) return;
        
        // PHASE 1: Complete cleanup of all existing records (order matters due to dependencies)
        // Delete InspectionAssessmentInd records first (child records)
        List<InspectionAssessmentInd> existingIndicators = [
            SELECT Id 
            FROM InspectionAssessmentInd 
            WHERE Visit__c IN :visitIds
        ];
        
        if (!existingIndicators.isEmpty()) {
            delete existingIndicators;
        }
        
        // Delete existing action plans first (parent records) - this should cascade or allow deletion of dependent tasks
        List<ActionPlan> existingActionPlans = [
            SELECT Id 
            FROM ActionPlan 
            WHERE TargetId IN :visitIds
        ];
        
        if (!existingActionPlans.isEmpty()) {
            delete existingActionPlans;
        }
        
        // Delete AssessmentTask records after ActionPlan deletion
        List<AssessmentTask> existingAssessmentTasks = [
            SELECT Id 
            FROM AssessmentTask 
            WHERE ParentId IN :visitIds
        ];
        
        if (!existingAssessmentTasks.isEmpty()) {
            try {
                delete existingAssessmentTasks;
            } catch (DmlException e) {
                System.debug('AssessmentTask deletion failed (may have been cascade deleted): ' + e.getMessage());
                // Continue processing as tasks may have been cascade deleted with ActionPlan
            }
        }
        
        // PHASE 2: Create new action plans only after complete cleanup
        // Get inspection types with action plan templates
       Map<Id, Id> visitTypeToTemplateMap = new Map<Id, Id>();
        for (InspectionType it : [
            SELECT Id, Action_Plan_Template__c
            FROM InspectionType 
            WHERE Id IN :visitTypeIds 
            AND Action_Plan_Template__c != NULL
        ]) {
            visitTypeToTemplateMap.put(it.Id, it.Action_Plan_Template__c);
        }
        
        // Get action plan templates and versions
        Set<Id> templateIds = new Set<Id>(visitTypeToTemplateMap.values());
        Map<Id, ActionPlanTemplate> templateMap = new Map<Id, ActionPlanTemplate>([
            SELECT Id, Name, ActionPlanType
            FROM ActionPlanTemplate 
            WHERE Id IN :templateIds
        ]);
        
        Map<Id, Id> templateToVersionMap = new Map<Id, Id>();
        for (ActionPlanTemplateVersion aptv : [
            SELECT Id, ActionPlanTemplateId
            FROM ActionPlanTemplateVersion 
            WHERE ActionPlanTemplateId IN :templateIds
            AND Status = 'Final'
        ]) {
            templateToVersionMap.put(aptv.ActionPlanTemplateId, aptv.Id);
        }
        
        // Create new action plans
        List<ActionPlan> actionPlansToInsert = new List<ActionPlan>();
        for (Visit visitRecord : scope) {
            if (visitRecord.VisitTypeId == null) continue;
            
            Id templateId = visitTypeToTemplateMap.get(visitRecord.VisitTypeId);
            if (templateId == null) continue;
            
            ActionPlanTemplate template = templateMap.get(templateId);
            Id templateVersionId = templateToVersionMap.get(templateId);
            
            if (template != null && templateVersionId != null) {
                ActionPlan newActionPlan = new ActionPlan();
                newActionPlan.ActionPlanTemplateVersionId = templateVersionId;
                newActionPlan.TargetId = visitRecord.Id;
                newActionPlan.StartDate = Date.today();
                newActionPlan.Name = template.Name;
                newActionPlan.ActionPlanType = template.ActionPlanType;
                
                actionPlansToInsert.add(newActionPlan);
            }
        }
        
        if (!actionPlansToInsert.isEmpty()) {
            insert actionPlansToInsert;
        }
    }
    
    /** @description Logs completion message when batch finishes */
    public void finish(Database.BatchableContext bc) {
        System.debug('EAVisitActionPlanUpdateBatch completed');
    }
}