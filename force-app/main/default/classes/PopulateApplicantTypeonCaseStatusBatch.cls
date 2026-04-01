global class PopulateApplicantTypeonCaseStatusBatch implements Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query  = 'SELECT Id, Field_1043__c, Field_1131__c FROM CaseStatus__c where Field_1131__c = \'\''; 
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<CaseStatus__c> Casestatus) {
        
        Set<String> CaseNumbers = new Set<String>();
        if(!Casestatus.isEmpty()){
            for(CaseStatus__c cs : Casestatus){
                CaseNumbers.add(cs.Field_1043__c);
            }
            
            Map<String,String> casemap = new  Map<String,String>();
            
            for(Case c : [Select Id,CaseNumber, Application_Type__c from case where CaseNumber in :CaseNumbers]){
                casemap.put(c.CaseNumber,c.Application_Type__c);
            }
            
            for (CaseStatus__c cs : Casestatus) {
                cs.Field_1131__c = casemap.get(cs.Field_1043__c);
            }
            update Casestatus;
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
}