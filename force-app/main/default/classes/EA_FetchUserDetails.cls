/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_FetchUserDetails
* @DESCRIPTION  :  Class to fetch User details for EA_CaseFlexCard Flexcard
* @AUTHOR       :  Anshul Goel
* @DATE         :  06/01/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Ashwini                     20/02/2025                    DHC-3564 changes, DHC-4143 changes
Mahesh                      24/09/2025                    DHC-4951 Added New Method to create a task if user will select ADA Accomodation 
Mahesh                      29/10/2025                    DHC-5045 Added New Method to delete Content Document Via Autolauched flow 
*/
global With sharing  class EA_FetchUserDetails implements OmniStudio.VlocityOpenInterface,Callable{
    public static final String  classname ='EA_FetchUserDetails';
    public static final String errorType ='Error';
    public Object call(String action, Map<String, Object> args) {
        
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        
        return invokeMethod(action, input, output, options);
    }
    // this method is calling out to getUserDetails method and returning the result as true if the arguement passed is same
    global Boolean invokeMethod(String methodName, Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options) {
        Boolean result = true;
        try {
            if ('getUserDetails'.equalsIgnoreCase(methodName)) {
                getUserDetails(inputMap,outMap,options);
            } 
            // DHC-4143 changes starts
            if(methodName.equals('DisplayHouseHoldMember')) {
                displayHouseHoldMember(inputMap, outMap, options);
            }
            if(methodName.equals('CheckCriminalRecordAddedForIndicatedMem')) {
                checkCriminalRecAddedForIndicatedMem(inputMap, outMap, options);  
            }
            // DHC-4143 changes ends
            // DHC-3564 changes starts
            if(methodName.equals('SelectApealEventOptions')) {
                selectApealEventOptions(inputMap, outMap, options);
            }           
            //DHC-3564 changes ends
            // DHC-3421 Changes
            if(methodName.equals('fetchApplicantDetailsForAdvocate')) {
                fetchApplicantDetailsForAdvocate(inputMap, outMap, options);              
            }
            else if(methodName.equals('searchEACase')) {
            try{
                searchEACase(inputMap, outMap, options);
            }catch(Exception ex){
                CreateLogMessage.logMessageRecord('searchEACase', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        	}
        else if(methodName.equals('linkEACaseToHomeBaseCase')) {
            try{
                linkEACaseToHomeBaseCase(inputMap, outMap, options);
            }catch(Exception ex){
                CreateLogMessage.logMessageRecord('linkEACaseToHomeBaseCase', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        else if(methodName.equals('createPortalUser')) {
                try{
                    createPortalUser(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('createPortalUser', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
      
        else if(methodName.equals('displayAcceptOwnerShip')) {
                try{
                    displayAcceptOwnerShip(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('displayAcceptOwnerShip', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
         else if(methodName.equals('cloneCase')) {
                try{
                    cloneCase(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('cloneCase', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            // DHC-4951 Changes
        else if(methodName.equals('createTaskForADAAccomodation')) { 
                try{
                    createTaskForADAAccomodation(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('createTaskForADAAccomodation', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }  // DHC-4951 End
            // DHC-5045 New method for deleting existing documents
            else if(methodName.equals('deleteExistingDocuments')) {
                try{
                    deleteExistingDocuments(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('deleteExistingDocuments', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            // DHC-5045 End
            // DHC-5197 changes
             else if(methodName.equals('fetchExistingRAAppeal')) {
                try{
                    fetchExistingRAAppeal(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('fetchExistingRAAppeal', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            else if(methodName.equals('fetchHomeBaseCase')) {
                try{
                    fetchHomeBaseCase(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('fetchHomeBaseCase', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            else if(methodName.equals('createTaskOnHomeBaseCase')) {
                try{
                    createTaskOnHomeBaseCase(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('createTaskOnHomeBaseCase', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            // DHC-5197 changes end
            else if(methodName.equals('fetchMatchingPersonAccounts')) {
                try{
                    fetchMatchingPersonAccounts(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('fetchMatchingPersonAccounts', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            
            else if(methodName.equals('fetchDuplicateContacts')) {
                try{
                    fetchDuplicateContacts(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('fetchDuplicateContacts', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }
            else if(methodName.equals('processPAForFuzzyDuplicates')) {
                try{
                    processPAForFuzzyDuplicates(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('processPAForFuzzyDuplicates', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            } 
            else if(methodName.equals('fetchDuplicateCons')) {
                try{
                    fetchDuplicateCons(inputMap, outMap, options);
                }catch(Exception ex){
                    CreateLogMessage.logMessageRecord('fetchDuplicateCons', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
                }
            }    
            
        } catch (Exception e) {
            system.debug(System.LoggingLevel.ERROR,'Error >> '+e.getMessage()+ ' Line Number > '+e.getLineNumber());
            result = false;
        }
        return result;
    }
    
         // DHC-3421 Changes
         public void fetchApplicantDetailsForAdvocate(Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options){
            String FirstName = (string)options.get('FirstName');
            String LastName = (string)options.get('LastName');
            String dateValue = (string)options.get('DateOfBirth');           
            String UserId = (string)options.get('userId');           
            Date Birthdate = Date.ValueOf(dateValue);
            String UserContact = (string)options.get('UserContact');
            Boolean DoNotHaveSSN = (Boolean)options.get('NotHaveSSN');
            String SSN = (string)options.get('SSN');
            String recordTypeName = (string)options.get('recordTypeName');
            
            If(String.isNOTBlank(LastName)){
                if (recordTypeName == 'RAFT_Application') {
                    List<Contact> ContactResult = new List<Contact>();
                    List<Case> CaseWithPaymentStatus = [SELECT Renters_Contact__c From Case Where Renters_Contact__r.FirstName =: FirstName 
                                                        AND Renters_Contact__r.LastName =: LastName AND
                                                        recordType.Developername =: recordTypeName AND 
                                                        Status IN ('Ready for Payment','Submitted for Payment','Arrearage Paid (Stipend Pending)','Paid','Payment Recoupment Attempted','Payment Recouped','Payment Returned') WITH SECURITY_ENFORCED ORDER BY Renters_Contact__r.createddate desc LIMIT 100];
                    Set<Id> RentersContactsIds = new Set<Id>();
                    For(Case c: CaseWithPaymentStatus){
                        RentersContactsIds.add(c.Renters_Contact__c);
                    }
                    If(!RentersContactsIds.isEmpty()){
                        ContactResult = [SELECT Id from Contact Where 
                                         FirstName =: FirstName 
                                         AND LastName =: LastName 
                                         AND ID IN: RentersContactsIds 
                                         AND Birthdate =: Birthdate 
                                         AND ID !=: UserContact 
                                         AND createdById =: UserId
                                         AND ((Do_Not_Have_SSN__c =: false AND SSN__c =: SSN) OR (Do_Not_Have_SSN__c =: true AND SSN__c =: '')) 
                                         WITH SECURITY_ENFORCED ORDER BY CreatedDate DESC LIMIT 1];  
                    }
                    If(!ContactResult.isEmpty()){
                        Id ContactId = ContactResult.get(0).Id;
                        outMap.put('ContactIdForExixtingContact',ContactId);
                    }
                    Else{
                        String ConId = [SELECT Id from Contact Where 
                                        FirstName =: FirstName 
                                        AND LastName =: LastName 
                                        AND Birthdate =: Birthdate 
                                        AND ID !=: UserContact 
                                        AND createdById =: UserId
                                        AND ((Do_Not_Have_SSN__c =: false AND SSN__c =: SSN) OR (Do_Not_Have_SSN__c =: true AND SSN__c =: ''))
                                        WITH SECURITY_ENFORCED ORDER BY CreatedDate DESC LIMIT 1].Id;
                        outMap.put('ContactIdForExixtingContact',ConId);
                    }
                }
                else If(recordTypeName == 'EA_Family_Shelter'){
                    List<Contact> ContactRecord = [SELECT Id,(SELECT CaseNumber FROM Renters_Cases1__r WHERE Status IN ('Draft','Submitted','Under Review','Waitlist','Placement Offered','Family Placed')) from Contact Where 
                                             FirstName =: FirstName 
                                             AND LastName =: LastName 
                                             AND Birthdate =: Birthdate 
                                             AND ID !=: UserContact 
                                             AND createdById =: UserId
                                             AND ID IN (SELECT Renters_Contact__c FROM Case WHERE Status IN ('Draft','Submitted','Under Review','Waitlist','Placement Offered','Family Placed') AND createdById =: UserId)
                                             AND ((Do_Not_Have_SSN__c =: false AND SSN__c =: SSN) OR (Do_Not_Have_SSN__c =: true AND SSN__c =: ''))
                                             WITH SECURITY_ENFORCED ORDER BY CreatedDate DESC LIMIT 1];
                    If(!ContactRecord.isEmpty()){
                            outMap.put('DuplicateRecordFound',true);
                            outMap.put('cases',ContactRecord[0].Renters_Cases1__r[0].CaseNumber);
                    } else {
                        ContactRecord = [SELECT Id from Contact Where 
                                             FirstName =: FirstName 
                                             AND LastName =: LastName 
                                             AND Birthdate =: Birthdate 
                                             AND ID !=: UserContact 
                                             AND createdById =: UserId
                                             AND ID IN (SELECT Renters_Contact__c FROM Case WHERE Status NOT IN ('Draft','Submitted','Under Review','Waitlist','Placement Offered','Family Placed') AND createdById =: UserId)
                                             AND ((Do_Not_Have_SSN__c =: false AND SSN__c =: SSN) OR (Do_Not_Have_SSN__c =: true AND SSN__c =: ''))
                                             WITH SECURITY_ENFORCED ORDER BY CreatedDate DESC LIMIT 1];
                        If(!ContactRecord.isEmpty()){
                            outMap.put('ContactIdForExixtingContact',ContactRecord[0].Id);
                        }
                    }
                }
            }
        }
    // This method retrieve the user details
    // Satyam modiefied this on 01/21/25 as a part of review now rule : ApexDoc comments should be present at Class and method level.
    public void getUserDetails(Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options){
        String UserId = (string)inputMap.get('UserId');
        User userdetail = [Select Id,Profile.Name  From User where Id =: UserId];
        outMap.put('UserProfile',userdetail.Profile.Name);
    }
    
    // DHC-4143 changes starts
    /*This method returns options list of household members applicable for the criminal History.*/
    public Set<Id> displayHouseHoldMember(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){
        Map<String,Object> familyMemberDetails = (Map<String, Object>) inputMap.get('AddFamilyMembersScreen');
        String applicantContactId = String.ValueOf(inputMap.get('ContactIdValue'));
        String applicantEverBeenFoundGuilty = String.ValueOf(inputMap.get('ApplicantEverBeenFoundGuilty'));
        String applicantHasPendingCriminalCharges = String.ValueOf(inputMap.get('ApplicantHasCriminalPendingCharges'));
        String applicantName = String.ValueOf(inputMap.get('ApplicantFullName'));
        List<String> contactIdList = new List<String>();
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        Set<Id> contactIds = new Set<Id>();
        if((applicantEverBeenFoundGuilty == 'Yes' || applicantHasPendingCriminalCharges == 'Yes') && applicantContactId != ''){
             Map<String, Object> option = new Map<String, Object>();
            contactIdList.add(applicantContactId);
            option.put('name',applicantContactId);
            option.put('value',applicantName);
            optionList.add(option);
            contactIds.add(applicantContactId);
        }
        List<Object> listOfAddedMembers;
        if(familyMemberDetails != NULL && isCollection(familyMemberDetails.get('FamilyMember'))){
            listOfAddedMembers = (List<Object>)familyMemberDetails.get('FamilyMember');
        }else if(familyMemberDetails != NULL){
            Object familyMember = (Object)familyMemberDetails.get('FamilyMember');
            listOfAddedMembers = new List<Object>();
            listOfAddedMembers.add(familyMember);
        }
        
        if(listOfAddedMembers != NULL){
            for(Object obj : listOfAddedMembers){
                Map<String, Object> famMemDetailsMap = (Map<String, Object>)obj;
                if(String.ValueOf(famMemDetailsMap.get('EA_IsStillPartOfFamily')) != 'No' && (String.ValueOf(famMemDetailsMap.get('HaveYouEverBeenFoundGuiltyFromFamScreen')) == 'Yes' || String.ValueOf(famMemDetailsMap.get('PendingCriminalChargesFromFamScreen')) == 'Yes')){
                    contactIdList.add(String.ValueOf(famMemDetailsMap.get('ContactId')));
                    Map<String, Object> option = new Map<String, Object>();
                    option.put('name',String.ValueOf(famMemDetailsMap.get('ContactId')));
                    option.put('value',String.ValueOf(famMemDetailsMap.get('PersonFullName')));
                    optionList.add(option);
                    contactIds.add(String.ValueOf(famMemDetailsMap.get('ContactId')));
                }
            }
        }
        
        outMap.put('options', optionList);
        return contactIds;
    }
    
    // DHC-4143 changes ends

     //DHC-3564 changes starts 
    /*This method returns true user have not added criminal history record for indicated members*/
    public Boolean checkCriminalRecAddedForIndicatedMem(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){
        Boolean criminalRecNotAddedForIndicatedMem = true;
        Integer counter = 0;
        Map<String,Object> criminalHistoryDetails = (Map<String, Object>) inputMap.get('CriminalHistoryScreen');
        Set<String> contactWithCriminalHistoryIds = new Set<String>();
        Set<Id> householdMemberIds = displayHouseHoldMember(inputMap, outMap, options);
        List<Object> listOfCrminalRecs;
        if(criminalHistoryDetails != NULL && isCollection(criminalHistoryDetails.get('AddCriminalHistory'))){
            listOfCrminalRecs = (List<Object>)criminalHistoryDetails.get('AddCriminalHistory'); 
            
        }else if(criminalHistoryDetails != NULL){
            Object criminalHistories = (Object)criminalHistoryDetails.get('AddCriminalHistory');
            listOfCrminalRecs = new List<Object>();
            listOfCrminalRecs.add(criminalHistories);
        }
        
        if(listOfCrminalRecs != NULL){
            for(Object obj : listOfCrminalRecs){
                Map<String, Object> criminalHistoryDetailsMap = (Map<String, Object>)obj;
                contactWithCriminalHistoryIds.add(String.valueOf(criminalHistoryDetailsMap.get('CriminalHistoryHouseholdMemberName')));
                
            }
        }    
        if(householdMemberIds.size() > 0){
            for(String conId :householdMemberIds){
                if(!contactWithCriminalHistoryIds.contains(conId)){
                    counter++;
                    break;
                }
            }
        }
        criminalRecNotAddedForIndicatedMem = counter > 0 ? true : false;
        outMap.put('criminalRecNotAddedForIndicatedMem',criminalRecNotAddedForIndicatedMem);
        return criminalRecNotAddedForIndicatedMem;
    }
    
    /*This method returns true if the object is collection or not*/
    public static Boolean isCollection(Object input){
        Object test;
        try{
            test = (List<Object>)input;
            return true;
        }
        catch(System.TypeException ex){
            system.debug(System.LoggingLevel.ERROR,'Error >> '+ex.getMessage()+ ' Line Number > '+ex.getLineNumber());
        }
        return false;
    }
    // DHC-4143 changes ends
    
     //DHC-3564 changes starts 
    /*This method returns options list of appeal events applicaple to the case.*/
    public List<Map<String, Object>> selectApealEventOptions(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options)
    {
        try {
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        String caseId = String.valueOf(inputMap.get('ParentCaseId'));
        String parentCaseStatus = String.valueOf(inputMap.get('ParentCaseStatus'));
        Map<String,String> existingAppealCaseMap = new Map<String,String>();
        String appealCaseId = String.valueOf(inputMap.get('AppealIdFromPortal'));
        String operationOnAppeal = String.ValueOf(inputMap.get('AppealOperation'));
        String parentCaseSubStatus = String.valueOf(inputMap.get('ParentCaseSubStatus'));
        Boolean hasApplicationDeniedAppeal = false;
        Boolean hasTerminationAppeal = false;
        Boolean hasplacementTransferredAppeal = false;
        List<Case> appealCaseRecList;
        //DHC-5197 changes
         if (String.isNotBlank(caseId)) {
                // Pass CaseId directly to EA_Get_Appeal_Cases flow
                Map<String, Object> flowParams = new Map<String, Object>();
                flowParams.put('ParentCaseId', caseId);
                flowParams.put('RAAppealCheck', false);
                Flow.Interview.EA_Get_Appeal_Cases getRecords = 
                    new Flow.Interview.EA_Get_Appeal_Cases(flowParams);
                getRecords.start();
                
                // Get results from flow
               appealCaseRecList = (List<Case>) getRecords.getVariableValue('appealCaseList');
        }
        //DHC-5197 ends here
        if(appealCaseRecList != NULL){
           for(Case appealCase : appealCaseRecList){
            if(appealCaseId != '' && appealCase.Id == appealCaseId && operationOnAppeal != '' && operationOnAppeal == 'edit'){
                Continue;
            }
            existingAppealCaseMap.put(appealCase.EA_Selected_Appeal_Event__c,appealCase.Id);
            if(appealCase.EA_Whatareyouappealing__c == 'EA Denial'){ //updated 'Application Denied' to 'EA Denial' as part of DHC-4660
                hasApplicationDeniedAppeal = true;
            }
            //DHC-5197 added additional check to avaoid duplicate appeals for specified appeal reason
            else if(appealCase.EA_Whatareyouappealing__c == 'Termination'){
                hasTerminationAppeal = true;
            }
            else if(appealCase.EA_Whatareyouappealing__c == 'Placement/Transfer'){
                hasplacementTransferredAppeal = true;
            }
            // DHC-5197  ends
         }
       }
        Map<String, Object> option = new Map<String, Object>();
        if((parentCaseStatus == 'Application Denied' || (parentCaseStatus == 'Family Placed' && parentCaseSubStatus == 'Denied')) && existingAppealCaseMap.get(System.Label.EA_Application_Denied_Appeal_Type) == NULL && hasApplicationDeniedAppeal == false){ 
            option.put('name', '1. '+System.Label.EA_Application_Denied_Appeal_Type_En);
            option.put('value',System.Label.EA_Application_Denied_Appeal_Type);
            optionList.add(option);
            
        }
        else if(existingAppealCaseMap.get(System.Label.EA_Termination_Appeal_Type) == NULL && (parentCaseStatus == 'Termination Issued' || parentCaseSubStatus == 'Termination Issued' || parentCaseSubStatus == 'Terminated & Exited' || parentCaseSubStatus == 'Terminated & Aid Pending') && hasTerminationAppeal == false){  //DHC-5197 added additional check to avaoid duplicate appeals for specified appeal reason
            option.put('name', '2. '+ System.Label.EA_Termination_Appeal_Type_En);
            option.put('value',System.Label.EA_Termination_Appeal_Type); 
            optionList.add(option);
            
        }
        
        Map<String, Object> optionTP = new Map<String, Object>();
        if(existingAppealCaseMap.get(System.Label.EA_Placement_Transfer_Appeal_Type) == NULL && (parentCaseStatus == 'Placement Offered' || parentCaseStatus == 'Family Placed') && hasplacementTransferredAppeal == false){  //DHC-5197 added additional check to avaoid duplicate appeals for specified appeal reason
            optionTP.put('name', '3. '+ System.Label.EA_Placement_Transfer_Appeal_Type_En);
            optionTP.put('value',System.Label.EA_Placement_Transfer_Appeal_Type);
            optionList.add(optionTP);
        }
        
        
        List<Case_Family__c> caseFamilyRecList = [SELECT Id,Type__c,Contact__c,Case__c,Status__c,Contact__r.Name,EA_Denied_Date__c FROM Case_Family__c 
                                                  WHERE Case__c =:caseId AND Status__c = 'Denied' 
                                                  AND (Type__c ='EAR' OR Type__c = 'PAAHM') 
                                                  AND (Case__r.Status = 'Recommended Outcome' OR Case__r.Status = 'Waitlist' OR Case__r.Status = 'Placement Offered' OR Case__r.Status = 'Family Placed') WITH SECURITY_ENFORCED LIMIT 50000];
        for(Case_Family__c cf : caseFamilyRecList){
            Map<String, Object> option1 = new Map<String, Object>();
            if(existingAppealCaseMap.get(System.Label.EA_EAR_Denial_Appeal_Type + ' '+cf.Contact__r.Name) == NULL && existingAppealCaseMap.get(System.Label.EA_EAR_Denial_Appeal_Type_En + ' '+cf.Contact__r.Name) == NULL && cf.Status__c == 'Denied' && cf.Type__c == 'EAR'){  //DHC-5197 added additional check to avaoid duplicate appeals for specified appeal reason
                option1.put('name','4. ' + cf.EA_Denied_Date__c?.format('MM/dd/yyyy') + '# '+ System.Label.EA_EAR_Denial_Appeal_Type_En + ' '+cf.Contact__r.Name);
                option1.put('value',System.Label.EA_EAR_Denial_Appeal_Type + ' '+cf.Contact__r.Name);
                optionList.add(option1);
                
            }
            else if(existingAppealCaseMap.get(System.Label.EA_PAAHM_Denial_Appeal_Type + ' '+cf.Contact__r.Name) == NULL && existingAppealCaseMap.get(System.Label.EA_PAAHM_Denial_Appeal_Type_En + ' '+cf.Contact__r.Name) == NULL && cf.Status__c == 'Denied' && cf.Type__c == 'PAAHM'){  //DHC-5197 added additional check to avaoid duplicate appeals for specified appeal reason
                option1.put('name','5. ' +cf.EA_Denied_Date__c?.format('MM/dd/yyyy') + '# ' +System.Label.EA_PAAHM_Denial_Appeal_Type_En + ' '+cf.Contact__r.Name);
                option1.put('value',System.Label.EA_PAAHM_Denial_Appeal_Type + ' '+cf.Contact__r.Name);
                optionList.add(option1);
                
            }
            
        }

        //DHC-5197 added below query to get EA_ViolationIssued__c in English language
        List<NonComplianceEvent__c> nonComplianceEventListEn = [SELECT Id,EA_DateOfOutcome__c,Is_Eligible_For_EA_Appeal__c,EA_ViolationIssued__c FROM NonComplianceEvent__c WHERE EA_Case__c =:caseId AND EA_AppealStatus__c = 'Appeal Not Submitted'  WITH SECURITY_ENFORCED LIMIT 50000];
        Map<Id,String> violationMap = new Map<Id,String>();
        for(NonComplianceEvent__c nceEn : nonComplianceEventListEn){
            violationMap.put(nceEn.Id, nceEn.EA_ViolationIssued__c);
        }
        List<NonComplianceEvent__c> nonComplianceEventList = [SELECT Id,EA_DateOfOutcome__c,Is_Eligible_For_EA_Appeal__c,toLabel(EA_ViolationIssued__c) FROM NonComplianceEvent__c WHERE EA_Case__c =:caseId AND EA_AppealStatus__c = 'Appeal Not Submitted'  WITH SECURITY_ENFORCED LIMIT 50000];
        for(NonComplianceEvent__c nce : nonComplianceEventList){
            Map<String, Object> optionNCE = new Map<String, Object>();
            if(nce.Is_Eligible_For_EA_Appeal__c == true && existingAppealCaseMap.get(System.Label.EA_Non_Compliance_Appeal_Type + ' ' + nce.EA_ViolationIssued__c + ' - '+ nce.EA_DateOfOutcome__c.format()) == NULL && existingAppealCaseMap.get(System.Label.EA_Non_Compliance_Appeal_Type_En + ' ' + violationMap.get(nce.Id) + ' - '+ nce.EA_DateOfOutcome__c.format()) == NULL){  //DHC-5197 added additional check to avaoid duplicate appeals for specified appeal reason
                optionNCE.put('name', '6. ' + nce.Id +'# ' + System.Label.EA_Non_Compliance_Appeal_Type_En + ' ' + violationMap.get(nce.Id) + ' - '+ nce.EA_DateOfOutcome__c.format());
                optionNCE.put('value',System.Label.EA_Non_Compliance_Appeal_Type + ' ' + nce.EA_ViolationIssued__c + ' - '+ nce.EA_DateOfOutcome__c.format());
                optionList.add(optionNCE);
            }
        }
        outMap.put('options', optionList);
        outMap.put('ApplicableAppealEventSize',optionList.size());
        return optionList;
        } catch (Exception e) {
            return new List<Map<String, Object>>();
        }
    }
    //DHC-3564 changes ends
    //
     public static void searchEACase(Map<String, Object> inputMap, Map<String, Object> outPutMap,Map<String,Object> options){
        String caseNumber = String.valueOf(options.get('EnterHHHCaseNumber'));
        String assessmentCaseId = String.valueOf(options.get('assessmentCase'));
        String assessmentId = String.valueOf(options.get('assessmentId'));
        Map<String, Object> Params = new Map<String, Object>();
        
        if(string.isNotBlank(caseNumber) || string.isNotBlank(assessmentCaseId)){
            Params.put('eaCaseNumber',caseNumber); 
            Params.put('assessmentCaseId',assessmentCaseId); 
            Params.put('assessmentId',assessmentId);
            
            Flow.Interview.getEACaseDetails getEACaseDetails = new Flow.Interview.getEACaseDetails(Params);
            getEACaseDetails.start();
            case cs = (case)getEACaseDetails.eACase;
            case homeBaseCaseExists = (case)getEACaseDetails.homeBaseCaseExists;
            Assessment assess = (Assessment) getEACaseDetails.assessmentRec;
           
            contact eaCon = (contact)getEACaseDetails.eaHHH;
            if(cs ==NULL){
                outPutMap.put('EACaseFound', false );
            }
            else if(string.isNotBlank(cs.id) ){
                outPutMap.put('homeBaseCaseExists',homeBaseCaseExists != NULL ? true : false);
                outPutMap.put('eaCaseNumber',cs.caseNumber);
                 outPutMap.put('eaCaseNumberVal',cs.caseNumber);
                if(cs.EA_ShelterAddress__Street__s != NULL){
                    outPutMap.put('completeAddress',cs.EA_ShelterAddress__Street__s + ' ' +cs.EA_ShelterAddress__City__s + ' '+ cs.EA_ShelterAddress__StateCode__s + ' '+cs.EA_ShelterAddress__PostalCode__s);
                    outPutMap.put('shelterStreet',cs.EA_ShelterAddress__Street__s);
                    outPutMap.put('shelterCity',cs.EA_ShelterAddress__City__s);
                    outPutMap.put('shelterState',cs.EA_ShelterAddress__StateCode__s);
                    outPutMap.put('shelterPostalCode',cs.EA_ShelterAddress__PostalCode__s);  
                    outPutMap.put('shelterUnitNumber',cs.EA_UnitRoomNumber__c);
                }           
                outPutMap.put('noOfFamilyMembers',string.valueOf(cs.EA_Household_Composition__c) >'7' ? '8+': string.valueOf(cs.EA_Household_Composition__c));
                outPutMap.put('EACaseFound', true );
                outPutMap.put('EACaseStatus', cs.Status);
                outPutMap.put('EACaseSubStatus', cs.EA_Case_Sub_Status__c);
                outPutMap.put('validEACase', (((cs.Status =='Family Placed' || cs.Status =='Waitlist' || cs.Status =='Placement Offered') && cs.EA_Case_Sub_Status__c =='Eligible') || cs.Is_Shell_Case__c ) ? true : false);
                outPutMap.put('EAHCStampedName', cs.EA_HC_Name__c);
                outPutMap.put('isShellCase',cs.Is_Shell_Case__c);
                outPutMap.put('ShelterType', cs.EA_ShelterType__c );
                outPutMap.put('NFL9ASent',  cs.EA_Eligible_Date_Notification__c != null && cs.EA_Presumptive_Date_Notification__c != null ? 
           									(cs.EA_Eligible_Date_Notification__c < cs.EA_Presumptive_Date_Notification__c ? cs.EA_Eligible_Date_Notification__c : cs.EA_Presumptive_Date_Notification__c) :
           									(cs.EA_Eligible_Date_Notification__c != null ? cs.EA_Eligible_Date_Notification__c : cs.EA_Presumptive_Date_Notification__c) );
            }

            if(eaCon != NULL){
                outPutMap.put('hohID',eaCon.id);
                if(cs.EA_ShelterAddress__Street__s == NULL && cs.EA_ApplicantCurrentAddress__c != NULL){
                    outPutMap.put('completeAddress',eaCon.OtherStreet + ' ' +eaCon.OtherCity + ' '+ eaCon.OtherState + ' '+eaCon.OtherPostalCode);
                    outPutMap.put('shelterStreet',eaCon.OtherStreet);
                    outPutMap.put('shelterCity',eaCon.OtherCity);
                    outPutMap.put('shelterState',eaCon.OtherState);
                    outPutMap.put('shelterPostalCode',eaCon.OtherPostalCode); 
                    outPutMap.put('shelterUnitNumber',eaCon.Apartment_Number__c);
                }
                outPutMap.put('hohName',eaCon.Name );
                outPutMap.put('hohFName',eaCon.FirstName );
                outPutMap.put('hohLName',eaCon.LastName );
                outPutMap.put('hohDOB',eaCon.Birthdate );
                outPutMap.put('hohGender',eaCon.Contact_Gender__c);
                outPutMap.put('hohSSN',eaCon.SSN__c );
                outPutMap.put('hohNoSSN',eaCon.Do_Not_Have_SSN__c );
                outPutMap.put('hohPhone',eaCon.Phone );
                outPutMap.put('hohPhoneType',eaCon.Phone_Type__c );
                outPutMap.put('hohEmail',eaCon.Email );
                outPutMap.put('hohPrefMethodOfCon',eaCon.Prefered_Method_of_Contact__c );
				outPutMap.put('hohPrefLanguage',eaCon.Preferred_Language__c =='pt_BR' ? NULL :eaCon.Preferred_Language__c );
                outPutMap.put('hohConsent',eaCon.Consent_to_receiving_text_messages__c );
            }
            if(assess != NULL){
                outPutMap.put('assessmentEligibility',assess.EA_Is_applicant_accepting_diversion__c == 'Yes' && assess.Diversion_Stages__c <> 'Part 1' && assess.Type == 'Diversion' && (cs != NULL && String.isNotBlank(cs.EA_Case_Sub_Status__c) && cs.EA_Case_Sub_Status__c =='Eligible') ? true : false );
            }
        }        
    }
    
    public static void linkEACaseToHomeBaseCase(Map<String, Object> inputMap, Map<String, Object> outPutMap,Map<String,Object> options){
        String eACaseNumber = String.valueOf(options.get('eaCaseNumber'));
         String eAHOH = String.valueOf(options.get('eAHOH'));
        String homeBaseCaseId = String.valueOf(options.get('homeBaseCaseId'));
        String loggedInUserId = String.valueOf(options.get('loggedInUserId'));
        String UserAccountId = String.valueOf(options.get('UserAccountId'));
        Map<String, Object> Params = new Map<String, Object>();
        Params.put('eACaseNumber',eACaseNumber);
        Params.put('eAHOH',eAHOH);
        Params.put('homeBaseCaseId',homeBaseCaseId);
        Params.Put('loggedInUserId',loggedInUserId);
        Params.Put('LLAccountId',UserAccountId);
            Flow.Interview.linkEACaseToHomeBase linkEACaseToHomeBasecs = new Flow.Interview.linkEACaseToHomeBase(Params);
            linkEACaseToHomeBasecs.start();
        
 
    }
    
    public static void createPortalUser(Map<String, Object> inputMap, Map<String, Object> outPutMap,Map<String,Object> options){
        String conLName = String.valueOf(options.get('conLName'));
        String caseId = String.valueOf(options.get('caseFromCF'));
        String conFName = String.valueOf(options.get('conFName'));
        String userTypeVa = String.valueOf(options.get('userTypeVal'));
        String familyMemberAccID = String.valueOf(options.get('familyMemberAccVal')); 
       
        String conIdVal = String.valueOf(options.get('conIdVal'));
        String emailAddress = String.valueOf(options.get('emailAddress'));
        Case_Family__c cfr =[select id,name,contact__c,Case__c,EA_Contact_HOH_ChangedDate_Exists__c from Case_Family__c where Case__c =:caseId AND EA_Contact_HOH_ChangedDate_Exists__c =true and Contact__C =:conIdVal WITH SECURITY_ENFORCED  LIMIT 1 ];
        Boolean validContact=  ( cfr != NULL);
        string result= NULL;
        if(validContact){
            result= ERAPLoginController.createUserforFamilyMember(conFName,conLName,conIdVal,emailAddress, userTypeVa,caseId,familyMemberAccID); 
        }
        if(result == 'User Created'){
            outPutMap.put('DuplicateUser',false);
            OrgWideEmailAddress oweaList = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress WITH SECURITY_ENFORCED LIMIT 1]; // added WITH SECURITY_ENFORCED as part of Apex-CRUD Violations fix
            EmailTemplate et = [SELECT Id,subject FROM EmailTemplate WHERE DeveloperName ='EA_HOH_Change_Assignment_Notice' WITH SECURITY_ENFORCED];// added WITH SECURITY_ENFORCED as part of Apex-CRUD Violations fix
            List<Messaging.SingleEmailMessage> emailsWithToAddresses = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setTemplateId(et.Id);
            email.setToAddresses(new String[] { emailAddress });
            email.setSaveAsActivity(false);
            email.setWhatId(caseId);
            email.setTargetObjectId(conIdVal);
            email.setOrgWideEmailAddressId(oweaList.Id);
            emailsWithToAddresses.add(email);
            
            
            if (!emailsWithToAddresses.isEmpty()) {
                Messaging.sendEmail(emailsWithToAddresses);
            }
        }
        else{
            outPutMap.put('DuplicateUser',result.contains('DUPLICATE_USERNAME') ? true : false);
            
        }
    }
    
    // method to display button for HOH change ownership
    public static void displayAcceptOwnerShip(Map<String, Object> inputMap, Map<String, Object> outPutMap,Map<String,Object> options){
        string loggedinUser = String.valueOf(inputMap.get('userId'));
        User userRec = [SELECT Id,contactID,contact.EA_HOH_Changed_Date__c,contact.EA_HOHOwnershipAccepted__c,contact.EA_Encrypted_Change_HOH_Code__c FROM User WHERE Id =:loggedinUser WITH SECURITY_ENFORCED LIMIT 1];
        Datetime hohDate = userRec.contact.EA_HOH_Changed_Date__c; 
		Datetime todayDate = system.Now();
        Long differenceInMillis = todayDate.getTime() - hohDate.getTime();
		Double differenceInDays = differenceInMillis / (1000 * 60 * 60 * 24);
        List<string> encryptedString = (userRec.contact.EA_Encrypted_Change_HOH_Code__c).split('-');
        string conID = encryptedString[1];
        outPutMap.put('diaplayAcceptButton', Math.abs(differenceInDays) <= 14 && (conID == userRec.contactID) && !userRec.contact.EA_HOHOwnershipAccepted__c ? true : false);
        outPutMap.put('loggedInContactId', userRec.contactId);
    }
    
    //method to clone existing case for New HOH functionality
    public static void cloneCase(Map<String, Object> inputMap, Map<String, Object> outPutMap,Map<String,Object> options){
        string loggedinCon = String.valueOf(options.get('loggedInContactId'));
        Contact con = [select id,firstname,EA_ETO_SubjectID__c,EA_HOHOwnershipAccepted__c,lastname,birthdate,EA_Encrypted_Change_HOH_Code__c,AccountId,EA_OldCaseSubStatus__c from contact where id =:loggedinCon WITH SECURITY_ENFORCED Limit 1];
        List<string> encryptedString = (con.EA_Encrypted_Change_HOH_Code__c).split('-');
        string caseIdValue = encryptedString[2]; 
        Map<String, Object> Params = new Map<String, Object>();
        Params.put('portalContactId',con.Id);
        Params.put('oldCaseId',caseIdValue);
        Params.put('oldCaseSubStatus',con.EA_OldCaseSubStatus__c);
        Params.put('portalAccount',con.AccountId);
        Params.put('ETOSubjectId',con.EA_ETO_SubjectID__c);
        case cs =Null;
        if(!con.EA_HOHOwnershipAccepted__c){
             Flow.Interview.EA_CloneOldCaseAndCaseFamily cloneCase = new Flow.Interview.EA_CloneOldCaseAndCaseFamily(Params);
        	 cloneCase.start();
             cs = (case)cloneCase.clonedCase;
        }
        if(cs != NULL &&  Schema.sObjectType.Contact.isUpdateable()){
            case clonedcs =[select id,casenumber from case where id =:cs.id With Security_Enforced LIMIT 1 ];
            outPutMap.put('createdCaseNumber',clonedcs.casenumber);
            outPutMap.put('createdCaseId',clonedcs.Id);
            
            contact contactrec = new contact();
            contactrec.id = con.id;
            contactrec.EA_HOHOwnershipAccepted__c =true;
            update contactrec;
        }
    }
    
    // DHC-4951 Changes - Enhanced for Help with Form functionality
    // Method to create task for ADA Accommodation request OR Help with Form
    public static void createTaskForADAAccomodation(Map<String, Object> inputMap, Map<String, Object> outMap, Map<String, Object> options) {
        String caseId = String.valueOf(options.get('CaseIdForComplaint'));
        String needHelpCompletingForm = String.valueOf(options.get('NeedHelpComeletingForm'));
        String hohName = String.valueOf(options.get('HOHName'));
        
        if (String.isNotBlank(caseId)) {
            try {
                // Call the enhanced ADA accommodation flow with new parameters
                Map<String, Object> Params = new Map<String, Object>();
                Params.put('CaseId', caseId);
                Params.put('NeedHelpCompletingForm', needHelpCompletingForm);
                Params.put('HOHName', hohName);
                
                // Set appropriate due date based on task type
                if ('Yes'.equals(needHelpCompletingForm)) {
                    Params.put('DueDate', Date.today().addDays(3)); // Help task: Today + 3 days
                } else {
                    Params.put('DueDate', Date.today().addDays(7)); // ADA task: Today + 7 days
                }
                
                Flow.Interview.EA_Create_ADA_Accommodation_Task adaTaskFlow = new Flow.Interview.EA_Create_ADA_Accommodation_Task(Params);
                adaTaskFlow.start();
                
                outMap.put('success', true);
                if ('Yes'.equals(needHelpCompletingForm)) {
                    outMap.put('message', 'Help task created successfully for form completion assistance');
                } else {
                    outMap.put('message', 'Task created successfully for ADA Accommodation request');
                }
                
            } catch (Exception e) {
                outMap.put('success', false);
                outMap.put('message', 'Error creating task: ' + e.getMessage());
            }
        } else {
            outMap.put('success', false);
            outMap.put('message', 'CaseIdForComplaint parameter is required');
        }
    }
    // DHC-4951 End
    
    /** DHC-5045 Method to delete existing documents by invoking EA_Delete_Content_Documents flow
     * @param inputMap - Input map from omniscript
     * @param outMap - Output map to return results to omniscript
     * @param options - Contains CaseId and DocumentTitle parameters
     */
    public static void deleteExistingDocuments(Map<String, Object> inputMap, Map<String, Object> outMap, Map<String, Object> options) {
        String caseId = String.valueOf(options.get('CaseId'));
        String documentTitle = String.valueOf(options.get('DocumentTitle'));
        
        if (String.isNotBlank(caseId) && String.isNotBlank(documentTitle)) {
            try {
                // Pass CaseId and DocumentTitle to EA_Delete_Content_Documents flow
                Map<String, Object> flowParams = new Map<String, Object>();
                flowParams.put('CaseId', caseId);
                flowParams.put('DocumentTitle', documentTitle);
                
                Flow.Interview.EA_Delete_Content_Documents deleteFlow = 
                    new Flow.Interview.EA_Delete_Content_Documents(flowParams);
                deleteFlow.start();
                
                // Get results from flow
                Boolean isSuccess = (Boolean) deleteFlow.getVariableValue('isSuccess');
                String errorMessage = (String) deleteFlow.getVariableValue('errorMessage');
                
                outMap.put('deleteSuccess', isSuccess);
                outMap.put('message', isSuccess ? 'Documents processed successfully' : errorMessage);
                
            } catch (Exception e) {
                outMap.put('deleteSuccess', false);
                outMap.put('message', 'Error invoking flow: ' + e.getMessage());
            }
        } else {
            outMap.put('deleteSuccess', false);
            outMap.put('message', 'Both CaseId and DocumentTitle are required');
        }
    }
// DHC-5045 End

    //DHC-5197 method to check existing RA Appeal is present on case or not
    public void fetchExistingRAAppeal(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options)
    {
          String caseId = String.valueOf(inputMap.get('ParentCaseId'));
          if (String.isNotBlank(caseId)) {
                // Pass CaseId directly to EA_Get_Appeal_Cases flow
                Map<String, Object> flowParams = new Map<String, Object>();
                flowParams.put('ParentCaseId', caseId);
                flowParams.put('RAAppealCheck', true);
                
                Flow.Interview.EA_Get_Appeal_Cases getRecords = 
                    new Flow.Interview.EA_Get_Appeal_Cases(flowParams);
                getRecords.start();
                
                // Get results from flow
                String appealCaseId  = (String)getRecords.getVariableValue('appealCaseId');
                outMap.put('RAAppealCaseId',appealCaseId);
        }
    }
    
     @AuraEnabled
    public static void createRecord (ContentNote nt, id PrentId){
        try{
            if(nt != null){
                insert nt;
                ContentDocument cd=[select id from ContentDocument where id=:nt.Id WITH SECURITY_ENFORCED];
                ContentDocumentLink cdl=new ContentDocumentLink();
                cdl.ContentDocumentId=cd.id;
                cdl.LinkedEntityId=PrentId;
                cdl.ShareType='V';
                cdl.Visibility='AllUsers';
                if(Schema.sObjectType.ContentDocumentLink.isCreateable()){
                  insert cdl;
                }else{
                CreateLogMessage.logMessageRecord('EA_FetchUserDetails', 'createRecord', 
                'Access denied for ContentDocumentLink', 'Access');
               }
                
            }
        } catch (Exception ex){
             CreateLogMessage.logMessageRecord('EA_FetchUserDetails', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
        }
    }
     public List<Map<String, Object>> fetchHomeBaseCase(Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options){
        
         List<string> LandlordCases = new List<string> ();
         string loggedInUserId = UserInfo.getUserId();

          Map<String, Object> flowParams = new Map<String, Object>();
                flowParams.put('TriggerSource', 'LandlordCaseWithHomeBase');
         		flowParams.put('loggedInUserId', loggedInUserId);
                Flow.Interview.EA_GenericAutoLaunchFlowWithSystemMode getRecords = 
                    new Flow.Interview.EA_GenericAutoLaunchFlowWithSystemMode(flowParams);
                getRecords.start();
         Boolean caseFound = false;
         // Get results from flow
          List<Case>   LLCaseRecList = (List<Case>) getRecords.getVariableValue('LLCaseFinal');
          List<Map<String, Object>> optionList = new List<Map<String, Object>>();
         Set<String> uniqueCaseNumbers = new Set<String>();
         
         // Fixed: Create new Map object for each case to avoid duplicate references
         for(case c : LLCaseRecList){
             if(c != null && String.isNotBlank(c.CaseNumber)) {
                 caseFound = true;
                 // Create unique identifier for duplicate checking
                 String uniqueValue = c.CaseNumber + ', ' + c.First_Name__c + ' ' + c.Last_Name__c;
                 String uniqueApiValue = c.CaseNumber;
                 // Only add if not already present (ensures uniqueness)
                 if(!uniqueCaseNumbers.contains(uniqueValue)) {
                     uniqueCaseNumbers.add(uniqueValue);
                     
                     // Create NEW Map object for each option (fixes duplicate reference issue)
                     Map<String, Object> option = new Map<String, Object>();
                     option.put('name', uniqueApiValue);  // API value
                     option.put('value', uniqueValue); // Actual value
                     optionList.add(option);
                 }
             }
         }   
            
        outMap.put('options', optionList);
        outMap.put('caseFound', caseFound); 
        return optionList;
     }

    /**
     * DHC-5224 - Invocable method to get EA Region and Shelter Region for custom object WhatIds
     * Called in Flow: EA Associate EARegion And ShelterRegion On Task
     * Handles: Case_Family__c and Inquiry_Intake__c only
     * Standard objects (Case, PublicComplaint) are handled directly in Flow
     */
    @InvocableMethod(label='Get EA Region From Custom Object WhatId' description='Returns EA Region and Shelter Region for Case_Family__c and Inquiry_Intake__c WhatIds')
    public static List<TaskRegionResult> getEARegionFromWhatId(List<TaskRegionRequest> requests) {
        List<TaskRegionResult> results = new List<TaskRegionResult>();
        if (requests.isEmpty()) return results;
        
        // Collect task IDs and query with What.Type
        Set<Id> taskIds = new Set<Id>();
        for (TaskRegionRequest req : requests) {
            if (String.isNotBlank(req.taskId)) taskIds.add(req.taskId);
        }

        
        // Query Tasks - WITH USER_MODE supports polymorphic fields
        Map<Id, Task> taskMap = new Map<Id, Task>([
            SELECT Id, WhatId, What.Type FROM Task WHERE Id IN :taskIds WITH USER_MODE
        ]);
        
        // Collect WhatIds by object type
        Set<Id> caseFamilyIds = new Set<Id>();
        Set<Id> inquiryIntakeIds = new Set<Id>();
        for (Task t : taskMap.values()) {
           
            if (t.What.Type == 'Case_Family__c') caseFamilyIds.add(t.WhatId);
            else if (t.What.Type == 'Inquiry_Intake__c') inquiryIntakeIds.add(t.WhatId);
        }
        
        // Build WhatId to CaseId map
        Map<Id, Id> whatIdToCaseId = new Map<Id, Id>();
        if (!caseFamilyIds.isEmpty()) {
            for (Case_Family__c cf : [SELECT Id, Case__c FROM Case_Family__c WHERE Id IN :caseFamilyIds AND Case__c != null WITH SECURITY_ENFORCED]) {
                whatIdToCaseId.put(cf.Id, cf.Case__c);
            }
        }
        if (!inquiryIntakeIds.isEmpty()) {
            for (Inquiry_Intake__c ii : [SELECT Id, HHH_Case__c FROM Inquiry_Intake__c WHERE Id IN :inquiryIntakeIds AND HHH_Case__c != null WITH SECURITY_ENFORCED]) {
                whatIdToCaseId.put(ii.Id, ii.HHH_Case__c);
            }
        }
        
        // Get Case details with Unit traversal
        Map<Id, Case> caseMap = new Map<Id, Case>();
        if (!whatIdToCaseId.isEmpty()) {
            caseMap = new Map<Id, Case>([
                SELECT Id, EA_Region__c, EA_Unit_Name__r.EA_Program_Name__r.Parent.EA_In_Shelter_Region__c 
                FROM Case WHERE Id IN :whatIdToCaseId.values() WITH SECURITY_ENFORCED
            ]);
        }
        
        // Build results
        for (TaskRegionRequest req : requests) {
            TaskRegionResult result = new TaskRegionResult();
            if (String.isNotBlank(req.taskId)) {
                Task t = taskMap.get(req.taskId);
                if (t != null && t.WhatId != null) {
                    Id caseId = whatIdToCaseId.get(t.WhatId);
                    if (caseId != null && caseMap.containsKey(caseId)) {
                        Case c = caseMap.get(caseId);
                        result.eaRegion = c.EA_Region__c;
                        result.shelterRegion = c.EA_Unit_Name__r?.EA_Program_Name__r?.Parent?.EA_In_Shelter_Region__c;
                    }
                }
            }
            results.add(result);
        }
        return results;
    }
    
    public class TaskRegionRequest {
        @InvocableVariable(label='Task Id' required=true)
        public String taskId;
    }
    
    public class TaskRegionResult {
        @InvocableVariable(label='EA Region')
        public String eaRegion;
        @InvocableVariable(label='Shelter Region')
        public String shelterRegion;
    }
    
   
    public void createTaskOnHomeBaseCase(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){
        String caseIdString = (String)options.get('LLCase');
        String paymentMethodId = (String)options.get('PMId');
        
        List<String> LLcaseNumbers = caseIdString != null ? caseIdString.split(';') : new List<String>();
        if(LLcaseNumbers.size()>0){
            Map<String, Object> flowParams = new Map<String, Object>();
            flowParams.put('TriggerSource', 'createTaskForHomeBase');
            flowParams.put('LandlordCases', LLcaseNumbers);
            flowParams.put('paymentMethod', paymentMethodId);
            Flow.Interview.EA_GenericAutoLaunchFlowWithSystemMode getRecords = new Flow.Interview.EA_GenericAutoLaunchFlowWithSystemMode(flowParams);
            getRecords.start();
        }
        
    }
    
    public List<Map<String, Object>> fetchMatchingPersonAccounts(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){ 
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        String conIdInput = (String)inputMap.get('contactId');
        String optionsToSelect = (String)inputMap.get('optionsToLinkPersonAccountDuplicate');
        String masterContactFromDuplicate = (String)inputMap.get('masterContactFromDuplicate'); 
        String conDuplicateType = (String)inputMap.get('conDuplicateType');
        String currentContactPA = (String)inputMap.get('currentContactPersonAccount');
        Boolean fetchedFromMasterPersonAccount = false;
        
        if(string.isNotBlank(conIdInput)){
            contact conlist = [SELECT Id, FirstName, LastName,Birth_Date__c,BirthDate, Name,SSN__c,Person_Account__r.Name, Person_Account__c, Contact_Match_Type__c, Master_Contact__c,
                               Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c, CreatedBy.User_Type__c  FROM Contact 
                               WHERE Id = :conIdInput With Security_Enforced LIMIT 1];
            
            List<Account> matchingAccounts = new List<Account> ();
            
            if(string.isNotBlank(masterContactFromDuplicate)  && string.IsNotBlank(conDuplicateType) && conDuplicateType == 'Duplicate'){
                List<contact> fetchMaster = [select id,Person_Account__c from contact where id = :masterContactFromDuplicate  With Security_Enforced LIMIT 1];
                
                if(string.ISNotBlank(fetchMaster[0].Person_Account__c)){
                    matchingAccounts = [select id,Name,Birth_Date__pc,EA_Account_Name__c,PersonEmail,SSN__pc from Account where id =:fetchMaster[0].Person_Account__c With Security_Enforced LIMIT 1];
                    fetchedFromMasterPersonAccount = true;
                }
            }
            if(!fetchedFromMasterPersonAccount){
                matchingAccounts = [select id,Name,Birth_Date__pc,EA_Account_Name__c,PersonEmail,SSN__pc from Account where 
                                (EA_Account_Name__c = :conlist.Name AND SSN__pc = :conlist.SSN__c) OR (EA_Account_Name__c = :conlist.Name AND Birth_Date__pc =:conlist.Birth_Date__c) With Security_Enforced LIMIT 49999]; 
            }

            
            Set<String> uniqueAccounts = new Set<String>();
            if(!matchingAccounts.isEmpty()){
                for (Account acc : matchingAccounts) {
                    Map<String, Object> r = new Map<String, Object>();
                    if(currentContactPA != NULL && acc.Id == currentContactPA){
                        continue;
                    }
                    String uniqueValue = acc.EA_Account_Name__c + ' - ' + acc.SSN__pc + ' - ' + acc.Birth_Date__pc;
                    String uniqueApiValue = acc.id;
                    
                    if(!uniqueAccounts.contains(uniqueApiValue)) {
                        uniqueAccounts.add(uniqueApiValue);
                        
                        // Create NEW Map object for each option (fixes duplicate reference issue)
                        Map<String, Object> option = new Map<String, Object>();
                        option.put('name', uniqueApiValue);  // API value
                        option.put('value', uniqueValue); // Actual value
                        optionList.add(option);
                    }
                }
            }
        }
        outMap.put('options', optionList);
        
        return optionList;
    }
    
    public static void fetchDuplicateContacts(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){ 
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        String conIdInput = (String)inputMap.get('contactId');
        String selectedContactId = (String)options.get('SelectMasterContact'); 
        String selectedPA = (String)options.get('ChooseExistingPersonAccount'); 
        String optionsToLinkPersonAccount = (String)options.get('optionsToLinkPersonAccount');
        String createNewPersonAccount = (String)options.get('createNewPersonAccount');
         Contact masterContact = null;
        
         List<Contact> updateContacts = new List<Contact>();
        if(string.isNotBlank(conIdInput)){
            Map<Id,contact> conlist = new Map<Id, Contact>( [SELECT Id, FirstName, LastName, Name, Person_Account__c,Person_Account__r.Name, Contact_Match_Type__c, Master_Contact__c,
                                                                   Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c, CreatedBy.User_Type__c,SSN__c,Birth_Date__c,
                                                                   (SELECT Id, CreatedDate FROM Users ORDER BY CreatedDate DESC LIMIT 1)
                                                                   FROM Contact WHERE Master_Contact__c  = :conIdInput AND Contact_Duplicate_Type__c = 'Duplicate' With Security_Enforced ]);
            if(string.IsNotBlank(optionsToLinkPersonAccount) && optionsToLinkPersonAccount == 'Attach to existing Person Account' &&string.IsNotBlank(selectedContactId)){
                contact updateSelectedConToMaster = new contact();
            	updateSelectedConToMaster.Id = selectedContactId;
                updateSelectedConToMaster.Contact_Duplicate_Type__c = 'Master';
                updateSelectedConToMaster.Master_Contact__c = NULL;
                updateContacts.add(updateSelectedConToMaster);
            }
            // if user have not selected the Master contact
            if(string.IsBlank(selectedContactId)){
                Set<Id> allContactIds = conlist.keySet();
                Map<Id, Boolean> contactToPortalMap = ERAPLoginController.queryPortalStatusForContacts(allContactIds);
                
                // run master determination rules 
                masterContact = ERAPLoginController.determineMasterContact(conlist.Values(), new Map<Id, Boolean>(), contactToPortalMap); 
               
                if(masterContact != NULL){
                    contact updateSelectedConToMaster = new contact();
                    updateSelectedConToMaster.Id = masterContact.Id;
                    updateSelectedConToMaster.Contact_Duplicate_Type__c = 'Master';
                    updateSelectedConToMaster.Master_Contact__c = NULL;
                    updateContacts.add(updateSelectedConToMaster);
                }
                
            }
            string newMasterConId = string.IsNotBlank(selectedContactId) ? selectedContactId : masterContact != NULL ? masterContact.Id : NULL ;
            
            
            Set<String> uniqueContacts = new Set<String>();
            for (contact con : conlist.Values()) {
                Map<String, Object> r = new Map<String, Object>();
                Boolean hasSSN = String.isNotBlank(con.SSN__c);
				Boolean hasBirthDate = (con.Birth_Date__c != null);
                String uniqueValue =con.Name + (hasSSN ? ' - ' + con.SSN__c : '') + (hasBirthDate ? ' - ' + con.Birth_Date__c : '')
    					+ ((hasSSN && hasBirthDate) ? '' : ' - ' + con.Contact_Duplicate_Type__c);
                //String uniqueValue = con.Name + ' - ' + con.SSN__c + ' - ' + con.Birth_Date__c;
                String uniqueApiValue = con.id;
                
                if(!uniqueContacts.contains(uniqueApiValue)) {
                    uniqueContacts.add(uniqueApiValue);
                    
                    // Create NEW Map object for each option (fixes duplicate reference issue)
                    Map<String, Object> option = new Map<String, Object>();
                    option.put('name', uniqueApiValue);  // API value
                    option.put('value', uniqueValue); // Actual value
                    optionList.add(option);
                }
                if(string.isNotBlank(newMasterConId) && con.id != newMasterConId) {
                    contact updateMasterConForDuplicates = new contact();
                    updateMasterConForDuplicates.id = con.id;
                    updateMasterConForDuplicates.Master_Contact__c =  newMasterConId ;
                    updateContacts.add(updateMasterConForDuplicates);
                }               
            }
            
            if(string.isNotBlank(selectedPA) && string.isNotBlank(newMasterConId)){
                processPA(selectedPA,conIdInput,updateContacts);
                outMap.put('navigateToPA',selectedPA);
            }
            
            //method call for creating new person account
            if((string.IsNotBlank(optionsToLinkPersonAccount) && optionsToLinkPersonAccount == 'Create a new Person Account') || (string.IsNotBlank(createNewPersonAccount) && createNewPersonAccount == 'Create a new Person Account')){
               string PAId = createNewPA(conlist.Values(),conIdInput);
                outMap.put('navigateToPA',PAId);
            }
        }
        
        outMap.put('options', optionList);
    }
    
    public static void processPA(string personAccountId,string contactId,List<contact> contactsToUpdate){
        Contact masterContact = null;
        contact updateContact = new contact();
        updateContact.id = contactId;
        updateContact.Person_Account__c = personAccountId;
        updateContact.Contact_Match_Type__c = 'Exact';
        contactsToUpdate.add(updateContact);
        
        update contactsToUpdate;
        
        Map<Id, Contact> matchingContacts = new Map<Id, Contact>( [SELECT Id, FirstName, LastName, Name, Person_Account__c,Person_Account__r.Name, Contact_Match_Type__c, Master_Contact__c,
                                                                   Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c, CreatedBy.User_Type__c,SSN__c,Birth_Date__c,
                                                                   (SELECT Id, CreatedDate FROM Users ORDER BY CreatedDate DESC LIMIT 1)
                                                                   FROM Contact 
                                                                   WHERE Person_Account__c =:personAccountId  WITH SECURITY_ENFORCED]);
        if(matchingContacts != NULL){
            // Query portal status upfront to avoid SOQL in loops
            Set<Id> allContactIds = matchingContacts.keySet();
            Map<Id, Boolean> contactToPortalMap = ERAPLoginController.queryPortalStatusForContacts(allContactIds);
            
            // Rerun master determination rules 
            masterContact = ERAPLoginController.determineMasterContact(matchingContacts.Values(), new Map<Id, Boolean>(), contactToPortalMap); 
        }
        //get existing Master contact from Person Account
        List<contact> masterConFromPA = [select id,Contact_Duplicate_Type__c from contact where Id in :matchingContacts.Values() AND Contact_Duplicate_Type__c = 'Master' AND Id !=:masterContact.Id WITH SECURITY_ENFORCED LIMIT 1];
        set<id> PAid = new set<id> ();
        Set<Id> priorMasterIds = new Set<Id>();
        Map<Id, Contact> updatesById = new Map<Id, Contact>();
        Set<Id> paContactIds = new Set<Id>();
        if(masterContact != NULL && !masterConFromPA.isEmpty() && (masterConFromPA[0].id != masterContact.id)){
            for (Contact con : matchingContacts.Values()) {
                Boolean isMaster = (con.Id == masterContact.Id);
                paContactIds.add(con.Id);
                // capture any prior master(s) on this PA (e.g., Contact A)
                if (!isMaster && con.Contact_Duplicate_Type__c == 'Master') {
                    priorMasterIds.add(con.Id);
                }
                
                String newMatchType = con.Contact_Match_Type__c;
                if (con.Id == contactId) {
                    newMatchType = 'Exact';
                } else if (newMatchType == 'Unique') {
                    newMatchType = 'Exact';
                }
                updatesById.put(con.Id, new Contact(
                    Id = con.Id,
                    Contact_Match_Type__c = newMatchType,
                    Contact_Duplicate_Type__c = (isMaster ? 'Master' : 'Duplicate'),
                    Master_Contact__c = (isMaster ? null : masterContact.Id)
                ));
            }
            
        }
        //  Update "downstream" duplicates that still point to old master(s)
        // Example: Contact B has Master_Contact__c = Contact A, but A is no longer master.
        if (!priorMasterIds.isEmpty()) {
            for (Contact d : [ SELECT Id, Master_Contact__c, Contact_Duplicate_Type__c FROM Contact 
                              WHERE Master_Contact__c IN :priorMasterIds AND Id NOT IN :paContactIds AND Id != :masterContact.Id WITH SECURITY_ENFORCED ]) {
                                  updatesById.put(d.Id, new Contact(
                                      Id = d.Id,
                                      Master_Contact__c = masterContact.Id,
                                      Contact_Duplicate_Type__c = 'Duplicate'
                                  ));
                              }
        }
        if(masterContact != NULL){
            Account acc = new Account();
            acc.id =personAccountId ;
            acc.Master_Contact__pc= masterContact.id;
            update acc;
        }
        
        if(!updatesById.isEmpty()){
           update updatesById.values();
        }
    }
    
    public static string createNewPA(List<Contact> dupConList,string masterConId){
        List<Account> accountsToCreate = new List<Account> ();
        contact masterContact = [SELECT Id, FirstName, LastName, Name, Person_Account__c,Person_Account__r.Name, Contact_Match_Type__c, Master_Contact__c,
                                 Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c, CreatedBy.User_Type__c,SSN__c,Birth_Date__c from Contact where id=:masterConId WITH SECURITY_ENFORCED LIMIT 1];
        
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person').getRecordTypeId();
        string updateContactDupType = masterContact.Contact_Duplicate_Type__c == 'Duplicate' ? 'Master' : 'Duplicate';
        if (masterContact != null && String.isNotBlank(masterContact.FirstName) && String.isNotBlank(masterContact.LastName) && 
            String.isBlank(masterContact.Person_Account__c)) {
                Account account = new Account();
                account.FirstName = masterContact.FirstName;
                account.LastName =  masterContact.LastName; 
                account.RecordTypeId = recordTypeId;
                account.Master_Contact__pc = masterContact.Id;
                account.OwnerId = System.Label.AdminIdTaskcreation;
                accountsToCreate.add(account);
            }
        
         Database.SaveResult[] saveResults = Database.insert(accountsToCreate, false);
        List<Contact> contactsToUpdate = new List<Contact>();
        string createdPAId = Null;
        
        // Check if saveResults is not empty before accessing first element
        if (!saveResults.isEmpty()) {
            Database.SaveResult sr = saveResults[0];
            if (sr.isSuccess()) {
               
                if (masterContact != null) {
                    createdPAId = sr.getId();
                    // Create new Contact instance to avoid read-only error
                    Contact contactToUpdate = new Contact(
                        Id = masterContact.Id,
                        Contact_Match_Type__c = 'Exact',
                        Person_Account__c = sr.getId()
                        
                    );
                    contactsToUpdate.add(contactToUpdate);
                }
            } else {
                ERAPLoginController.logAccountCreationErrors(sr.getErrors());
            }
        }
        if(string.isNotBlank(createdPAId) && !dupConList.isEmpty()){
            for(contact duplicates :dupConList){
                contact c = new contact();
                c.id = duplicates.id;
                c.Contact_Match_Type__c = 'Exact';
                c.Contact_Duplicate_Type__c = duplicates.Id != masterConId ? 'Duplicate' : duplicates.Contact_Duplicate_Type__c;
                c.Person_Account__c = createdPAId;
                c.Master_Contact__c = masterConId;
                contactsToUpdate.add(c);
            }
        } 
        
        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate ;
        }
        return createdPAId;
    }
    
    public static void processPAForFuzzyDuplicates(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){ 
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        String conIdInput = (String)inputMap.get('contactId'); 
        Boolean accountFoundStatus = (Boolean)options.get('accountFoundStatus'); 
        Boolean selectedCreatePA = (Boolean)options.get('selectedCreatePA'); 
        String selectedMasterContact = (String)options.get('selectedMasterContact'); 
        String selectedPA = (String)options.get('selectedPA');
        Boolean attachToExistingAcount = (Boolean)options.get('attachToExistingAcount');
        String masterContactFromDuplicate = (String)inputMap.get('masterContactFromDuplicate');
        List<Contact> contactsToUpdate = new List<Contact> ();
        // When there is a Person Account on Master Contact (Duplicate -- Fuzzy)
        if(accountFoundStatus && selectedCreatePA && String.isNotBlank(conIdInput)){
            	contact updateSelectedConToMaster = new contact();
            	updateSelectedConToMaster.Id = conIdInput;
                updateSelectedConToMaster.Contact_Duplicate_Type__c = 'Master';
                updateSelectedConToMaster.Master_Contact__c = NULL;
                contactsToUpdate.add(updateSelectedConToMaster);
            if(!contactsToUpdate.isEmpty()){
                update contactsToUpdate;
            }
            string PAId =createNewPA(new List<Contact>(),conIdInput);
            
            outMap.put('navigateToPA',PAId);
        }
        
        // When there is NO Person Account on Master Contact (Duplicate -- Fuzzy)
        if(string.IsNotBlank(selectedMasterContact) && string.IsNotBlank(masterContactFromDuplicate) && !accountFoundStatus && selectedCreatePA && String.isNotBlank(conIdInput)){
            List<contact> duplicateContacts = [SELECT Id, FirstName, LastName, Name, Person_Account__c, Contact_Match_Type__c, Master_Contact__c,
                                 				Contact_Duplicate_Type__c from Contact where (Master_Contact__c=:masterContactFromDuplicate 
                                           		AND Contact_Duplicate_Type__c = 'Duplicate' AND ID != :selectedMasterContact) OR ( Id =:masterContactFromDuplicate ) WITH SECURITY_ENFORCED LIMIT 49999];
            	contact updateSelectedConToMaster = new contact();
            	updateSelectedConToMaster.Id = selectedMasterContact;
                updateSelectedConToMaster.Contact_Duplicate_Type__c = 'Master';
                updateSelectedConToMaster.Master_Contact__c = NULL;
                contactsToUpdate.add(updateSelectedConToMaster);
             if(!contactsToUpdate.isEmpty()){
                update contactsToUpdate;
            }
            string PersonAccID =createNewPA(duplicateContacts,selectedMasterContact);
           
            outMap.put('navigateToPA',PersonAccID);
        }
        
        //Logic to process when user selected Attach to existing Person Account (Fuzzy - Duplicate)
        if(attachToExistingAcount && string.isNotBlank(selectedPA)){
            processPA(selectedPA,conIdInput,new List<Contact> ());
            outMap.put('navigateToPA',selectedPA);
        }
        
    }
    
    public static void fetchDuplicateCons(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){ 
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        String conIdInput = (String)inputMap.get('contactId'); 
        String masterContactFromDuplicate = (String)inputMap.get('masterContactFromDuplicate');
         List<Contact> duplicateContacts = new List<Contact> ();
        //process below logic only to fetch dynamic picklist values
        if(string.IsNotBlank(masterContactFromDuplicate)){
             duplicateContacts = [SELECT Id, FirstName, LastName, Name, Person_Account__c,Person_Account__r.Name, Contact_Match_Type__c, Master_Contact__c,
                                 Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c, CreatedBy.User_Type__c,SSN__c,Birth_Date__c from Contact 
                                  where (Master_Contact__c=:masterContactFromDuplicate  AND Contact_Duplicate_Type__c = 'Duplicate') OR ID =:masterContactFromDuplicate WITH SECURITY_ENFORCED LIMIT 49999];
        }
        
        if(!duplicateContacts.isEmpty()){
            Set<String> uniqueContacts = new Set<String>();
            for (contact con : duplicateContacts) {
                Map<String, Object> r = new Map<String, Object>();
                Boolean hasSSN = String.isNotBlank(con.SSN__c);
				Boolean hasBirthDate = (con.Birth_Date__c != null);
                String uniqueValue =con.Name + (hasSSN ? ' - ' + con.SSN__c : '') + (hasBirthDate ? ' - ' + con.Birth_Date__c : '')
    					+ ((hasSSN && hasBirthDate) ? '' : ' - ' + con.Contact_Duplicate_Type__c);
                
               // String uniqueValue = con.Name + ' - ' + con.SSN__c + ' - ' + con.Birth_Date__c;
                String uniqueApiValue = con.id;
                
                if(!uniqueContacts.contains(uniqueApiValue)) {
                    uniqueContacts.add(uniqueApiValue);
                    
                    // Create NEW Map object for each option (fixes duplicate reference issue)
                    Map<String, Object> option = new Map<String, Object>();
                    option.put('name', uniqueApiValue);  // API value
                    option.put('value', uniqueValue); // Actual value
                    optionList.add(option);
                }
            }
        }
        outMap.put('options', optionList);
    }
}