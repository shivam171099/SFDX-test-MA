public class EA_AssessmentDisabilityJunctionScript {
    
    public static void execute() {
        // Query Assessment records
        List<Assessment> assessments = [SELECT Id, EA_ChildAssessmentCaseNumber__c,EA_RequestedAccommodation__c FROM Assessment WHERE EA_ChildAssessmentCaseNumber__c != null AND EA_PersonDisabilityChild__c = null LIMIT 10000 ];
        
        if(assessments.isEmpty()) return;
        
        // Get case numbers
        Set<String> caseNumbers = new Set<String>();
        Map<String, List<Assessment>> caseToAssessmentsMap = new Map<String, List<Assessment>>();
        
        for(Assessment assess : assessments) {
            caseNumbers.add(assess.EA_ChildAssessmentCaseNumber__c);
            if(!caseToAssessmentsMap.containsKey(assess.EA_ChildAssessmentCaseNumber__c)) {
                caseToAssessmentsMap.put(assess.EA_ChildAssessmentCaseNumber__c, new List<Assessment>());
            }
            caseToAssessmentsMap.get(assess.EA_ChildAssessmentCaseNumber__c).add(assess);
        }
        
        // Query PersonDisability records
        List<PersonDisability__c> disabilities = [SELECT Id, Case__c,EA_ReasonableAccomodationReason__c FROM PersonDisability__c WHERE Case__c IN :caseNumbers LIMIT 10000 ];
        
        Map<String, List<PersonDisability__c>> caseToDisabilitiesMap = new Map<String, List<PersonDisability__c>>();
        for(PersonDisability__c pd : disabilities) {
            if(!caseToDisabilitiesMap.containsKey(pd.Case__c)) {
                caseToDisabilitiesMap.put(pd.Case__c, new List<PersonDisability__c>());
            }
            caseToDisabilitiesMap.get(pd.Case__c).add(pd);
        }
        
        // Get existing junction records to avoid duplicates
        Set<String> existingKeys = new Set<String>();
        for(EA_Disability_Assessment_Relationship__c existing : [SELECT Assessment__c, Disability_Information__c FROM EA_Disability_Assessment_Relationship__c WHERE Assessment__c IN :assessments]) {
            existingKeys.add(existing.Assessment__c + '_' + existing.Disability_Information__c);
        }
        
        // Create junction records
        List<EA_Disability_Assessment_Relationship__c> junctionRecords = new List<EA_Disability_Assessment_Relationship__c>();
        
        for(String caseNumber : caseToAssessmentsMap.keySet()) {
            List<PersonDisability__c> caseDisabilities = caseToDisabilitiesMap.get(caseNumber);
            if(caseDisabilities == null) continue;
            
            for(Assessment assess : caseToAssessmentsMap.get(caseNumber)) {
                for(PersonDisability__c disability : caseDisabilities) {
                    String key = assess.Id + '_' + disability.Id;
                    if(!existingKeys.contains(key) && disability.EA_ReasonableAccomodationReason__c.contains(assess.EA_RequestedAccommodation__c)) {
                        junctionRecords.add(new EA_Disability_Assessment_Relationship__c(
                            Assessment__c = assess.Id,
                            Disability_Information__c = disability.Id
                        ));
                    }
                }
            }
        }
        
        // Insert junction records
        if(!junctionRecords.isEmpty()) {
            insert junctionRecords;
            System.debug('Created ' + junctionRecords.size() + ' junction records');
        }
    }
}