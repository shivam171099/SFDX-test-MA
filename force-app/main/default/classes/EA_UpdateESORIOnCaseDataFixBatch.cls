/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_UpdateESORIOnCaseDataFixBatch
* @DESCRIPTION  :  Update eSORI for missing cases
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  23/04/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

public with sharing class EA_UpdateESORIOnCaseDataFixBatch implements Database.Batchable<SObject> {
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // query to fetch Cases where EA_eSORI_level__c is null on Case
        return Database.getQueryLocator([SELECT Id,CaseNumber,EA_eSORI_level__c,createddate,status,EA_Household_Composition__c FROM Case WHERE Id NOT IN (SELECT case__c FROM case_family__c WHERE EA_PositiveFindings__c=null AND Contact_Age__c >9) AND EA_eSORI_level__c = '' AND RECORDTYPE.DeveloperName  ='EA_Family_Shelter' AND EA_Household_Composition__c >0 WITH SECURITY_ENFORCED]);
    }
    
    public void execute(Database.BatchableContext BC, List<Case> scope) {
        // query to fetch Case Family records
        List<Case_Family__c> caseFamilyRecs = [SELECT Id,EA_IfPositiveFindingsEnterSexOffender__c,EA_PositiveFindings__c,Case__c,Contact_Age__c FROM Case_Family__c WHERE Case__c IN :scope AND Contact_Age__c > 9 AND EA_PositiveFindings__c != null WITH SECURITY_ENFORCED ORDER BY EA_IfPositiveFindingsEnterSexOffender__c ASC];
        
        //iterate over caseFamilyRecs list and create map with Case Id as Key and case family asscociated to it as values
        Map<Id,List<Case_Family__c>> caseToCaseFamilyMap = new Map<Id,List<Case_Family__c>>();
        Map<Id,Case> caseMapUpdate = new Map<Id,Case>();
            for(Case_Family__c cf : caseFamilyRecs){
              //  if (!caseMapUpdate.containsKey(cf.Case__c) || caseMapUpdate.get(cf.Case__c).EA_eSORI_level__c == 'None') {
                    string eSORILevel = (cf.EA_IfPositiveFindingsEnterSexOffender__c != Null) ? cf.EA_IfPositiveFindingsEnterSexOffender__c : 'None';
                    caseMapUpdate.put(cf.Case__c, new Case(Id = cf.Case__c, EA_eSORI_level__c= eSORILevel));
                //}
                
            }
        
        
        if (!caseMapUpdate.keySet().isEmpty()) {
            update caseMapUpdate.values();
        }
        
    }
    
    public void finish(Database.BatchableContext BC) {
        
    }
}