/*
*********************************************************

Apex Class Name    : TaskEARegionDataFixBatch
Created Date       : December 24, 2025
@description       : DHC-5224 - Batch class to populate EA_Region__c and Shelter_Region__c 
                     on Task records based on WhatId object type.
                     Excludes Email/SMS tasks.
@author            : Pooja Pant
*********************************************************
*/
/** @description Batch class to populate EA_Region__c and Shelter_Region__c on Task records */
public class TaskEARegionDataFixBatch implements Database.Batchable<SObject> {
    
    /** @description Returns query locator for Task records requiring region data fix */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, WhatId,What.Type,Owner.Name, EA_Region__c, Shelter_Region__c 
            FROM Task 
            WHERE WhatId != null 
            AND What.Type IN ('Case', 'Visit', 'PublicComplaint', 'Assessment', 'Inquiry_Intake__c', 'Case_Family__c')
            AND (NOT Subject LIKE 'Email%') 
            AND (NOT Subject LIKE 'SMS%') 
            AND (EA_Region__c = null OR Shelter_Region__c = null)
        ]);
    }
    
    /** @description Processes Task records and updates region fields based on WhatId object type */
    public void execute(Database.BatchableContext bc, List<Task> tasks) {
        // Categorize WhatIds by object type
        Set<Id> caseIds = new Set<Id>();
        Set<Id> visitIds = new Set<Id>();
        Set<Id> publicComplaintIds = new Set<Id>();
        Set<Id> assessmentIds = new Set<Id>();
        Set<Id> inquiryIntakeIds = new Set<Id>();
        Set<Id> caseFamilyIds = new Set<Id>();
        
        for (Task t : tasks) {
            String objType = t.WhatId.getSObjectType().getDescribe().getName();
            if (objType == 'Case') {
                caseIds.add(t.WhatId);
            } else if (objType == 'Visit') {
                visitIds.add(t.WhatId);
            } else if (objType == 'PublicComplaint') {
                publicComplaintIds.add(t.WhatId);
            } else if (objType == 'Assessment') {
                assessmentIds.add(t.WhatId);
            } else if (objType == 'Inquiry_Intake__c') {
                inquiryIntakeIds.add(t.WhatId);
            } else if (objType == 'Case_Family__c') {
                caseFamilyIds.add(t.WhatId);
            }
        }
        
        // Build region mappings (WhatId -> Map of eaRegion/shelterRegion)
        Map<Id, Map<String, String>> regionMap = new Map<Id, Map<String, String>>();
        
        // Case: EA_Region + EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c
        for (Case c : [SELECT Id, EA_Region__c, EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
                      FROM Case WHERE Id IN :caseIds]) {
            regionMap.put(c.Id, new Map<String, String>{
                'eaRegion' => c.EA_Region__c,
                'shelterRegion' => c.EA_Unit_Name__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c
            });
        }
        
        // Visit: NO EA_Region, Unit__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c
        for (Visit v : [SELECT Id, Unit__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
                       FROM Visit WHERE Id IN :visitIds]) {
            regionMap.put(v.Id, new Map<String, String>{
                'eaRegion' => null,
                'shelterRegion' => v.Unit__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c
            });
        }
        
        // PublicComplaint: EA_Case__r.EA_Region__c + EA_Case__r.EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c
        for (PublicComplaint pc : [SELECT Id, EA_Case__r.EA_Region__c, 
                                          EA_Case__r.EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
                                  FROM PublicComplaint WHERE Id IN :publicComplaintIds]) {
            regionMap.put(pc.Id, new Map<String, String>{
                'eaRegion' => pc.EA_Case__r?.EA_Region__c,
                'shelterRegion' => pc.EA_Case__r?.EA_Unit_Name__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c
            });
        }
        
        // Assessment: Get CaseId then query Case - using Map for O(1) lookup
        Map<Id, Id> assessmentToCaseMap = new Map<Id, Id>();
        for (Assessment a : [SELECT Id, CaseId FROM Assessment WHERE Id IN :assessmentIds AND CaseId != null]) {
            assessmentToCaseMap.put(a.Id, a.CaseId);
            caseIds.add(a.CaseId);
        }
        
        // Inquiry_Intake__c: HHH_Case__r.EA_Region__c + HHH_Case__r.EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c
        for (Inquiry_Intake__c ii : [SELECT Id, HHH_Case__r.EA_Region__c, 
                                            HHH_Case__r.EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
                                    FROM Inquiry_Intake__c WHERE Id IN :inquiryIntakeIds]) {
            regionMap.put(ii.Id, new Map<String, String>{
                'eaRegion' => ii.HHH_Case__r?.EA_Region__c,
                'shelterRegion' => ii.HHH_Case__r?.EA_Unit_Name__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c
            });
        }
        
        // Case_Family__c: Case__r.EA_Region__c + Case__r.EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c
        for (Case_Family__c cf : [SELECT Id, Case__r.EA_Region__c, 
                                         Case__r.EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
                                 FROM Case_Family__c WHERE Id IN :caseFamilyIds]) {
            regionMap.put(cf.Id, new Map<String, String>{
                'eaRegion' => cf.Case__r?.EA_Region__c,
                'shelterRegion' => cf.Case__r?.EA_Unit_Name__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c
            });
        }
        
        // Query Cases for Assessment mapping (single query, no nested loops)
        Map<Id, Case> caseMapForAssessment = new Map<Id, Case>([
            SELECT Id, EA_Region__c, EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
            FROM Case WHERE Id IN :assessmentToCaseMap.values()
        ]);
        
        // Map Assessment to regions using Case map
        for (Id assessmentId : assessmentToCaseMap.keySet()) {
            Id caseId = assessmentToCaseMap.get(assessmentId);
            Case c = caseMapForAssessment.get(caseId);
            if (c != null) {
                regionMap.put(assessmentId, new Map<String, String>{
                    'eaRegion' => c.EA_Region__c,
                    'shelterRegion' => c.EA_Unit_Name__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c
                });
            }
        }
        
        // Update tasks
        List<Task> tasksToUpdate = new List<Task>();
        
        for (Task t : tasks) {
            if (!regionMap.containsKey(t.WhatId)) {
                continue;
            }
            
            Map<String, String> regions = regionMap.get(t.WhatId);
            Boolean changed = false;
            
            if (t.EA_Region__c == null && regions.get('eaRegion') != null) {
                t.EA_Region__c = regions.get('eaRegion');
                changed = true;
            }
            if (t.Shelter_Region__c == null && regions.get('shelterRegion') != null) {
                t.Shelter_Region__c = regions.get('shelterRegion');
                changed = true;
            }
            
            if (changed) {
                tasksToUpdate.add(t);
            }
        }
        
        if (!tasksToUpdate.isEmpty()) {
            Database.update(tasksToUpdate, false);
        }
    }
    
    /** @description Performs post-batch processing operations */
    public void finish(Database.BatchableContext bc) {
        // Batch completed
    }
}