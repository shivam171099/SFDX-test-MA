/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME             :   EA_createAssesmentRecords 
* @DESCRIPTION      :   This class create assessment records corressponding to each person disability related to each contact within an application. 
                        We can create assessment in two ways. One is on case status chnage to EA Contact List(Waitlist) and second is from track status page using one button "Add Reasonable Accomodation"
* @AUTHOR           :   Anshul Goel
* @DATE             :   09/12/2024(DD/MM/YYYY)
* MODIFICATION LOG:
* DEVELOPER                  DATE                        DESCRIPTION
* Anshul Goel                24/09/2025                  ADA Change remove duplicate assessment creation(DHC-4877)
* Anshul Goel                25/09/2025                  Modified to use junction object EA_Disability_Assessment_Relationship__c instead of direct disability linking
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
--------------
/* This class create assessment records corressponding to each person disability related to each contact within an application. 
We can create assessment in two ways. One is on case status chnage to EA Contact List(Waitlist) and second is from track status page using one button "Add Reasonable Accomodation"
*/
global without sharing  class EA_createAssesmentRecords implements OmniStudio.VlocityOpenInterface {
    /*This is an controller method which calls the helper method with required parameters*/
    global Boolean invokeMethod(String methodName, Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options) {
        Boolean result = true;
        try {
            if ('createAssessments'.equalsIgnoreCase(methodName)) {
              createAssessments(inputMap,outMap,options);
            } else if ('FilterReasonableAccomodations'.equalsIgnoreCase(methodName)) {
              filterReasonableAccomodations(inputMap,outMap,options);
            } {
                result = false;
            }
        } catch (Exception e) {
            /*Replaced system.debug with error logging- Added as part of review now fix:Sunitha*/
            CreateLogMessage.logMessageRecord('invokeMethod', 'EA_createAssesmentRecords', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            result = false;
        }
        return result;
    }
    // This method filters the duplicate assessment records from track status page and returns a boolean value if user tries to create a duplicate disability record
    // Updated method name as part of Review Now rule: 'Method names should comply with a naming convention.'
    public boolean filterReasonableAccomodations(Map <String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options){
        List<Object> objList = new List<Object>();
        Integer DisabilityRecordsCount = (Integer)options.get('ReasonableAccommodationRequestListSize');
        If(DisabilityRecordsCount > 1){
            objList = (List<Object>)options.get('DisabilityRecord');
        }Else If(DisabilityRecordsCount == 1){
            objList.add((Object)options.get('DisabilityRecord'));
        }
        String SelectedMember = (String)options.get('SelectedMember');
        String SelectedDisability = (String)options.get('SelectedDisability');
        Map<String,List<String>> ContactIdVsAccomodationReason = new Map<String,List<String>>();
        Boolean DisabilityAlreadyExixtsForMember = False;
        If(objList.Size() > 0){
            for(Object ob: objList){
                Map<String, Object> jsonMap = (Map<String, Object>)ob;
                If(ContactIdVsAccomodationReason.containsKey(String.ValueOf(jsonMap.get('EA_HouseholdMember')))){
                    ContactIdVsAccomodationReason.get(String.ValueOf(jsonMap.get('EA_HouseholdMember'))).add(String.ValueOf(jsonMap.get('EA_ReasonForNewAccomodation')));
                }Else{
                    ContactIdVsAccomodationReason.put(String.ValueOf(jsonMap.get('EA_HouseholdMember')),new List<String>());
                    ContactIdVsAccomodationReason.get(String.ValueOf(jsonMap.get('EA_HouseholdMember'))).add(String.ValueOf(jsonMap.get('EA_ReasonForNewAccomodation')));
                }
            }
            Map<String,List<String>> ContactIdVsListAccomodationSelected = new Map<String,List<String>>();
            for(String ContactId : ContactIdVsAccomodationReason.keySet()){
                List<String> selectedAccomodationList = new List<String>();
                for(String Value:ContactIdVsAccomodationReason.get(ContactId)){
                    List<String> ValueList = Value.split(';');
                    selectedAccomodationList.addAll(ValueList);
                    ContactIdVsListAccomodationSelected.put(ContactId,selectedAccomodationList);
                }
            }
            for(string contactId: ContactIdVsListAccomodationSelected.keySet()){
                if(SelectedMember == contactId){
                    List<String> selectedValues = SelectedDisability.split(';');
                    for(String value: selectedValues){
                        if(ContactIdVsListAccomodationSelected.get(contactId).contains(value)){
                            DisabilityAlreadyExixtsForMember = true;
                        }
                    }
                }
            }
        }
        outMap.put('DisabilityAlreadyExixtsForMember',DisabilityAlreadyExixtsForMember);
        return DisabilityAlreadyExixtsForMember;
    }
    
    //This method create assessment records corressponding to each person disability related to each contact within an application.
    public void createAssessments(Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options){
          String DisabilityId = (string)options.get('DisabilityRecord');
                Id recordtypeId = [SELECT Id From recordType Where DeveloperName = 'EA_ReasonableAccommodationAssessment' WITH SECURITY_ENFORCED LIMIT 1].Id;
                PersonDisability__c PD = [Select Id,
                                          Case__r.ETO_Case_Number__c,
                                          Name,
                                          Case__r.Renters_Contact__r.FirstName,
                                          Case__r.EA_PlacementArrivalDueDateandTime__c,
                                          Case__r.EA_ShelterAddressField__c,
                                          Case__r.EA_Program__r.Name, // updated as part of DHC-4850
                                          Case__r.EA_Unit_Name__r.EA_Shelter_Type__c, // updated as part of DHC-4850
                                          Case__r.Renters_Contact__r.LastName,
                                          Case__r.Renters_Contact__c,
                                          Case__r.EA_Select_MA_City_with_Strongest_Ties__c,
                                          Case__c,
                                          HouseholdMember__c,
                                          Case__r.CreatedBy.User_Type__c,
                                          Case__r.EA_HelpingPersonForApplicant__c,
                                          EA_ReasonableAccomodationReason__c,
                                          HouseholdMember__r.Contact_Type__c,
                                          HouseholdMember__r.Is_HOH__c,
                                          HouseholdMember__r.Birthdate
                                          From PersonDisability__c 
                                          Where ID =: DisabilityId WITH SECURITY_ENFORCED LIMIT 1];
                String PartyThatSubmittedRARequest;
                If(PD.Case__r.CreatedBy.User_Type__c == 'Tenant Advocate' || PD.Case__r.EA_HelpingPersonForApplicant__c == 'Yes')
                {
                    PartyThatSubmittedRARequest= 'Advocate';
                }Else{
                    PartyThatSubmittedRARequest= 'Applicant';
                }
                String HoiuseholdMember = (PD.HouseholdMember__r.Contact_Type__c == 'Household' && PD.HouseholdMember__r.Is_HOH__c)?
                                            'Applicant':
                                            Integer.valueOf((PD.HouseholdMember__r.Birthdate.daysBetween(Date.Today()))/365)>18?
                                            'Other Adult':
                                            'Child';
                List<Assessment> NewAssessmentList = new List<Assessment>();
                If(PD != null){
                   Assessment asmnt = new Assessment();
                   asmnt.EA_ETOCaseNumber__c = PD.Case__r.ETO_Case_Number__c;
                   asmnt.RecordTypeId = recordtypeId;
                   asmnt.Name = PD.Name;
                   asmnt.AssessmentStatus = 'New';
                   asmnt.EA_RequestedAccommodations__c = PD.EA_ReasonableAccomodationReason__c;
                   asmnt.EA_FirstName__c = PD.Case__r.Renters_Contact__r.FirstName;
                   asmnt.EA_LastName__c = PD.Case__r.Renters_Contact__r.LastName;
                   asmnt.EA_DesiredPlacementRegion__c = PD.Case__r.EA_Select_MA_City_with_Strongest_Ties__c;
                   asmnt.EA_PartythatsubmittedRArequest__c = PartyThatSubmittedRARequest;
                   asmnt.EA_HouseholdMember__c = HoiuseholdMember;
                   asmnt.EA_PersonDisability__c = PD.Id;
                   asmnt.CaseId = PD.Case__c;
                   asmnt.ContactId = PD.Case__r.Renters_Contact__c;
                   asmnt.EA_DatePlaced__c =PD.Case__r.EA_PlacementArrivalDueDateandTime__c <> NULL ? PD.Case__r.EA_PlacementArrivalDueDateandTime__c.date() : NULL;
                   asmnt.EA_CurrentPlacementArea__c = PD.Case__r.EA_ShelterAddressField__c;
                   asmnt.EA_ProgramName__c = PD.Case__r.EA_Program__r.Name; // updated as part of DHC-4850
                   asmnt.EA_PlacementType__c = PD.Case__r.EA_Unit_Name__r.EA_Shelter_Type__c; // updated as part of DHC-4850
                   NewAssessmentList.add(asmnt);
                }
                if(NewAssessmentList.size() > 0){
                    List<AssesmentRequest> wrapperList = new List<AssesmentRequest>();
                    AssesmentRequest wrapper = new AssesmentRequest();
                    wrapper.Assessments = NewAssessmentList;
                    wrapper.CaseId = PD.Case__c;
                    wrapperList.add(wrapper);
                    createChildAssesmentRecords(wrapperList);
                }
    }
    // this method is getting called from flow "EA_ReasonableAccommodationAssessment" and we are creating assessment records.
    @InvocableMethod(label='Get Assesment')
    public static void createChildAssesmentRecords(List<AssesmentRequest> request) {
        List<Assessment> AssessmentList = request.get(0).Assessments;
        String caseId = request.get(0).CaseId;
        List<Assessment> newAssessmentList  = new List<Assessment>();
        Set<Id> pdIds = new Set<Id>();
        List<String> AssessmentWithSameDisabilityList = new List<String>();

        // Query all assessmsnets from org and add the reason in List of String to compare with new assessments.
        List<Assessment> AssmntListt = [SELECT ID,Name,AssessmentStatus,EA_RequestedAccommodation__c  From Assessment where EA_ChildAssessmentCaseNumber__c =: caseId WITH SECURITY_ENFORCED LIMIT 50000];
        for(Assessment Asmnt : AssmntListt){
            AssessmentWithSameDisabilityList.Add(Asmnt.EA_RequestedAccommodation__c);
        }

        List<Assessment> assessmentRecs = [Select Id,EA_PersonDisability__c, EA_PersonDisability__r.HouseholdMember__r.Name from Assessment 
                                           WHERE CaseId =:caseId AND Type != 'ADA Nexus' AND RecordType.DeveloperName = 'Reasonable_Accommodation_Request' WITH SECURITY_ENFORCED LIMIT 1];

        Group ADAC = [select Id,Name, DeveloperName from Group where Name = 'ADAC' and Type = 'Queue' WITH SECURITY_ENFORCED LIMIT 1];
        
        // Map to store assessment name and disability relationships for junction object creation
        Map<String, Id> assessmentNameToDisabilityMap = new Map<String, Id>();
        Map<String, Id> assessmentNameToDisabilityMapToCreateJunction = new Map<String, Id>();
        List<EA_Disability_Assessment_Relationship__c> AssessmentDisabilityRelation = new List<EA_Disability_Assessment_Relationship__c>();
        If(AssessmentList != null){
            for(Assessment acs: AssessmentList){
                Integer Counter = 1;
                List<String> accReasonList = acs.EA_RequestedAccommodations__c.split(';');
                for(String accReason :accReasonList){
                    If(!AssessmentWithSameDisabilityList.contains(accReason)){
                        Assessment assess = new Assessment();
                        assess.ParentId = !assessmentRecs.isEmpty() ? assessmentRecs[0].Id : NULL;
                        assess.EA_Assessment__c = acs.Id;
                        assess.EA_RequestedAccommodation__c = accReason;
                        assess.AssessmentStatus = 'New';
                        assess.EA_ETOCaseNumber__c = acs.EA_ETOCaseNumber__c;
                        assess.RecordTypeId = acs.RecordTypeId;
                        if(Counter <= 9){
                            assess.Name = acs.Name +'-0'+ Counter;
                        }else{
                            assess.Name = acs.Name +'-'+ Counter;
                        }
                        assess.Type='Reasonable Accommodation'; 
                        assess.EA_DesiredPlacementRegion__c = acs.EA_DesiredPlacementRegion__c;
                        assess.EA_FirstName__c = acs.EA_FirstName__c;
                        assess.EA_LastName__c = acs.EA_LastName__c;
                        assess.EA_PartythatsubmittedRArequest__c = acs.EA_PartythatsubmittedRArequest__c;
                        assess.EA_HouseholdMember__c = acs.EA_HouseholdMember__c;
                        assess.EA_ChildAssessmentCaseNumber__c = acs.CaseId;
                        assess.EA_CaseNumberInfo__c = acs.EA_CaseNumberInfo__c;
                        assess.EA_ChildAssessmentContactNumber__c = acs.ContactId;
                        // Removed direct assignment: assess.EA_PersonDisabilityChild__c = acs.EA_PersonDisability__c;
                        assess.EA_DatePlaced__c = acs.EA_DatePlaced__c;
                        assess.EA_CurrentPlacementArea__c = acs.EA_CurrentPlacementArea__c;
                        assess.EA_ProgramName__c = acs.EA_ProgramName__c;
                        assess.EA_PlacementType__c = acs.EA_PlacementType__c;
                        assess.OwnerId = ADAC.Id;
                        assess.Skip_Validation_Rule__c = String.valueof(System.now()); // added as part of DHC-4516 to skip validation
                        AssessmentWithSameDisabilityList.add(accReason);
                        newAssessmentList.add(assess);
                        // Store the relationship using assessment name for junction object creation
                        assessmentNameToDisabilityMap.put(assess.Name, acs.EA_PersonDisability__c);
                        assessmentNameToDisabilityMapToCreateJunction.put(assess.Name, acs.EA_PersonDisability__c);
                        Counter++;
                    }else{
                        Assessment assess = new Assessment();
                        if(Counter <= 9){
                            assess.Name = acs.Name +'-0'+ Counter;
                        }else{
                            assess.Name = acs.Name +'-'+ Counter;
                        }
                        assessmentNameToDisabilityMapToCreateJunction.put(assess.Name, acs.EA_PersonDisability__c);
                        Map<String,String> AccReasonVsIdMap = new Map<String,String>();
                        // Removed SOQL inside loop as part of Review Now
                        If(AssmntListt.Size() > 0){ //Replaced AssessmntList with AssmntListt
                            For(Assessment a: AssmntListt){
                                if(a.EA_RequestedAccommodation__c == accReason){
                                    AccReasonVsIdMap.put(a.EA_RequestedAccommodation__c,a.Id);
                                }
                            }
                            If(AccReasonVsIdMap.KeySet().Size() > 0){
                                EA_Disability_Assessment_Relationship__c junctionRecord = new EA_Disability_Assessment_Relationship__c();
                                junctionRecord.Assessment__c = AccReasonVsIdMap.get(accReason);
                                junctionRecord.Disability_Information__c = acs.EA_PersonDisability__c;
                                AssessmentDisabilityRelation.add(junctionRecord);
                            }
                        }
                    }
                }
            }
            If(AssessmentDisabilityRelation.Size() > 0){
                CreateLogMessage.logMessageRecord('EA_createAssesmentRecords', 'createChildAssesmentRecords', 'AssessmentDisabilityRelation >> ' + AssessmentDisabilityRelation, 'INFO');
                
                // Check CRUD permissions before DML operation
                if (!Schema.sObjectType.EA_Disability_Assessment_Relationship__c.isCreateable()) {
                    CreateLogMessage.logMessageRecord('createDisabilityAssessmentRelationships', 'EA_createAssesmentRecords', 
                        'Insufficient permissions to create EA_Disability_Assessment_Relationship__c records', 'ERROR');
                    return;
                }
                
                // Check FLS for fields being inserted
                Map<String, Schema.SObjectField> relationshipFields = Schema.sObjectType.EA_Disability_Assessment_Relationship__c.fields.getMap();
                List<String> fieldsToCheck = new List<String>{
                    'Assessment__c', 'Disability_Information__c'
                };
                
                for (String fieldName : fieldsToCheck) {
                    if (relationshipFields.containsKey(fieldName) && 
                        !relationshipFields.get(fieldName).getDescribe().isCreateable()) {
                        CreateLogMessage.logMessageRecord('createDisabilityAssessmentRelationships', 'EA_createAssesmentRecords', 
                            'Insufficient permissions to create field: ' + fieldName, 'ERROR');
                        return;
                    }
                }
                
                try {
                    Insert AssessmentDisabilityRelation;
                } catch(Exception e) {
                    CreateLogMessage.logMessageRecord('createDisabilityAssessmentRelationships', 'EA_createAssesmentRecords', 
                        'Error creating junction records: ' + e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
                }
            }
            If(newAssessmentList != null && Schema.sObjectType.Assessment.isCreateable()){
                Insert newAssessmentList;
                // Create junction object records after assessments are created
                createDisabilityAssessmentRelationships(newAssessmentList, assessmentNameToDisabilityMapToCreateJunction);
            }
            
        }
    }
    
    // Helper method to create junction object records
    private static void createDisabilityAssessmentRelationships(List<Assessment> assessmentList, Map<String, Id> assessmentNameToDisabilityMap) {
        List<EA_Disability_Assessment_Relationship__c> junctionRecords = new List<EA_Disability_Assessment_Relationship__c>();
        // Query PersonDisability records to get EA_ReasonableAccomodationReason__c for grouping
        Set<Id> disabilityIds = new Set<Id>(assessmentNameToDisabilityMap.values());
        Map<Id, PersonDisability__c> disabilityMap = new Map<Id, PersonDisability__c>(
            [SELECT Id, EA_ReasonableAccomodationReason__c, Name 
             FROM PersonDisability__c 
             WHERE Id IN :disabilityIds 
             WITH SECURITY_ENFORCED LIMIT 5000]
        );
        // Group disabilities by EA_ReasonableAccomodationReason__c
        Map<String, List<Id>> reasonToDisabilityIds = new Map<String, List<Id>>();
        for(PersonDisability__c pd : disabilityMap.values()) {
            if(pd.EA_ReasonableAccomodationReason__c != null) {
                List<String> reasons = pd.EA_ReasonableAccomodationReason__c.split(';');
                for(String reason : reasons) {
                    reason = reason.trim();
                    if(!reasonToDisabilityIds.containsKey(reason)) {
                        reasonToDisabilityIds.put(reason, new List<Id>());
                    }
                    reasonToDisabilityIds.get(reason).add(pd.Id);
                }
            }
        }
        // Create junction records
        for(Assessment assess : assessmentList) {
            Id disabilityId = assessmentNameToDisabilityMap.get(assess.Name);
            PersonDisability__c disability = disabilityMap.get(disabilityId);
            
            if(disability != null && disability.EA_ReasonableAccomodationReason__c != null) {
                // Check if this assessment's requested accommodation matches any disability reason
                String assessmentReason = assess.EA_RequestedAccommodation__c;
                // Find all disabilities that have the same reason as this assessment
                if(reasonToDisabilityIds.containsKey(assessmentReason)) {
                    for(Id matchingDisabilityId : reasonToDisabilityIds.get(assessmentReason)) {
                        EA_Disability_Assessment_Relationship__c junctionRecord = new EA_Disability_Assessment_Relationship__c();
                        junctionRecord.Assessment__c = assess.Id;
                        junctionRecord.Disability_Information__c = matchingDisabilityId;
                        junctionRecords.add(junctionRecord);
                    }
                }
            }
        }
        
        // Insert junction records
        if(!junctionRecords.isEmpty() && Schema.sObjectType.EA_Disability_Assessment_Relationship__c.isCreateable()) {
            try {
                insert junctionRecords;
            } catch(Exception e) {
                CreateLogMessage.logMessageRecord('createDisabilityAssessmentRelationships', 'EA_createAssesmentRecords', 
                    'Error creating junction records: ' + e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            }
        }
    }
    // This wrapper we are using to pass variable from flow to apex class.
    public class AssesmentRequest{
        @InvocableVariable
        public List<Assessment> Assessments;
        
        @InvocableVariable
        public String CaseId;
        
    }
}