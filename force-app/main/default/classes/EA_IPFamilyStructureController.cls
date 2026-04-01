// class called from omnistudio.
global class EA_IPFamilyStructureController implements Callable{

	// method to define parameters
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        return invokeMethod(action, input, output, options);
    }
      // invocable method to call helper methods.
    global Boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> output, Map<String, Object> options)
    {
        try{
            if (methodName == 'combineFamilyMembers'){
                //combineFamilyMembers(input,output);
                generateFamilyChildRelations(input,output);
            }
            else  if (methodName == 'SubmitCaseFamily'){
                 // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
                submitCaseFamily(input,output, options);
            }
            else  if (methodName == 'GenerateEAR'){
                 // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
                generateEAR(input,output, options);
            }
            else  if (methodName == 'GenerateCaseFamily'){
                 // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
                generateCaseFamily(input,output, options);
            }
            else  if (methodName == 'GeneratePAAHM'){
                 // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
                generatePAAHM(input,output, options);
            }
            else  if (methodName == 'fetchDuplicateContactDetails'){
                 // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
                fetchDuplicateContactDetails(input,output, options);
            }
            else  if (methodName == 'runMasterRule'){
                runMasterRule(input,output, options);
            }
            
        }catch (Exception e) {
            //Added LoggingLevel enum as parameter with System.debug statement: Review Now fix
            //System.debug(LoggingLevel.ERROR, e.getMessage() + e.getLineNumber());
            CreateLogMessage.logMessageRecord('invokeMethod', 'EA_IPFamilyStructureController', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return false;
        }
        return true;
    }
      // Method to Generate Case Family
       // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
      public static void generateCaseFamily(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){

        try{
            
            String caseId = String.valueOf(options.get('CaseId'));
            String HOHId = String.valueOf(options.get('HOHId'));
            String isAddRemoveFamilyMode = String.valueOf(input.get('isAddRemoveFamilyMode'));
            List<Object> familyMemberTable;
            if(isCollection(options.get('familyMemberTable'))){
                familyMemberTable = (List<Object>)options.get('familyMemberTable');
              } else{
                Object familyMember = (Object)options.get('familyMemberTable');
                familyMemberTable = new List<Object>();
                if(familyMember !=null && familyMember != '' ){
                    familyMemberTable.add(familyMember);
                }
            }
           
              // check Is this person still part of the household? (add to case family) -> if Yes
              // add to case family
            List<Case_Family__c> lstCaseFamilyToInsert = new List<Case_Family__c>();
            Map<Id,String> mapIsContactPartOfHousehold = new Map<Id,String>();
    
            // start HOH creation
            List<Contact> CaseContactsNotInFamily = [Select id from Contact where (ReportsToId =: HOHId or Id =: HOHId)
                                                     AND ID NOT IN (Select contact__c from Case_Family__c WHERE Case__c = : caseId) AND EA_Is_this_person_still_part_household__c != 'No'  WITH SECURITY_ENFORCED LIMIT 49999 ];// added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
            List<Case_Family__c> lstCaseFamilyToRemove = new List<Case_Family__c>();
            try{
            if(familyMemberTable != null && !familyMemberTable.isEmpty()){
  
                for(Object familyMember : familyMemberTable){
                  Map<String, Object> mapFamilyMember = (Map<String, Object>)familyMember;
                  mapIsContactPartOfHousehold.put((Id)mapFamilyMember.get('ContactId'), (String)mapFamilyMember.get('EA_ContactHouseholdConfirm'));
              }
    
              // DHC-4835
              // In EditMode, if the Case Family was already Removed, the Status was blanking because we were only checking in omnniscript level
              // new condition added to Contact__r.EA_Is_this_person_still_part_household__c as well
             for(Case_Family__c varCaseFam : [SELECT Id, Contact__c, Status__c, Contact__r.EA_Is_this_person_still_part_household__c FROM Case_Family__c WHERE Case__c = : caseId WITH SECURITY_ENFORCED LIMIT 49999]){// added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
                  if(mapIsContactPartOfHousehold.get(varCaseFam.Contact__c) == 'No' || varCaseFam.Contact__r.EA_Is_this_person_still_part_household__c == 'No'){
                        varCaseFam.Status__c = 'Removed';
                      lstCaseFamilyToRemove.add(varCaseFam);
                  } else{
                      if(varCaseFam.Status__c == 'Removed'){ // move back and forward changing the EA_ContactHouseholdConfirm
                          varCaseFam.Status__c = '';
                          lstCaseFamilyToRemove.add(varCaseFam);
                      }
                  }
              }
            }
            }
            catch(exception ex){
                output.put('ex.message();>>6.2',ex.getMessage()); //TBR

                
            }
     
            if(CaseContactsNotInFamily != null && CaseContactsNotInFamily.size() > 0){
                    for(Contact con:CaseContactsNotInFamily){
                        if(!mapIsContactPartOfHousehold.isEmpty()){
                            if(con.Id == HOHId || mapIsContactPartOfHousehold.get(con.Id) != 'No'){
                                Case_Family__c cf = new Case_Family__c(contact__c =con.Id, case__c =  caseId, EA_FCC_Notification_Send_Check__c = true, Status__c = '');
                                if(isAddRemoveFamilyMode == 'PAAHM' || isAddRemoveFamilyMode == 'EAR'){
                                    cf.Status__c = 'Pending';
                                }
                                lstCaseFamilyToInsert.add(cf);
                            }
                        } else{
                            if(con.Id == HOHId){
                                Case_Family__c cf = new Case_Family__c(contact__c =con.Id, case__c =  caseId, EA_FCC_Notification_Send_Check__c = true, Status__c = '');
                                if(isAddRemoveFamilyMode == 'PAAHM' || isAddRemoveFamilyMode == 'EAR'){
                                    cf.Status__c = 'Pending';
                                }
                                lstCaseFamilyToInsert.add(cf);
                            }
                        }
                    }  
            }
    
            // end HOH creation
            if(lstCaseFamilyToInsert.size() > 0){
                // added Schema.sObjectType.Case_Family__c.isCreateable() as part of APEX-CRUD violations
                if(Schema.sObjectType.Case_Family__c.isCreateable()){
                     insert lstCaseFamilyToInsert;
                }
                 
              else{
                CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'generateCaseFamily', 
                'Access denied for Case_Family__c', 'Access');
            }
            }
            if(!lstCaseFamilyToRemove.isEmpty()){
                // added Schema.sObjectType.Case_Family__c.isUpdateable() as part of APEX-CRUD violations
                if(Schema.sObjectType.Case_Family__c.isUpdateable()){
                    update lstCaseFamilyToRemove; 
                }
               
            
            else{
                CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'generateCaseFamily', 
                'Access denied for Case_Family__c', 'Access');
            }
            }

        } catch(Exception e){
            //system.debug('Error >> '+e.getMessage()+ ' Line Number > '+e.getLineNumber());
            CreateLogMessage.logMessageRecord('GenerateCaseFamily', 'EA_IPFamilyStructureController', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }

    
      }
    
      
    
      // Method to Generate EAR
       // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
    public static void generateEAR(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        String caseId = String.valueOf(options.get('CaseId'));
        String HOHId = String.valueOf(options.get('HOHId'));


        List<Object> familyMemberTable;
        if(isCollection(options.get('familyMemberTable'))){
            familyMemberTable = (List<Object>)options.get('familyMemberTable');
        } else{
            Object familyMember = (Object)options.get('familyMemberTable');
            familyMemberTable = new List<Object>();
            familyMemberTable.add(familyMember);
            }
       


     
        Map<Id, Case_Family__c> mapExistingCaseAdults = searchExistingCaseFamilyForPossibleEARAdults(caseId, HoHId);


        Family_Relation__c[] lstFamilyRelation = [SELECT Id, Child__r.Name, Child__r.Age__c,Adult__r.EA_RelationshipToHeadofhousehold__c, Child__c, Adult__r.Name, Adult__c, Adult_s_Relationship_to_Child__c, Head_of_Household__c
                                                                                       FROM Family_Relation__c WHERE Case__c =: caseId AND Status__c NOT IN ('Removed', 'Denied') // To be reviewed if we move to party model -- Head_of_Household__c =: HohId
                                                                                            //AND ( (Adult__r.EA_RelationshipToHeadofhousehold__c <> 'Child'  AND Adult__r.Age__c >=18) 
                                                                                             //     OR (Adult__r.EA_RelationshipToHeadofhousehold__c = 'Child'  AND Adult__r.Age__c >=21) 
                                                                                             //   )
                                                                                             WITH SECURITY_ENFORCED
                                                                                             LIMIT 49999
                                                                                        ]; // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        
        Map<Id,set<string>> mapAdultChildRelationShips = new map <Id,set<string>>();
        List<Case_Family__c> lstCaseFamilyToRemove = new List<Case_Family__c>();
        //Get the adult Family Relation for relationship with other children 
        for(Family_Relation__c adultFamilyMembers: lstFamilyRelation){
                set<string> setFamilyRelations = mapAdultChildRelationShips.get(adultFamilyMembers.Adult__c);
                if(setFamilyRelations == null){ setFamilyRelations = new set<string>();}
                if(adultFamilyMembers.Adult_s_Relationship_to_Child__c <> null){ 
                setFamilyRelations.add(adultFamilyMembers.Adult_s_Relationship_to_Child__c);}
                mapAdultChildRelationShips.put(adultFamilyMembers.adult__c,setFamilyRelations);
        }
        

        List<Case_Family__c> lstEARFamilyRelation = new List<Case_Family__c>(); // LIST of EAR
        List<Map<String,Object>> lstJSONEARMembers = new List<Map<String,Object>>();
        
        //If none of the relationship is either Parent or Guardian or Step parent, then show relation
        Boolean showEAR = false;
        for(Case_Family__c adultFamilyMembers: mapExistingCaseAdults.values()){
            set<string> setFamilyRelations = mapAdultChildRelationShips.get(adultFamilyMembers.Contact__c);
            if(setFamilyRelations <> null && (! (setFamilyRelations.contains('Parent') || setFamilyRelations.contains('Legal guardian') 
            || setFamilyRelations.contains('Step-parent')) )
            ){
                          adultFamilyMembers.type__c ='EAR';
                         adultFamilyMembers.Status__c ='Pending';
                            lstEARFamilyRelation.add(adultFamilyMembers);
                         lstJSONEARMembers.add(ContsructJSONforEAR(adultFamilyMembers));
                         showEAR = true;
                 }
            
            
                else {
                        adultFamilyMembers.type__c ='';
                        lstEARFamilyRelation.add(adultFamilyMembers);
                }
            
            
        }

        if(lstEARFamilyRelation <> null && lstEARFamilyRelation.size() > 0 && Schema.sObjectType.Case_Family__c.isUpdateable()){ // added Schema.sObjectType.Case_Family__c.isUpdateable() as part of APEX-CRUD violations
            update lstEARFamilyRelation;
        }else{
                CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'generateEAR', 
                'Access denied for Case_Family__c', 'Access');
        }
        
        if(showEAR){
            output.put('EA_Extra_Adult_Relative_Block', lstJSONEARMembers);
          //  createMemberAddTask(caseId,'New EAR');
            //Case varCase = [SELECT Id, Is_EAR__c FROM Case WHERE Id=:caseId LIMIT 1];
            //varCase.Is_EAR__c = true;
            //update varCase;

        }

        output.put('showEAR', showEAR);
            
     }
      // Method to Contsruct JSON for EAR
    public static Map<String, Object> contsructJSONforEAR(Case_Family__c cf){
        
        Map<String, Object> mapChildAdult = new Map<String, Object>();
        mapChildAdult.put('EA_Extra_Adult_Relative_Name', cf.contact__r.Name);
        mapChildAdult.put('EA_AgeColumn', cf.contact__r.age__c);
        mapChildAdult.put('caseFamilyId', cf.Id);
        mapChildAdult.put('EA_Please_describe_how_the_EAR_assists_with_care_for_critical_medical_needs_of_c', cf.Please_describe_how_the_EAR_assists_with__c);
        mapChildAdult.put('EA_Has_the_EAR_ever_resided_with_any_current_member_of_the_EA_Household', cf.EA_Has_the_EAR_ever_resided_with_any_cur__c);
        mapChildAdult.put('EA_Where_when_and_for_how_long_did_the_EAR_reside_with_any_current_member_of_t', cf.EA_Where_when_and_for_how_long_did_the__c);
        mapChildAdult.put('EA_Please_describe_the_current_employment_status_of_the_EAR_and_his_her_their_em', cf.EA_Please_describe_the_current_employmen__c);
        mapChildAdult.put('EA_Please_describe_the_most_recent_permanent_housing_occupied_by_the_EAR_and_pro', cf.EA_Please_describe_the_most_recent_perma__c);
        mapChildAdult.put('EA_Please_describe_the_highest_level_of_education_completed_by_the_EAR_and_any_c', cf.EA_Please_describe_the_highest_level_of__c);
        mapChildAdult.put('EA_Please_provide_a_5_year_criminal_history_of_the_EAR_Include_only_convictions', cf.EA_Please_provide_a_5_year_criminal_hist__c);
        mapChildAdult.put('EA_Please_provide_a_5_year_history_of_any_orders_entered_against_the_EAR_due_to', cf.EA_Please_provide_a_5_year_history_of_an__c);
        mapChildAdult.put('EA_Please_provide_any_other_information_about_the_EAR_that_may_be_helpful_to_the', cf.EA_Please_provide_any_other_information__c);
        
        return mapChildAdult;
    }
      // Method to Submit Case Family
    // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
    public static void submitCaseFamily(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        try {
        String caseId = String.valueOf(options.get('CaseId'));
        String isAddRemoveFamilyMode = String.valueOf(input.get('isAddRemoveFamilyMode'));
        String anyAsset;
        String anyIncome;
        String anyMedical;
        


        if(String.isBlank(caseId)){
            caseId = (String)input.get('ContextId');
        }

        
        //DHC-4382--start
        if(input.get('EA_AddRemoveFamilyHeading') != null){
            Map<String,Object> addRemoveNode = (Map<String,Object>)input.get('EA_AddRemoveFamilyHeading');
            anyAsset = (String)addRemoveNode.get('EA_Does_this_person_have_any_assets');
            anyIncome = (String)addRemoveNode.get('EA_Has_this_person_received_any_income_in_the_last_30_days');
            anyMedical = (String)addRemoveNode.get('EA_Does_this_person_have_any_Medical');          
        }
		//DHC-4382--End
		

        List<Case_Family__c> allFamilyMembersList = new List<Case_Family__c>();
        Boolean hasNewGuardian = false;
        Boolean hasNewChild = false;
		Boolean hasEAR = false;
		Boolean hasPAAHM = false;
        
        
      
        List<Family_Relation__c> familyRelationList = new List<Family_Relation__c>();
       	Map<id, set<string>> mapAdultRelations = new Map<id, set<string>>();//DHC-4382
        set<string> relations_ind;//DHC-4382


            for(Family_Relation__c caseRelationMember:[Select id, Is_Family_Member_Submitted__c,adult__c,Adult_s_Relationship_to_Child__c from Family_Relation__c WHERE Status__c not in ('Denied','Removed') And Is_Family_Member_Submitted__c = False AND Case__c =:caseId WITH SECURITY_ENFORCED LIMIT 49999]){// added WITH SECURITY_ENFORCED as part of APEX-CRUD violations

                output.put('caseRelationMember', caseRelationMember);

                caseRelationMember.Is_Family_Member_Submitted__c = true;
                familyRelationList.add(caseRelationMember);
                //DHC-4382 -- start
                   relations_ind = new set<string>();
                if(mapAdultRelations.containskey(caseRelationMember.adult__c)){
                    relations_ind = mapAdultRelations.get(caseRelationMember.adult__c);
                }
                relations_ind.add(caseRelationMember.Adult_s_Relationship_to_Child__c);
                mapAdultRelations.put(caseRelationMember.adult__c,relations_ind);
                //DHC-4382 -- end            
                
            }
            
            
           for(Case_Family__c caseFamilyMember:[Select id, Is_Family_Member_Submitted__c, Type__c,Contact__c,Status__c,EA_Reason_of_Denial_EAR__c,EA_Other_Reason_of_Denial__c,EA_Reason_of_Denial_PAAHM__c,contact__r.age__c from Case_Family__c WHERE Status__c not in ('Denied','Removed') And Is_Family_Member_Submitted__c = false AND Case__c =: caseId WITH SECURITY_ENFORCED LIMIT 49999]){// added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
                caseFamilyMember.Is_Family_Member_Submitted__c = true;
               
                if(!hasNewGuardian && caseFamilyMember.Type__c <> 'PAAHM' && caseFamilyMember.Type__c <> 'EAR' && caseFamilyMember.contact__r.age__c > = 18  ){
                   hasNewGuardian = true; 
                }else if(!hasNewChild && caseFamilyMember.contact__r.age__c < 18  ){
                    hasNewChild = true;
                }
                else if(caseFamilyMember.Type__c == 'PAAHM'){
                    //DHC-4382 -- start
                    if(mapAdultRelations!= null){
                  relations_ind = mapAdultRelations.get(caseFamilyMember.Contact__c);
                    }else{
                        relations_ind=   new set<String>();   
                    }
                    if ((relations_ind !=null && relations_ind.size() == 1 && relations_ind.contains('No Relation') ) && (anyAsset=='No' && anyIncome =='No' && anyMedical=='No')){
                         caseFamilyMember.Status__c='Denied'; 
                         caseFamilyMember.EA_Reason_of_Denial_PAAHM__c='Other;PAAHM does not provide a positive resource to assist the family with re-housing.;There is no documented need for PAAHM to assist with the care for the critical medical need(s) of any child(s) of record.';
                         caseFamilyMember.EA_Other_Reason_of_Denial__c='No relationship to child(ren)';
                    }
                 else if ((relations_ind !=null && relations_ind.size() == 1 && relations_ind.contains('No Relation') ) ){
                         caseFamilyMember.Status__c='Denied';
                         caseFamilyMember.EA_Reason_of_Denial_PAAHM__c='Other';
                         caseFamilyMember.EA_Other_Reason_of_Denial__c='No relationship to child(ren)';
                          
                    }
                   else if((anyAsset=='No' && anyIncome =='No' && anyMedical=='No')){
                       caseFamilyMember.Status__c='Denied';
                        caseFamilyMember.EA_Reason_of_Denial_PAAHM__c='PAAHM does not provide a positive resource to assist the family with re-housing.;There is no documented need for PAAHM to assist with the care for the critical medical need(s) of any child(s) of record.';
                    }
                    else{//DHC-4382 -- end
                        hasPAAHM = true; 
                    }
                 }
                else if(caseFamilyMember.Type__c == 'EAR'){
                    //DHC-4382 -- start
                   relations_ind = mapAdultRelations.get(caseFamilyMember.Contact__c);
                    if (relations_ind.size() == 1 && relations_ind.contains('No Relation')){
                         caseFamilyMember.Status__c='Denied';
                         caseFamilyMember.EA_Reason_of_Denial_EAR__c='Other';
                         caseFamilyMember.EA_Other_Reason_of_Denial__c='No relationship to child(ren)';
                    }
                    else{//DHC-4382 -- end
                        hasEAR = true;
                    
                    }
                }
                
                allFamilyMembersList.add(caseFamilyMember);
            }
    
            
            if(familyRelationList.size() > 0) // added Schema.sObjectType.Family_Relation__c.isUpdateable() as part of APEX-CRUD violations
            {
                if(Schema.sObjectType.Family_Relation__c.isUpdateable()){
                    update familyRelationList;
                }
                
            else{
                CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'submitCaseFamily', 
                'Access denied for Family_Relation__c', 'Access');
            }
            }
            
            if(allFamilyMembersList.size() > 0)// added Schema.sObjectType.Case_Family__c.isUpdateable() as part of APEX-CRUD violations
            {
                if(Schema.sObjectType.Case_Family__c.isUpdateable()){
                    update allFamilyMembersList;
                }
            else{
                CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'submitCaseFamily', 
                'Access denied for Case_Family__c', 'Access');
            }
            }
            
            output.put('hasNewGuardian', hasNewGuardian);

            if(input.get('WhatTypeOfCompChange') != null){
                String checkRemove = (String)input.get('WhatTypeOfCompChange');
                output.put('checkRemove',checkRemove);
                if(checkRemove.equals('EA_RemoveAFamilyMember')){
                    createMemberAddTask(caseId,'Remove Family Member');
                }
            }
            
            if(hasNewGuardian && (isAddRemoveFamilyMode == 'PAAHM' ||isAddRemoveFamilyMode == 'EAR' ) ){
                createMemberAddTask(caseId,'New Guardian');
            }
            if(hasNewChild && (isAddRemoveFamilyMode == 'PAAHM' ||isAddRemoveFamilyMode == 'EAR' )){
                createMemberAddTask(caseId,'New Child');
            }

            if(hasPAAHM){
                createMemberAddTask(caseId,'New PAAHM');
             }
             
             if(hasEAR){
                 createMemberAddTask(caseId,'New EAR');
             }  

            
        } catch (Exception ex) {
            output.put('ex.getMessage()', ex.getMessage());
            output.put('error line', ex.getLineNumber());
        }
        
        
    }
      // Method to Generate PAAHM
       // Updated method name as part of Review Now rule: MethodNamingConventions - Method names should comply with a naming convention (camelCase starting with lowercase letter)
    public static void generatePAAHM(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        String caseId = String.valueOf(options.get('CaseId'));
        String HOHId = String.valueOf(options.get('HOHId'));
        List<Case_Family__c> lstEARFamilyRelation = new List<Case_Family__c>(); // LIST of PAAHM
        List<Map<String,Object>> lstJSONPAAHMMembers = new List<Map<String,Object>>();

        Map<Id, Case_Family__c> mapExistingCaseAdults = searchExistingCaseFamilyForPossiblePAAHMAdults(caseId, HoHId);
        for(Case_Family__c adultFamilyMembers: mapExistingCaseAdults.values()){
            adultFamilyMembers.type__c ='PAAHM';
            adultFamilyMembers.Status__c ='Pending';
            lstEARFamilyRelation.add(adultFamilyMembers);
            lstJSONPAAHMMembers.add(ContsructJSONforPAAHM(adultFamilyMembers));
        }
        Boolean showPAAHM = false;
        if(lstEARFamilyRelation <> null && lstEARFamilyRelation.size() > 0){
           if(Schema.sObjectType.Case_Family__c.isUpdateable()){// added Schema.sObjectType.Case_Family__c.isUpdateable() as part of APEX-CRUD violations
            update lstEARFamilyRelation;
            showPAAHM = true;
            output.put('EA_Proposed_Additional_Adult_Household_Member_Block', lstJSONPAAHMMembers);
            output.put('showPAAHM', showPAAHM);
         //   createMemberAddTask(caseId,'New PAAHM');
           }else{
              CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'generatePAAHM', 
                'Access denied for Case_Family__c', 'Access');
           }
        }

        output.put('showPAAHM', showPAAHM);

     }
   // Method to Contsruct JSON for PAAHM
    public static Map<String, Object> contsructJSONforPAAHM(Case_Family__c cf){
        
        Map<String, Object> mapPAAHMAdult = new Map<String, Object>();
        mapPAAHMAdult.put('EA_Proposed_Additional_Adult_Household_Member_Name', cf.contact__r.Name);
        mapPAAHMAdult.put('EA_AgeColumn_Paahm', cf.contact__r.age__c);
        mapPAAHMAdult.put('caseFamilyIdP', cf.Id);
        mapPAAHMAdult.put('EA_Relationship_of_PAAHM_to_Any_Current_Members_of_the_EA_Household', cf.Relationship_of_PAAHM_to_Any_Current_Mem__c);
        mapPAAHMAdult.put('EA_Please_describe_how_the_PAAHM_assists_with_care_for_critical_medical_needs', cf.Please_describe_how_the_PAAHM_assists__c);
        mapPAAHMAdult.put('EA_Has_the_PAAHM_ever_resided_with_any_current_member_of_the_EA_Household', cf.Has_the_PAAHM_ever_resided_with_any_curr__c);
        mapPAAHMAdult.put('EA_When_where_and_for_how_long_did_the_PAAHM_reside_with_any_current_member', cf.When_where_and_for_how_long_did_the_PA__c);
        mapPAAHMAdult.put('Please_describe_the_current_employment_status_of_the_PAAHM_and_his_her_their_emp', cf.Please_describe_the_current_employment_s__c);
        mapPAAHMAdult.put('Please_describe_the_most_recent_permanent_housing_occupied_by_the_PAAHM', cf.Please_describe_the_most_recent_permanen__c);
        mapPAAHMAdult.put('Please_describe_the_highest_level_of_education_completed_by_the_PAAHM', cf.Please_describe_the_highest_level_of_edu__c);
        mapPAAHMAdult.put('Has_the_PAAHM_a_i_acknowledged_paternity_maternity_of_any_minor_member', cf.Has_the_PAAHM_a_i_acknowledged_pater__c);
        mapPAAHMAdult.put('EA_DV_Please_Explain', cf.Please_Explain__c);
        mapPAAHMAdult.put('Please_provide_a_5_year_criminal_history_of_the_PAAHM_Include_only_convictions', cf.Please_provide_a_5_year_criminal_history__c);
        mapPAAHMAdult.put('Please_provide_a_5_year_history_of_any_orders_entered_against_the_PAAHM_due', cf.Please_provide_a_5_year_history_of_any_o__c);
        mapPAAHMAdult.put('Please_provide_any_other_information_about_the_PAAHM_that_may_be_helpful_to_DHC', cf.Please_provide_any_other_information_abo__c);
        

        return mapPAAHMAdult;
    }
    
   // Method to generate Family Child Relations
   public static void generateFamilyChildRelations(Map<String, Object> lstFamilyMembers, Map<String, Object> output){
    Map<Id,Case_Family__c> mapFamilyChild = new Map<Id,Case_Family__c>();
    Map<String,Family_Relation__c> mapFamilyRelation = new Map<String,Family_Relation__c>(); // For newly generated record
       
    List<Object> lstAdultMember;
    List<Object> EAAllMembersObjectList;

    Id CaseId = (String)lstFamilyMembers.get('CaseId');
    if(CaseId == null){
        CaseId = (String)lstFamilyMembers.get('ContextId');
    }
       
    Map<String,Family_Relation__c> mapFamilyRelationExisting = searchExistingFamilyRelation(CaseId);
  
 if( mapFamilyRelationExisting == null ){ mapFamilyRelationExisting = new Map<String,Family_Relation__c>();}
 
       
    String isAddRemoveFamilyMode = (String)lstFamilyMembers.get('isAddRemoveFamilyMode');
    Id HoHId = [Select Renters_contact__c from Case where id = :CaseId WITH SECURITY_ENFORCED LIMIT 1].Renters_contact__c;  //Replace with JSON // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
    
    if(isCollection(lstFamilyMembers.get('EA_AllMembers'))){
        EAAllMembersObjectList = (List<Object>)lstFamilyMembers.get('EA_AllMembers');
    } else{
        Object member = (Object)lstFamilyMembers.get('EA_AllMembers');
        if(member != null && member !=''){
            EAAllMembersObjectList = new List<Object>();
            EAAllMembersObjectList.add(member);
        }
    }

   if(!EAAllMembersObjectList.isEmpty()) {
                    mapFamilyChild = searchExistingCaseFamilyForChildren(CaseId); 
  } 
 
  Boolean isEditModeWithoutChange = false; // for edit mode without adding new members

  if(isAddRemoveFamilyMode != 'PAAHM' && isAddRemoveFamilyMode != 'EAR' && isAddRemoveFamilyMode != 'TESI' && mapFamilyRelationExisting.size() > 0){
    isEditModeWithoutChange = true; // for edit mode without adding new members
  } 
 
    for(Object newlyaddedFamilyMembers :EAAllMembersObjectList  ){
        Map<String, Object> attributeMap = (Map<String, Object>) newlyaddedFamilyMembers;
        Id MemberId = (Id) attributeMap.get('ContactId');
        Integer MemberAge = (Integer) attributeMap.get('PersonAge');
        String MemberIsPartofHouseHold = (string) attributeMap.get('EA_IsStillPartOfFamily');
        
        if(MemberAge>= 18 &&  (MemberId <> HOHId) && (MemberIsPartofHouseHold != 'No')){
            for(Case_Family__c childMember : mapFamilyChild.values()){
                Family_Relation__c familyRelation = new Family_Relation__c();
                familyRelation.Adult__c = MemberId;
                familyRelation.Child__c = childMember.Contact__c;
                familyRelation.Head_of_Household__c = HoHId;
                familyRelation.Case__c = CaseId;
                if(mapFamilyRelation.get(familyRelation.Adult__c+'-'+familyRelation.Child__c) == null && (mapFamilyRelationExisting.get(familyRelation.Adult__c+'-'+familyRelation.Child__c) == null)){
                    mapFamilyRelation.put(familyRelation.Adult__c+'-'+familyRelation.Child__c, familyRelation);
            }
         }
       }
            
    }
        
    
    
        if(mapFamilyRelation != null && mapFamilyRelation.keyset().size() > 0 ) {
            if(Schema.sObjectType.Family_Relation__c.isUpdateable()){// added Schema.sObjectType.Family_Relation__c.isUpdateable() as part of APEX-CRUD violations
                upsert mapFamilyRelation.values();
            }else{
              CreateLogMessage.logMessageRecord('EA_IPFamilyStructureController', 'generateFamilyChildRelations', 
            'Access denied for Family_Relation__c', 'Access');
            }
            
            output.put('showFamilyRelation', true);
        } else if(isEditModeWithoutChange){ // for edit mode without adding new members
            output.put('showFamilyRelation', true); // for edit mode without adding new members
        } else {
            output.put('showFamilyRelation', false);
        }
        
       // List of family relation for render on page
        output.put('lstFamilyRelationsize', mapFamilyRelation.values().size());
        
       
       
  
    }

   // Method to check Collection
    public static Boolean isCollection(Object input){
        Object test;
        try{
            test = (List<Object>)input;
            return true;
        }
        catch(System.TypeException ex){
            //system.debug('EA_IPFamilyStructureController.isCollection Error >> '+ex.getMessage()+ ' Line Number > '+ex.getLineNumber());
            CreateLogMessage.logMessageRecord('isCollection', 'EA_IPFamilyStructureController', ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
            return false;
    }

   // Method to search Existing Family Relation
    public static Map<String,Family_Relation__c> searchExistingFamilyRelation(Id CaseId){
        Map<String,Family_Relation__c> mapFamilyRelation = new Map<String,Family_Relation__c>();
        List<Family_Relation__c> lstFamilyRelation = [SELECT Id, Child__r.Name, Child__r.Age__c, Child__c, 
                                                      Adult__r.Name, Adult__c, Adult_s_Relationship_to_Child__c, 
                                                      Case__c FROM Family_Relation__c 
                                                      WHERE Case__c =: CaseId WITH SECURITY_ENFORCED LIMIT 49999 
                                                     ];// added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        for(Family_Relation__c familyRelation : lstFamilyRelation){
            mapFamilyRelation.put(familyRelation.Adult__c+'-'+familyRelation.Child__c,familyRelation);
        }
        return mapFamilyRelation;

    }
   // Method to search Existing Case Family
    public static Map<Id, Case_Family__c> searchExistingCaseFamily(String caseId){
        Map<Id,Case_Family__c> mapCaseFamily = new Map<Id,Case_Family__c>([SELECT Id,Contact__r.age__c, contact__r.EA_RelationshipToHeadofhousehold__c,Case__c, Contact__c, EA_Has_the_EAR_ever_resided_with_any_cur__c, Please_describe_how_the_EAR_assists_with__c, EA_Please_describe_the_current_employmen__c, EA_Please_describe_the_highest_level_of__c,
                                                                           EA_Please_describe_the_most_recent_perma__c, EA_Please_provide_a_5_year_criminal_hist__c, EA_Please_provide_a_5_year_history_of_an__c, EA_Please_provide_any_other_information__c, Status__c, Type__c, EA_Where_when_and_for_how_long_did_the__c
        FROM Case_Family__c
        WHERE Status__c != 'Removed' AND Case__c =:caseId WITH SECURITY_ENFORCED LIMIT 49999]); // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        return mapCaseFamily;
    }
   // Method to search Existing Case Family For Possible EAR Adults    
     public static Map<Id, Case_Family__c> searchExistingCaseFamilyForPossibleEARAdults(String caseId, Id HoHId){
        Map<Id,Case_Family__c> mapCaseFamily = new Map<Id,Case_Family__c>([SELECT Id, Contact__r.Name,Contact__r.age__c, 
                                                                           contact__r.EA_RelationshipToHeadofhousehold__c,Case__c, Contact__c, 
                                                                           EA_Has_the_EAR_ever_resided_with_any_cur__c, Please_describe_how_the_EAR_assists_with__c, 
                                                                           EA_Please_describe_the_current_employmen__c, EA_Please_describe_the_highest_level_of__c, 
                                                                           EA_Please_describe_the_most_recent_perma__c, EA_Please_provide_a_5_year_criminal_hist__c, 
                                                                           EA_Please_provide_a_5_year_history_of_an__c, EA_Please_provide_any_other_information__c, 
                                                                           Status__c, Type__c, EA_Where_when_and_for_how_long_did_the__c
        FROM Case_Family__c
        WHERE Status__c NOT IN ('Removed', 'Denied') AND Is_Family_Member_Submitted__c = false AND Case__c =:caseId AND Contact__c <> : HoHId AND ( (Contact__r.age__c >=21 AND contact__r.EA_RelationshipToHeadofhousehold__c = 'Child')
                                        OR (Contact__r.age__c >=18 AND contact__r.EA_RelationshipToHeadofhousehold__c <> 'Child'))  WITH SECURITY_ENFORCED LIMIT 49999]);// added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        return mapCaseFamily;
    }
   // Method to search Existing Case Family For Possible PAAHM Adults 
    public static Map<Id, Case_Family__c> searchExistingCaseFamilyForPossiblePAAHMAdults(String caseId, Id HoHId){
        Map<Id,Case_Family__c> mapCaseFamily = new Map<Id,Case_Family__c>([SELECT Id, Contact__r.Name,Contact__r.age__c, 
                                                                           contact__r.EA_RelationshipToHeadofhousehold__c,Case__c, Contact__c, 
                                                                           Relationship_of_PAAHM_to_Any_Current_Mem__c, Please_describe_how_the_PAAHM_assists__c,
                                                                           Has_the_PAAHM_ever_resided_with_any_curr__c, When_where_and_for_how_long_did_the_PA__c,
                                                                           Please_describe_the_current_employment_s__c, Please_describe_the_most_recent_permanen__c,
                                                                           Please_describe_the_highest_level_of_edu__c, Has_the_PAAHM_a_i_acknowledged_pater__c,
                                                                           Please_provide_a_5_year_criminal_history__c, Please_provide_a_5_year_history_of_any_o__c,
                                                                           Please_provide_any_other_information_abo__c, Please_Explain__c
        FROM Case_Family__c
        WHERE Status__c NOT IN ('Removed', 'Denied') AND Is_Family_Member_Submitted__c = false AND Case__c =:caseId AND Contact__c <> : HoHId AND ( (Contact__r.age__c >=21 AND contact__r.EA_RelationshipToHeadofhousehold__c = 'Child')
                                        OR (Contact__r.age__c >=18 AND contact__r.EA_RelationshipToHeadofhousehold__c <> 'Child')) AND Type__c NOT IN ('EAR', 'Guardian') WITH SECURITY_ENFORCED LIMIT 49999]); // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        return mapCaseFamily;
    }

	// Method to search Existing Case Family For Children
    public static Map<Id, Case_Family__c> searchExistingCaseFamilyForChildren(String caseId){
        Map<Id,Case_Family__c> mapCaseFamily = new Map<Id,Case_Family__c>([SELECT Id, Contact__r.Name,Contact__r.FirstName, Contact__r.LastName, Contact__r.age__c, 
                                                                           contact__r.EA_RelationshipToHeadofhousehold__c,Case__c, Contact__c
                                                                           
        FROM Case_Family__c
        WHERE Status__c NOT IN ('Removed', 'Denied') AND Case__c =:caseId AND Contact__r.age__c < 18 WITH SECURITY_ENFORCED LIMIT 49999]); // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        return mapCaseFamily;
    }

  	// Method to create Member Add Task
    public static void createMemberAddTask(Id caseId, string TaskSubject){
        Id ADqueuId = [SELECT Id FROM Group WHERE  Type = 'Queue' AND DeveloperName = 'AD_Queue' WITH SECURITY_ENFORCED].Id; // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        String eaRegion = [SELECT EA_Region__c FROM Case WHERE Id =: caseId WITH SECURITY_ENFORCED].EA_Region__c; // added WITH SECURITY_ENFORCED as part of APEX-CRUD violations
        Task varTask = new Task(Subject = TaskSubject + ' - ' + eaRegion, Priority = 'Normal', 
        Status = 'Open', OwnerId = ADqueuId, WhatId = caseId, ActivityDate = System.today().addDays(7));
        insert varTask;
        
    }
    
    /*
** @Method       :  fetchDuplicateContactDetails
** @DESCRIPTION  :  Invoked from Omniscript-Lookup         
** @Author       :  Ashwini - Person Account changes
*/
    public static void fetchDuplicateContactDetails(Map<String, Object> inputMap, Map<String, Object> outMap,Map<String,Object> options){ 
        List<Map<String, Object>> optionList = new List<Map<String, Object>>();
        String conIdInput = (String)inputMap.get('contactId');
        String personAccountId = (String)inputMap.get('currentContactPersonAccount');
        if(string.isNotBlank(conIdInput)){
            List<contact> conlist = [SELECT Id, FirstName, LastName, Name,BirthDate,SSN__c,Contact_Duplicate_Type__c,Master_Contact__c,Birth_Date__c FROM Contact 
                                     WHERE Person_Account__c  = :personAccountId AND Contact_Duplicate_Type__c = 'Duplicate' With Security_Enforced LIMIT 49999];
           
 
            Set<String> uniqueContacts = new Set<String>();
            for (contact con : conlist) {
                Map<String, Object> r = new Map<String, Object>();
                String uniqueValue = con.Name + ' - ' + con.SSN__c + ' - ' + con.Birth_Date__c;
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
    
    /*
** @Method       :  runMasterRule
** @DESCRIPTION  :  Invoked from Omniscript foe Exact matches when current contact is a Master   
                    Option selected--> Attach to Existing PA
                    existing person account --> with selected new master
                    Update the existing duplicate contacts --> with selected new master
                    for selected person account --> new master returned from the master rule

                    Selected option is Create a new Person Account
                    Create new PA with current contact as a Master Contact
                    On existing PA, update master contact with the selected contact
                    Update all duplicates with the selected master contact
** @Author       :  Ashwini - Person Account changes
*/
    public static void runMasterRule(Map<String, Object> inputMap, Map<String, Object> outMap, Map<String,Object> options){
        // Extract and validate parameters
        MasterRuleContext context = new MasterRuleContext(inputMap, options);
       // outMap.put('allDuplicateContacts', context.allDuplicateContacts);
        
        // Get account data for processing
        Map<Id, Account> accountMap = getAccountsForMasterRule(context);
        
                // Route to appropriate handler based on selected option
        if(isAttachToExistingPersonAccount(context)) {
            handleAttachToExistingPersonAccount(context, accountMap);
            outMap.put('personAccountId', context.selectedPersonAccount);
        }
        else if(isCreateNewPersonAccount(context)) {
            handleCreateNewPersonAccount(context, outMap);
        }
        else if(isMakeContactMaster(context)) {
            handleMakeContactMaster(context,accountMap);
            outMap.put('personAccountId', context.existingPersonAccount);
        }
    }

    /*
     Method to get duplicate contacts by accounts - Optimized bulk query
    */
    public static Map<Id, List<Contact>> getDuplicateContactsByAccounts(Set<Id> accountIds){
        Map<Id, List<Contact>> duplicateContactsByAccount = new Map<Id, List<Contact>>();
        
        if(accountIds.isEmpty()) {
            return duplicateContactsByAccount;
        }
        
        // Single query for all duplicate contacts across multiple accounts
        List<Contact> allDuplicateContacts = [
            SELECT Id, Master_Contact__c ,Person_Account__c, FirstName, LastName, Name, BirthDate, SSN__c, 
                       Contact_Duplicate_Type__c, Birth_Date__c , CreatedDate,Is_HOH__c
            FROM Contact 
            WHERE Person_Account__c IN :accountIds 
            AND Contact_Duplicate_Type__c = 'Duplicate'
            WITH SECURITY_ENFORCED 
            LIMIT 49999
        ];
        
        // Group contacts by their master contact (account)
        for(Contact con : allDuplicateContacts) {
            if(!duplicateContactsByAccount.containsKey(con.Person_Account__c)) {
                duplicateContactsByAccount.put(con.Person_Account__c, new List<Contact>());
            }
            duplicateContactsByAccount.get(con.Person_Account__c).add(con);
        }
        
        return duplicateContactsByAccount;
    }

    /*
     Method to perform bulk updates - Optimized DML operations
    */
    public static void performBulkUpdates(List<Account> accountsToUpdate, List<Contact> contactsToUpdate){
        // Remove duplicates and null records
        Map<Id, Account> uniqueAccounts = new Map<Id, Account>();
        Map<Id, Contact> uniqueContacts = new Map<Id, Contact>();
        
        for(Account acc : accountsToUpdate) {
            if(acc != null && acc.Id != null) {
                uniqueAccounts.put(acc.Id, acc);
            }
        }
        
        for(Contact con : contactsToUpdate) {
            if(con != null && con.Id != null) {
                uniqueContacts.put(con.Id, con);
            }
        }

        // Bulk update operations
        if(!uniqueAccounts.values().isEmpty() && Schema.sObjectType.Account.isUpdateable()){
            update uniqueAccounts.values();
        }
        
        if(!uniqueContacts.values().isEmpty() && Schema.sObjectType.Contact.isUpdateable()){
            update uniqueContacts.values();
        }
    }

    /*
     Method to update accounts - Optimized version
    */
    public static void updatePersonAccount(Id masterContactId, Id accountId){
        if(masterContactId == null || accountId == null) {
            return;
        }
        
        Account updateAcc = new Account(
            Id = accountId,
            Master_Contact__pc = masterContactId
        );
        
        if(Schema.sObjectType.Account.isUpdateable()){
            update updateAcc;            
        }

        Contact updateCon = new Contact(
            Id = masterContactId,
            Contact_Duplicate_Type__c = 'Master',
            Master_Contact__c = NULL,
            Person_Account__c = accountId
        );
        if(Schema.sObjectType.Contact.isUpdateable()){
            update updateCon;            
        }
    }
    
    /*
     Method to create accounts - Optimized version
    */
    public static void createPersonAccount(String firstName, String lastName, String contactId, Map<String, Object> outMap){
        if(String.isBlank(lastName) || String.isBlank(contactId)) {
            if(outMap != null) {
                outMap.put('createPersonAccountError', 'Required parameters missing: lastName and contactId are required');
            }
            return;
        }
        
        try {
            // Optimize: Get record type once and cache
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person').getRecordTypeId();
            
            Account newAcc = new Account(
                FirstName = firstName,
                LastName = lastName,
                RecordTypeId = recordTypeId,
                Master_Contact__pc = contactId
            );
            
            if(Schema.sObjectType.Account.isCreateable()){
                insert newAcc;
                
                // Add inserted person account ID to output map
                    outMap.put('personAccountId', newAcc.Id);
                    outMap.put('createPersonAccountSuccess', true);
                
                // Update contact with new person account
                Contact con = new Contact(
                    Id = contactId,
                    Contact_Duplicate_Type__c = 'Master',
                    Person_Account__c = newAcc.Id,
                    Master_Contact__c = null
                );
                
                if(Schema.sObjectType.Contact.isUpdateable()){
                    update con;
                }
            } else {
                if(outMap != null) {
                    outMap.put('createPersonAccountError', 'Insufficient permissions to create Account');
                }
            }
        } catch (Exception e) {
            if(outMap != null) {
                outMap.put('createPersonAccountError', 'Error creating person account: ' + e.getMessage());
            }
        }
    }


    /*
     * Context class to hold all master rule parameters
     */
    public class MasterRuleContext {
        public String conIdInput;
        public String selectedPersonAccount;
        public String existingPersonAccount;
       // public List<Object> allDuplicateContacts;
        public String selectedmasterContact;
        public String selectedOptionMasterPAFound;
        public String selectedOptionMasterPANotFound;
        public String selectedOptionDuplicatePAFound;
        public String selectedOptionDuplicateNotPAFound;
        
        public MasterRuleContext(Map<String, Object> inputMap, Map<String, Object> options) {
            this.conIdInput = (String)inputMap.get('contactId');
            this.selectedPersonAccount = (String)options.get('personAccountSelected');
            this.existingPersonAccount = (String)inputMap.get('currentContactPersonAccount');
           // this.allDuplicateContacts = (List<Object>)options.get('allDuplicateContacts');
            this.selectedmasterContact = (String)options.get('masterContactSelected');
            this.selectedOptionMasterPAFound = (String)options.get('selectedOptionMasterPAFound');
            this.selectedOptionMasterPANotFound = (String)options.get('selectedOptionMasterPANotFound');
            this.selectedOptionDuplicatePAFound = (String)options.get('selectedOptionDuplicatePAFound');
            this.selectedOptionDuplicateNotPAFound = (String)options.get('selectedOptionDuplicateNotPAFound');
        }
    }

    /*
     * Get accounts for master rule processing
     */
    private static Map<Id, Account> getAccountsForMasterRule(MasterRuleContext context) {
        Set<Id> accountIds = new Set<Id>();
        if(String.isNotBlank(context.selectedPersonAccount)) {
            accountIds.add(context.selectedPersonAccount);
        }
        if(String.isNotBlank(context.existingPersonAccount)) {
            accountIds.add(context.existingPersonAccount);
        }
        
        if(accountIds.isEmpty()) {
            return new Map<Id, Account>();
        }
        
        return new Map<Id, Account>([
            SELECT Id, Master_Contact__pc,Master_Contact__pr.Contact_Match_Type__c 
            FROM Account 
            WHERE Id IN :accountIds 
            WITH SECURITY_ENFORCED 
            LIMIT 49999
        ]);
    }

    /*
     * Check if option is to attach to existing person account
     */
    private static Boolean isAttachToExistingPersonAccount(MasterRuleContext context) {
        return context.selectedOptionMasterPAFound == 'Attach to existing Person Account' || 
               context.selectedOptionDuplicatePAFound == 'Attach to existing Person Account';
    }

    /*
     * Check if option is to create new person account
     */
    private static Boolean isCreateNewPersonAccount(MasterRuleContext context) {
        return context.selectedOptionMasterPANotFound == 'Create a new Person Account' || context.selectedOptionMasterPAFound == 'Create a new Person Account'
               || context.selectedOptionDuplicateNotPAFound == 'Create a new Person Account' || context.selectedOptionDuplicatePAFound == 'Create a new Person Account';
    }

    /*
     * Check if option is to make contact master
     */
    private static Boolean isMakeContactMaster(MasterRuleContext context) {
        return context.selectedOptionDuplicatePAFound == 'Make this contact the Master' || context.selectedOptionDuplicateNotPAFound == 'Make this contact the Master';
    }

    /*
     * Handle attach to existing person account scenario
     */
    private static void handleAttachToExistingPersonAccount(MasterRuleContext context, Map<Id, Account> accountMap) {
        Account selPersonAcc = accountMap.get(context.selectedPersonAccount);
        Account exstngPersonAcc = accountMap.get(context.existingPersonAccount);
        
        // Get contact details and master contact
        ContactMasterData contactData = getContactMasterData(context, selPersonAcc);
        
        // Get duplicate contacts for both accounts
        Set<Id> duplicateQueryAccounts = new Set<Id>();
        if(context.selectedPersonAccount != null){
        duplicateQueryAccounts.add(context.selectedPersonAccount);
        }
        if(context.existingPersonAccount != null){
         duplicateQueryAccounts.add(context.existingPersonAccount);
        } 
        Map<Id, List<Contact>> duplicateContactsByAccount = getDuplicateContactsByAccounts(duplicateQueryAccounts);
        
        if(context.selectedOptionMasterPAFound == 'Attach to existing Person Account') {
            handleMasterPAFoundAttach(context, selPersonAcc, contactData, duplicateContactsByAccount);
        } else {
            handleDuplicatePAFoundAttach(context, selPersonAcc, exstngPersonAcc, contactData, duplicateContactsByAccount);
        }
    }

    /*
     * Handle create new person account scenario
     */
    private static void handleCreateNewPersonAccount(MasterRuleContext context, Map<String, Object> outMap) {
        List<Contact> currentConDetails = [
            SELECT Id, FirstName, LastName , CreatedDate
            FROM Contact 
            WHERE Id = :context.conIdInput 
            WITH SECURITY_ENFORCED 
            LIMIT 1
        ];
        List<Contact> contactsToUpdate = new List<Contact>();
        List<Account> accountsToUpdate = new List<Account>();
        if(!currentConDetails.isEmpty()) {
            createPersonAccount(currentConDetails[0].FirstName, currentConDetails[0].LastName, context.conIdInput, outMap);
            
            if(context.selectedOptionMasterPANotFound == 'Create a new Person Account' || context.selectedOptionMasterPAFound == 'Create a new Person Account') {
                  Set<Id> personAccountIds = new Set<Id>{context.existingPersonAccount};
                  Map<Id, List<Contact>> duplicateContactsByAccount = getDuplicateContactsByAccounts(personAccountIds);
                  Id determinedMasterContact;
                  String selctdOrDeterminedMaster = context.selectedmasterContact;
                  if(context.selectedmasterContact == NULL || context.selectedmasterContact == ''){
                    determinedMasterContact =  determineMasterContactFromDup(duplicateContactsByAccount.get(context.existingPersonAccount));
                    selctdOrDeterminedMaster = String.valueOf(determinedMasterContact);
                  }
                  updatePersonAccount(selctdOrDeterminedMaster, context.existingPersonAccount);
                  addDuplicateContactUpdates(duplicateContactsByAccount.get(context.existingPersonAccount), selctdOrDeterminedMaster, contactsToUpdate);
                
                  // updateAllDuplicateContacts(context.allDuplicateContacts, context.selectedPersonAccount);
            }
        }
         performBulkUpdates(accountsToUpdate, contactsToUpdate);

    }

    /*
     * Handle make contact master scenario
     */
    private static void handleMakeContactMaster(MasterRuleContext context,Map<Id, Account> accountMap) {
        Account exstngPersonAcc = accountMap.get(context.existingPersonAccount);
        List<Account> accountsToUpdate = new List<Account>{
            new Account(
                Id = context.existingPersonAccount,
                Master_Contact__pc = context.conIdInput
            )
        };
        
        List<Contact> contactsToUpdate = new List<Contact>();
        contactsToUpdate.add(
            new Contact(
                Id = exstngPersonAcc.Master_Contact__pc,
                Contact_Duplicate_Type__c = 'Duplicate',
                Master_Contact__c = context.conIdInput
            )
        )
        ;
        contactsToUpdate.add(
            new Contact(
                Id = context.conIdInput,
                Person_Account__c = context.existingPersonAccount,
                Contact_Duplicate_Type__c = 'Master',
                Master_Contact__c = null
            )
        )
        ;
        
        // Add duplicate contact updates
        Set<Id> personAccountIds = new Set<Id>{context.existingPersonAccount};
        Map<Id, List<Contact>> duplicateContactsByAccount = getDuplicateContactsByAccounts(personAccountIds);
        for(Contact con : duplicateContactsByAccount.get(context.existingPersonAccount)){
           contactsToUpdate.add(
            new Contact(
                Id = con.Id,
                Contact_Duplicate_Type__c = con.Id <> context.conIdInput ? 'Duplicate': 'Master',
                Master_Contact__c = con.Id <> context.conIdInput ? context.conIdInput : null
            ));
        
        }
        performBulkUpdates(accountsToUpdate, contactsToUpdate);
    }

    /*
     * Contact master data wrapper
     */
    public class ContactMasterData {
        public List<Contact> contactDetails;
        public Contact masterContact;
        
        public ContactMasterData(List<Contact> contactDetails, Contact masterContact) {
            this.contactDetails = contactDetails;
            this.masterContact = masterContact;
        }
    }

    /*
     * Get contact details and determine master contact
     */
    private static ContactMasterData getContactMasterData(MasterRuleContext context, Account selPersonAcc) {
        Set<Id> contactIds = new Set<Id>();
        if(selPersonAcc != null && selPersonAcc.Master_Contact__pc != null) {
            contactIds.add(selPersonAcc.Master_Contact__pc);
        }
        if(String.isNotBlank(context.conIdInput)) {
            contactIds.add(context.conIdInput);
        }
        
        List<Contact> contactDetails = new List<Contact>();
        if(!contactIds.isEmpty()) {
            contactDetails = [
                SELECT Id, FirstName, LastName, Name, BirthDate, SSN__c, 
                       Contact_Duplicate_Type__c, Master_Contact__c, Birth_Date__c , CreatedDate,Is_HOH__c
                FROM Contact 
                WHERE Id IN :contactIds 
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
        }
        
        Map<Id, Boolean> contactToPortalMap = ERAPLoginController.queryPortalStatusForContacts(contactIds);
        Contact masterContact = ERAPLoginController.determineMasterContact(contactDetails, new Map<Id, Boolean>(), contactToPortalMap);
        
        return new ContactMasterData(contactDetails, masterContact);
    }

    /*
     * Handle master PA found attach scenario
     */
    private static void handleMasterPAFoundAttach(MasterRuleContext context, Account selPersonAcc, ContactMasterData contactData, Map<Id, List<Contact>> duplicateContactsByAccount) {
        List<Account> accountsToUpdate = new List<Account>();
        List<Contact> contactsToUpdate = new List<Contact>();
          Id determinedMasterContact;
          String selctdOrDeterminedMaster = context.selectedmasterContact;
          if(context.selectedmasterContact == NULL || context.selectedmasterContact == ''){
            determinedMasterContact =  determineMasterContactFromDup(duplicateContactsByAccount.get(context.existingPersonAccount));
            selctdOrDeterminedMaster = String.valueOf(determinedMasterContact);
          }
        // Update selected master contact on existing person account
        if(String.isNotBlank(selctdOrDeterminedMaster) && String.isNotBlank(context.existingPersonAccount)) {
            accountsToUpdate.add(new Account(
                Id = context.existingPersonAccount,
                Master_Contact__pc = selctdOrDeterminedMaster
            ));

             contactsToUpdate.add(new Contact(
                Id = selctdOrDeterminedMaster,
                Person_Account__c = context.existingPersonAccount,
                Master_Contact__c = NULL,
                Contact_Duplicate_Type__c = 'Master'
            ));
        }
        
        // Handle master contact updates
        if(shouldUpdateMasterContact(selPersonAcc, contactData.masterContact)) {
            updateMasterContactOnSelectedAccount(context, selPersonAcc, contactData.masterContact, accountsToUpdate, contactsToUpdate, duplicateContactsByAccount);
            addDuplicateContactUpdates(duplicateContactsByAccount.get(context.selectedPersonAccount), contactData.masterContact.Id, contactsToUpdate);
             contactsToUpdate.add(new Contact(
                Id = context.conIdInput,
                Person_Account__c = context.selectedPersonAccount
            ));
        } else {
            // Update current to Duplicate
            contactsToUpdate.add(new Contact(
                Id = context.conIdInput,
                Person_Account__c = context.selectedPersonAccount,
                Contact_Duplicate_Type__c = 'Duplicate',
                Master_Contact__c = contactData.masterContact.Id
            ));
        }       
        // Update all duplicate contacts with selected master contact
        addDuplicateContactUpdates(duplicateContactsByAccount.get(context.existingPersonAccount), selctdOrDeterminedMaster, contactsToUpdate);
        
        performBulkUpdates(accountsToUpdate, contactsToUpdate);
    }

    //If user has not selected the master, determine the master from list of duplicates
    private static Id determineMasterContactFromDup(List<Contact> duplicateContacts ){
            Set<Id> contactIds = new Set<Id>();
            for(Contact con : duplicateContacts){
                contactIds.add(con.Id);
            }
            Map<Id, Boolean> contactToPortalMap = ERAPLoginController.queryPortalStatusForContacts(contactIds);
            Contact masterContact = ERAPLoginController.determineMasterContact(duplicateContacts, new Map<Id, Boolean>(), contactToPortalMap);
            return masterContact.Id;

    }
    /*
     * Handle duplicate PA found attach scenario
     */
    private static void handleDuplicatePAFoundAttach(MasterRuleContext context, Account selPersonAcc, Account exstngPersonAcc, ContactMasterData contactData, Map<Id, List<Contact>> duplicateContactsByAccount) {
        List<Account> accountsToUpdate = new List<Account>();
        List<Contact> contactsToUpdate = new List<Contact>();

        // Update master contact on existing person account if needed
        if(shouldUpdateSelectedAccountMaster(selPersonAcc, contactData.masterContact)) {
            contactsToUpdate.add(new Contact(
            Id = context.conIdInput,
            Person_Account__c = context.selectedPersonAccount,
            Contact_Duplicate_Type__c = 'Master',
            Master_Contact__c = null
        ));
            updateSelectedAccountMaster(context, selPersonAcc, exstngPersonAcc, contactData.masterContact, accountsToUpdate, contactsToUpdate, duplicateContactsByAccount);
        }else{
            contactsToUpdate.add(new Contact(
            Id = context.conIdInput,
            Person_Account__c = context.selectedPersonAccount,
            Master_Contact__c = contactData.masterContact.Id

         ));
        }
        
        // Update all duplicates under selected person account
       // addDuplicateContactUpdates(duplicateContactsByAccount.get(context.selectedPersonAccount), context.conIdInput, contactsToUpdate);
        
        performBulkUpdates(accountsToUpdate, contactsToUpdate);
    }

    /*
     * Check if master contact should be updated
     */
    private static Boolean shouldUpdateMasterContact(Account selPersonAcc, Contact masterContact) {
        return selPersonAcc != null && masterContact != null && 
               selPersonAcc.Master_Contact__pc != masterContact.Id;
    }

    /*
     * Check if existing account master should be updated
     */
    private static Boolean shouldUpdateSelectedAccountMaster(Account selPersonAcc, Contact masterContact) {
        return selPersonAcc != null && masterContact != null && 
               selPersonAcc.Master_Contact__pc != masterContact.Id;
    }

    /*
     * Update master contact on selected account
     */
    private static void updateMasterContactOnSelectedAccount(MasterRuleContext context, Account selPersonAcc, Contact masterContact, List<Account> accountsToUpdate, List<Contact> contactsToUpdate, Map<Id, List<Contact>> duplicateContactsByAccount) {
        accountsToUpdate.add(new Account(
            Id = context.selectedPersonAccount,
            Master_Contact__pc = masterContact.Id
        ));
        
        // Update old master contact to Duplicate
        if(selPersonAcc.Master_Contact__pc != null) {
            contactsToUpdate.add(new Contact(
                Id = selPersonAcc.Master_Contact__pc,
                Master_Contact__c = masterContact.Id,
                Person_Account__c = context.selectedPersonAccount,
                Contact_Duplicate_Type__c = 'Duplicate',
                Contact_Match_Type__c = (selPersonAcc.Master_Contact__pr.Contact_Match_Type__c  == 'Unique') ? 'Exact' : selPersonAcc.Master_Contact__pr.Contact_Match_Type__c 

            ));
        }
        
        // Update duplicates under selected person account
       // addDuplicateContactUpdates(duplicateContactsByAccount.get(context.selectedPersonAccount), selPersonAcc.Master_Contact__pc, contactsToUpdate);
    }

    /*
     * Update existing account master
     */
    private static void updateSelectedAccountMaster(MasterRuleContext context, Account selPersonAcc, Account exstngPersonAcc, Contact masterContact, List<Account> accountsToUpdate, List<Contact> contactsToUpdate, Map<Id, List<Contact>> duplicateContactsByAccount) {
        accountsToUpdate.add(new Account(
            Id = context.selectedPersonAccount,
            Master_Contact__pc = masterContact.Id
        ));
        
        // Update selected person account's old master contact to Duplicate
        if(selPersonAcc != null && selPersonAcc.Master_Contact__pc != null) {
            contactsToUpdate.add(new Contact(
                Id = selPersonAcc.Master_Contact__pc,
                Person_Account__c = context.selectedPersonAccount,
                Contact_Duplicate_Type__c = 'Duplicate',
                Master_Contact__c = masterContact.Id,
                Contact_Match_Type__c = (selPersonAcc.Master_Contact__pr.Contact_Match_Type__c  == 'Unique') ? 'Exact' : selPersonAcc.Master_Contact__pr.Contact_Match_Type__c 
            ));
        }
        
        // Update duplicates under selected person account
        addDuplicateContactUpdates(duplicateContactsByAccount.get(context.selectedPersonAccount), masterContact.Id, contactsToUpdate);
    }

    /*
     * Add duplicate contact updates to the list
     */
    private static void addDuplicateContactUpdates(List<Contact> duplicateContacts, Id masterContactId, List<Contact> contactsToUpdate) {
        if(duplicateContacts != null && masterContactId != null) {
            // Create a set of existing contact IDs to avoid duplicates
            Set<Id> existingContactIds = new Set<Id>();
            for (Contact existingContact : contactsToUpdate) {
                if (existingContact.Id != null) {
                    existingContactIds.add(existingContact.Id);
                }
            }
            for(Contact dupContact : duplicateContacts) {
                // Only add if the contact ID is not already in the contactsToUpdate list and not the master contact
                if(dupContact.Id != masterContactId && !existingContactIds.contains(dupContact.Id)){
                    contactsToUpdate.add(new Contact(
                        Id = dupContact.Id,
                        Master_Contact__c = masterContactId
                    ));
                }
            }
        }
    }
}