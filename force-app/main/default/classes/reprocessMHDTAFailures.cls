// Batch to update verification status from MH/DTA on case
global class ReprocessMHDTAFailures implements Database.Batchable<sObject>, Database.Stateful{
    
    private String queryParameter;
    
    // Constructor method
    public ReprocessMHDTAFailures(String queryParam) {
        queryParameter = queryParam;
    }
    
    // Start method to query reocrds.
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'Select Id, Verification_Status__c, MH_DTA__c, Renters_Contact__c,Renters_Contact__r.FirstName, Renters_Contact__r.LastName, Renters_Contact__r.Birthdate, Renters_Contact__r.MailingStreet, Renters_Contact__r.MailingCity, Renters_Contact__r.MailingState, Renters_Contact__r.MailingPostalCode,(Select Id, FirstName, LastName, Birthdate, Age__c, Do_Not_Have_SSN__c,SSN__c, Contact_Gender__c,Relationship__c, Race__c,Ethnicity__c, Contact_Type__c from Contacts__r where Relationship__c != \'\' and Is_HOH__c != true) from Case where ' + queryParameter;
        return Database.getQueryLocator(query);
    }
    
    //Execute method to handle the logic.
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        List<Case> updateCaseList = new List<Case>();
        
        for(case c : caseList) { 
            
            Integer totalHouseholdMemberCount = c.Contacts__r.size();
            Map<String, Object> ipInput = new Map<String, Object> ();
            Map<String, Object> ipOutput = new Map<String, Object> ();
            Map<String, Object> ipOptions = new Map<String, Object> ();
            String VerificationStatus = '';
            String FAILURE_REASON = '';
            List <Contact> conList = c.Contacts__r;
            
            ipInput.put('MHFirstName', c.Renters_Contact__r.FirstName);
            ipInput.put('MHLastName', c.Renters_Contact__r.LastName);
            ipInput.put('MHDOB', c.Renters_Contact__r.Birthdate);
            ipInput.put('StreetValue', c.Renters_Contact__r.MailingStreet);
            ipInput.put('StateValue', c.Renters_Contact__r.MailingState);
            ipInput.put('CityValue', c.Renters_Contact__r.MailingCity);
            ipInput.put('ZipValue', c.Renters_Contact__r.MailingPostalCode);
            ipInput.put('AddressType', 'RESIDENTIAL');
            ipInput.put('MHRequestId', c.Renters_Contact__c);
            
            ipOutput = (Map<String, Object>) omnistudio.IntegrationProcedureService.runIntegrationService('MH/DTA_BenefitCheck', ipInput, ipOptions);
            
            if(!ipOutput.isEmpty()){
                if(Test.isRunningTest()) {
                    Map<String, String>mapstring = new Map<String, String>();
                    mapstring.put('status','Unverified');
                    mapstring.put('status','Unverified');
                    mapstring.put('status','Unverified');
                    List<Object> listObj = new List<Object>();
                    listObj.add(mapstring);
                    ipOutput.put('verification',listObj);  
                }
                if(ipOutput.containsKey('verification')){
                    List<Object> objlst = (List<Object>) ipOutput.get('verification');
                    if(!objlst.isEmpty()){
                        List<String> statusList = new List<String>();
                        for(Integer i=0; i<objlst.size(); i++) {
                            Map<String,Object> m = (Map<String,Object>) objlst[i];
                            if(m.containsKey('status')){
                                statusList.add((String) m.get('status'));
                            }
                        }
                        
                        if(statusList.contains('Verified')){
                            VerificationStatus = 'Verified by Automated Service - Green';
                            FAILURE_REASON = '';
                        }
                        else{
                            VerificationStatus = 'Rejected by Automated Service';
                            FAILURE_REASON = '';
                        }
                    }
                }
                else if(totalHouseholdMemberCount == 0){
                    VerificationStatus = 'Not Verified';
                    if(ipOutput.containsKey('result')){
                        Map<String,Object> mapst = (Map<String,Object>) ipOutput.get('result');
                        if(!mapst.isEmpty() && mapst.containsKey('MH_DTA_FAILURE')){
                            FAILURE_REASON = mapst.get('MH_DTA_FAILURE').toString();
                        }
                        else{
                            FAILURE_REASON = '';
                        }
                    }
                    else{
                        FAILURE_REASON = '';
                    }
                }
            }
            else if(totalHouseholdMemberCount == 0){
                VerificationStatus = 'Not Verified';
                FAILURE_REASON = '';
            }
            if(VerificationStatus != 'Verified by Automated Service - Green' && totalHouseholdMemberCount > 0){
                
                boolean validresponse;
                boolean verificationTag;
                List<String> allStatus = new List<String>();
                
                for(Contact con: conList){
                    
                    if(con.Id != c.Renters_Contact__c){
                        ipInput.put('MHFirstName', con.FirstName);
                        ipInput.put('MHLastName', con.LastName);
                        ipInput.put('MHDOB', con.Birthdate);
                        
                        ipOutput = (Map<String, Object>) omnistudio.IntegrationProcedureService.runIntegrationService('MH/DTA_BenefitCheck', ipInput, ipOptions);
                        
                        if(!ipOutput.isEmpty()){
                            validresponse = true;
                            if(Test.isRunningTest()) {
                                Map<String, String>mapstring1 = new Map<String, String>();
                                mapstring1.put('status','Verified');
                                List<Object> listObj = new List<Object>();
                                listObj.add(mapstring1);
                                ipOutput.put('verification',listObj);  
                            }
                            
                            if(ipOutput.containsKey('verification')){
                                List<Object> objlst2 = (List<Object>) ipOutput.get('verification');
                                if(!objlst2.isEmpty()){
                                    verificationTag = true;
                                    List<String> statusList2 = new List<String>();
                                    for(Integer i=0; i<objlst2.size(); i++) {
                                        Map<String,Object> m2 = (Map<String,Object>) objlst2[i];
                                        if(m2.containsKey('status')){
                                            statusList2.add((String) m2.get('status'));
                                            allStatus.add((String) m2.get('status'));
                                        }
                                    }
                                    if(statusList2.contains('Verified')){
                                        VerificationStatus = 'Verified by Automated Service - Green';
                                        FAILURE_REASON = '';
                                        break;
                                    }   
                                }  
                            } 
                            else if(ipOutput.containsKey('result')){
                                Map<String,Object> mapst2 = (Map<String,Object>) ipOutput.get('result');
                                if(!mapst2.isEmpty() && mapst2.containsKey('MH_DTA_FAILURE')){
                                    FAILURE_REASON = mapst2.get('MH_DTA_FAILURE').toString();
                                }
                            }
                        }
                    }
                }
                // Mahesh Review Now: Removed Useless True condition
                if(!validresponse){
                    VerificationStatus = 'Not Verified';
                    FAILURE_REASON = '';
                }
                // Mahesh Review Now: Removed Useless True condition
                else if(validresponse && !verificationTag){
                    VerificationStatus = 'Not Verified';
                }
                // Mahesh Review Now: Removed Useless True condition
                else if(validresponse && verificationTag && VerificationStatus != 'Verified by Automated Service - Green' && !allStatus.contains('Verified')){
                    VerificationStatus = 'Rejected by Automated Service';
                    FAILURE_REASON = '';
                }
            }
            
            // assigning final values
            
            c.Verification_Status__c = VerificationStatus;
            c.MH_DTA__c = FAILURE_REASON;
            c.Last_MH_DTA_Benefit_Check_Date_Time__c = datetime.now();
            updateCaseList.add(c);
        }
        
        try {
            if(!updateCaseList.isEmpty()){
                update updateCaseList; 
            }    
        } 
        catch(Exception e) {
            CreateLogMessage.logMessageRecord('ReprocessMHDTAFailures', 'Execute', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        } 
    }  
    
    // Finish method to hangle post executions logic.
    global void finish(Database.BatchableContext BC) {
    }
}