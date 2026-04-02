/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_FamilyMembersController
* @DESCRIPTION  :  Apex class controller for familyMembers info & signature9(US-#3272).
* @AUTHOR       :  Muskan Samal
* @DATE         :  09/09/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Anshul                    09/10/2024                    getAssesssmntList
Muskan                    10/14/2024                    #3272:getCaseLanguage
Muskan                    12/06/2024                    #3759:
Mahesh                    3/12/2025                     # 4236 : Adjust Family Comp Email Templates
Mahesh                    10/30/2025                    Added New method to provide data for Apex Page as part of DHC-4965
Mahesh                    11/01/2025                    Added documeent Extarct methods and Send email method to this class
------------------------------------------------------------------------------------------------------------------------------
*/
public with sharing class EA_FamilyMembersController {
    
    public String caseId { get; set; }
    private static final string CONTACT_TYPE= 'Household';
    private static final string ADDRESS_TYPE_CURRENT= 'Yes';
    
    // Getter method for locationinfo
    public List<Schema.Location> getLocationinfo() {
        return getLocationFields();
    }
    
    
    //Called from Visualforce Component:EA_FamilyMembersSignature
    // List of <EA_Case_Contact_Junction__c> records
    public List<EA_Case_Contact_Junction__c> getFamilyContactSignatures() {
        List<EA_Case_Contact_Junction__c> conSignList = new List<EA_Case_Contact_Junction__c>();
        if (String.isNotBlank(caseId)) {
            Case cs = [SELECT Id, Renters_Contact__c from Case where id =:caseId WITH SECURITY_ENFORCED LIMIT 1]; // Reviw Now Fix: ApexCRUDViolation
            
            //DHC-4077
            if(cs != null && cs.Renters_Contact__c !=null){
                 /*Limit of 49999 added - Added as part of review now fix:Sunitha*/
                conSignList = [SELECT Id, Name, EA_Signed_By__c, EA_Contact__r.Is_HOH__c, EA_Signed_Date__c, EA_Case__c, EA_Contact__c FROM EA_Case_Contact_Junction__c 
                               WHERE EA_Case__c = :caseId AND EA_Contact__c <> :cs.Renters_Contact__c WITH SECURITY_ENFORCED LIMIT 49999];
                EA_Case_Contact_Junction__c hoh= [SELECT Id, Name, EA_Signed_By__c, EA_Contact__r.Is_HOH__c, EA_Signed_Date__c, EA_Case__c, EA_Contact__c FROM EA_Case_Contact_Junction__c 
                                                  WHERE EA_Case__c = :caseId AND EA_Contact__c = :cs.Renters_Contact__c WITH SECURITY_ENFORCED LIMIT 1];
                
                if(conSignList==NULL){
                    conSignList=new List<EA_Case_Contact_Junction__c >(); 
                }
                if(hoh!=null){
                    conSignList.add(hoh);    
                }
            }
            
        }
        return conSignList;
    }
    
    //Called from Visualforce Component:EA_FamilyMembersInfo
    // Updated as part of Family comp changes DHC-4236: Mahesh 
    public List<Case_Family__c> getFamilyContacts() {
        List<Case_Family__c> familyConList = new List<Case_Family__c>();
        if (String.isNotBlank(caseId)) {
             /*Limit of 49999 added - Added as part of review now fix:Sunitha*/
            familyConList = [SELECT Contact__r.Id, Contact__r.Name, Contact__r.Contact_Type__c, Contact__r.Birthdate, Contact__r.Is_HOH__c, Contact__r.EA_Grade__c, Contact__r.Age__c, Contact__r.SSN__c,Contact__r.Contact_Gender__c, Contact__r.EA_RelationshipToHeadOfHousehold__c FROM Case_Family__c
                             WHERE Case__c = :caseId AND Contact__r.Contact_Type__c =: CONTACT_TYPE AND EA_isHOH__c = false AND Status__c != 'Pending' AND Status__c != 'Pending Removal' AND Status__c != 'Denied' AND Status__c != 'Removed'  WITH SECURITY_ENFORCED LIMIT 49999];
            
        }
        return familyConList;
    }
    
    
    //Called from Visualforce Component:EA_LocationFieldsInfo
    // List of <Location> records
    public List<Schema.Location> getLocationFields() {
        List<Schema.Location> locations = new List<Schema.Location>();
        if (String.isNotBlank(caseId)) {
            /*Limit of 49999 added - Added as part of review now fix:Sunitha*/
            locations = [SELECT Id, Name, EA_HostPhoneNumber__c, EA_HostOrLandlordName__c, EA_Start_Date__c FROM Location
                         WHERE Case__c = :caseId AND EA_DoYouLiveAtCurrentAddress__c=:ADDRESS_TYPE_CURRENT WITH SECURITY_ENFORCED LIMIT 49999];
        }
        return locations;
    }
    
    //Called from Visualforce Component:EA_CaseLanguageDisplay
    // List of <Case> records
    public List<Case> getCaseLanguage() {
        List<Case> caseLanguageList = new List<Case>();
        if (String.isNotBlank(caseId)) {
            /*Limit of 49999 added - Added as part of review now fix:Sunitha*/
            caseLanguageList = [SELECT Id, Languages__c FROM Case WHERE Id = :caseId WITH SECURITY_ENFORCED LIMIT 49999];
        }
        return caseLanguageList;
    }
    //Called from Visualforce Component:EA_DisplayFamilyDemographics
    // Updated as part of Family comp changes DHC-4236 : Mahesh
    
    public List<Case_Family__c> getFamilyDemographics(){
        List<Case_Family__c> familyConList = new List<Case_Family__c>();
        if (String.isNotBlank(caseId)) {
            // Query contacts with security enforced
             /*Limit of 49999 added - Added as part of review now fix:Sunitha*/
            familyConList = [SELECT Contact__r.Id, Contact__r.Name, Contact__r.Contact_Type__c, Contact__r.Birthdate, Contact__r.Is_HOH__c, Contact__r.EA_Grade__c, Contact__r.Age__c, Contact__r.Contact_Gender__c, 
                             Contact__r.EA_RelationshipToHeadOfHousehold__c  FROM Case_Family__c WHERE Case__c = :caseId AND Status__c != 'Pending' AND Status__c != 'Pending Removal' AND Status__c != 'Denied' AND Status__c != 'Removed' WITH SECURITY_ENFORCED LIMIT 49999];
            
            for (Case_Family__c con : familyConList) {
                // Check and update EA_RelationshipToHeadOfHousehold__c
                if (con.Contact__r.EA_RelationshipToHeadOfHousehold__c == null && con.Contact__r.Is_HOH__c) {
                    con.Contact__r.EA_RelationshipToHeadOfHousehold__c = 'Self';
                }
                // Check and update EA_Grade__c
                if (con.Contact__r.EA_Grade__c == null) {
                    con.Contact__r.EA_Grade__c = 'N/A';
                }
                
            }
        }
        return familyConList;
    }    
    
    
    /*
** @Method       :  getAssesssmntList
** @DESCRIPTION  :  Method for DHC-3096 Reasonable Accommodation Request Decision.
**					Called from Visualforce Component: EA_ReasonableAccommodationRequest
** @Author       :  Anshul Goel
*/
    
    public String contactId {get;set;}
    public String caseIdVal {get;set;}
    public String AssessmentDecisionType {get;set;}
    public boolean PendingAccomodation {get;set;}
    public String selectedLanguage{get;set;}
    public List<Assessment> finalReasonableAccomodationReq{get;set;}
    
    // DHC-4965 New property for Visit ID - Added for EA_DisplayVisitResult component
    public String visitId {get;set;}
    
    /*Retrieves list of Assessments- Added as part of review now fix:Sunitha */
    public List<Assessment> getAssesssmntList(){
        PendingAccomodation = true;
        List<Assessment> AssessmentRecordInfo = new List<Assessment>();
        List<Assessment> reasonableAccomodationReq = new List<Assessment>();
        List<String> deniedReasonableAccomodationReq = new List<String>();
        List<String> approvedReasonableAccomodationReq = new List<String>();    
        if (String.isNotBlank(contactId)) {
            /*Limit of 49999 added - Added as part of review now fix:Sunitha*/
            AssessmentRecordInfo = [SELECT Id,Name,EA_RequestedAccommodation__c,EA_AccommodationPending__c,EA_AccommodationPendingExplanation__c,Owner.Name,EA_IfRAdeniedReasonForDenial__c,EA_FinalDecisionType__c,EA_AlternativeAccommodationAcceptedDescr__c  FROM Assessment WHERE EA_ChildAssessmentContactNumber__c =: contactId AND EA_ChildAssessmentCaseNumber__c =:caseIdVal AND EA_RAdecisionNoticeFlag__c = FALSE  WITH SECURITY_ENFORCED LIMIT 49999];
        }
        String reasonableReq;
        for(Assessment assmnt: AssessmentRecordInfo){
            If(assmnt.EA_AccommodationPending__c == 'Yes'){
                PendingAccomodation = false;
            }
            Assessment assessmentRecs = new Assessment();
            if(assmnt.EA_RequestedAccommodation__c.contains('A request for a service animal or support animal')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Demann pou yon Bèt Sèvis oswa Bèt Sipò.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Uma solicitação de um animal de serviço ou de apoio.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Solicitud de un animal de servicio o animal de apoyo.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'Un pididu di un animal di sirvisu ô di apoiu.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
                
            }
            else if(assmnt.EA_RequestedAccommodation__c.contains('A request related to communication')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Yon Demann ki gen rapò ak Kominikasyon.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Uma solicitação relacionada à comunicação.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Solicitud relacionada con la comunicación.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'Un pididu rilasionadu ku kumunikason.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            else if(assmnt.EA_RequestedAccommodation__c.contains('I am asking to be placed in a certain type of shelter due to a disability.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen mande pou yo mete m nan yon sèten kalite chèltè akòz yon andikap.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Estou pedindo para ser colocado em um determinado tipo de abrigo devido a uma deficiência.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Solicito una colocación en un determinado tipo de refugio debido a una discapacidad.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ sta pidi pa podu na un ditirminadu tipu di abrigo pamodi un difisiensia.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I have special diet needs.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen gen bezwen rejim alimantè espesyal. Mwen bezwen aksè a yon espas pou kwit manje, oswa lè siplemantè pou kwit manje, pou swiv rejim espesyal mwen an.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Tenho necessidades alimentares especiais. Preciso ter acesso a um espaço para cozinhar ou de tempo extra para cozinhar, para seguir minha dieta especial.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Tengo necesidades alimenticias especiales. Necesito acceso a un espacio para cocinar, o tiempo extra para cocinar, para seguir mi alimentación especial.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ ten nisisidadis di dieta spisial. N’ mesti di asesu un spasu pa kuzinha, ô di tenpu extra pa kuzinha, pa kunpri nha dieta spisial.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I lost my housing for a reason that usually would not qualify for the EA program.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen pèdi lojman mwen pou yon rezon ki anjeneral pa ta kalifye pou pwogram EA a. Rezon ki fè mwen pèdi lojman mwen an te gen rapò ak andikap mwen.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Perdi minha moradia por um motivo que normalmente não me qualificaria para o programa EA.  O motivo da perda da minha moradia está relacionado à minha deficiência.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Perdí mi vivienda por una razón que comúnmente no calificaría para el programa EA.  La razón por la que perdí mi vivienda estaba relacionada con mi discapacidad.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ perdi nha kaza pa un motivu ki normalmenti ka ta kualifika pa programa EA.  Motivu ki N’ perdi nha kaza sta rilasionadu ku nha difisiensia.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I need a change to the shelter curfew rules.')){
                
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen bezwen yon chanjman nan règ kouvrefe chèltè a. Akòz andikap mwen, mwen bezwen kite byen bonè nan maten oswa retounen byen ta nan nwit.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Preciso de uma mudança nas regras de toque de recolher do abrigo.  Devido à minha deficiência, preciso sair de manhã cedo ou voltar tarde da noite.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Necesito una modificación en las reglas de restricción horaria del refugio.  Debido a mi discapacidad, necesito salir temprano en la mañana o regresar tarde en la noche.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ mesti di un mudansa pa ora di entrada obrigatóriu di abrigo.  Pamodi nha difisiensia, N’ ten ki sai di manhã sedu ô volta tardi di noti.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            else if(assmnt.EA_RequestedAccommodation__c.contains('I need a personal care assistant')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen bezwen asistan swen pèsonèl.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Preciso de um assistente de cuidados pessoais.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Necesito un asistente de cuidado personal (PCA).';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ mesti di un asistenti di kuidadus pisual.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I need a room big enough to fit my medical equipment.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen bezwen yon chanm ki gran ase pou pran ekipman medikal mwen yo.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Preciso de um quarto grande o suficiente para colocar meus equipamentos médicos.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Necesito una habitación lo suficientemente grande como para que quepa mi equipo médico.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ mesti di un kuartu grandi sufisientimenti pa poi nha ikipamentu médiku.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I need a unit with special features')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen bezwen yon inite ki gen karakteristik espesyal.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Preciso de uma unidade com recursos especiais.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Necesito una unidad con características especiales.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ mesti di un unidadi ku karaterístikas spisial.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I need to be in a shelter where I do not share space with families.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen bezwen nan yon chèltè kote mwen pa pataje espas ak fanmi yo.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Preciso ficar em um abrigo onde não compartilhe espaço com outras famílias.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Necesito estar en un refugio donde no comparta espacio con otras familias.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ mesti di sta na un abrigo undi N’ ka ta partilha spasu ku famílias.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I need to live near a certain area or location due to a disability.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen bezwen viv tou pre yon sèten zòn oswa kote akòz yon andikap.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Preciso morar perto de uma determinada área ou local devido a uma deficiência.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Necesito vivir cerca de un área o lugar determinado debido a una discapacidad.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ mesti di vivi pertu di un ditirminadu área ô lokal pamodi un difisiensia.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('I take medication that must be kept cold.')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Mwen pran medikaman ki dwe konsève nan frèt. Mwen bezwen yon espas refrijere pou kenbe medikaman mwen yo.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Tomo medicamentos que devem ser mantidos refrigerados. Preciso de um espaço refrigerado para guardar meus medicamentos.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Recibo medicamentos que deben mantenerse fríos. Necesito un espacio refrigerado para conservarlos.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'N’ ta toma ramedi ki devi sta na friu. N’ mesti di un spasu rifirigeradu pa guarda nhas ramedi.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
            
            else if(assmnt.EA_RequestedAccommodation__c.contains('Other accommodation')){
                if(selectedLanguage == 'ht'){
                    reasonableReq = 'Lòt Aranjman.';
                }
                else if(selectedLanguage == 'pt_PT'){
                    reasonableReq = 'Outra acomodação.';
                }
                else if(selectedLanguage == 'es'){
                    reasonableReq = 'Otras adaptaciones.';
                }
                else if(selectedLanguage == 'pt_BR'){
                    reasonableReq = 'Otus akumodason.';
                }
                assessmentRecs.EA_RequestedAccommodation__c  = reasonableReq;
                assessmentRecs.EA_FinalDecisionType__c = assmnt.EA_FinalDecisionType__c;
                assessmentRecs.EA_IfRAdeniedReasonForDenial__c = assmnt.EA_IfRAdeniedReasonForDenial__c;
                reasonableAccomodationReq.add(assessmentRecs);
            }
        }
        FinalReasonableAccomodationReq = ReasonableAccomodationReq;
        
        return AssessmentRecordInfo;
    }
    
    /* DHC-4965 Start
    ** @Method       :  getFailedAssessmentIndicators
    ** @DESCRIPTION  :  method to retrieve both Text/Number fields (from InspectionAssessmentInd) and Picklist/Multiselect fields (from AssessmentIndValue)
    **                  Called from Visualforce Component: EA_DisplayVisitResult
    ** @Author       :  Mahesh DHC-4965 
    */
    /*
    public List<FailedIndicatorWrapper> getFailedAssessmentIndicators() {
        List<FailedIndicatorWrapper> wrapperList = new List<FailedIndicatorWrapper>();
        
        if (String.isNotBlank(visitId)) {
            try {
                // Query InspectionAssessmentInd for all failed indicators
                List<InspectionAssessmentInd> failedInspections = [SELECT Id, Name, AssessmentTask.Name, AssessmentIndDefinition.Name, 
                                                                         AssessmentIndDefinition.DataType, TextFieldResponse, NumberFieldResponse, Result  
                                                                  FROM InspectionAssessmentInd 
                                                                  WHERE Visit__c = :visitId AND Result = 'Fail' AND AssessmentTask.Name <> 'Disposition Details' 
                                                                  WITH SECURITY_ENFORCED 
                                                                  ORDER BY AssessmentIndDefinition.Name ASC 
                                                                  LIMIT 49999];
                
                //  Collect all SourceObjectIds first to avoid SOQL-in-loop
                Set<Id> sourceObjectIds = new Set<Id>();
                for (InspectionAssessmentInd inspection : failedInspections) {
                    sourceObjectIds.add(inspection.Id);
                }
                
                // Single bulk query for all AssessmentIndValue records 
                Map<Id, List<AssessmentIndValue>> picklistValuesBySourceId = new Map<Id, List<AssessmentIndValue>>();
                if (!sourceObjectIds.isEmpty()) {
                    List<AssessmentIndValue> allPicklistValues = [SELECT AssessmentIndDefinedValue.Value, SourceObjectId
                                                                 FROM AssessmentIndValue 
                                                                 WHERE Visit__c = :visitId AND Assessment_Question_Status__c = 'Fail' 
                                                                 AND SourceObjectId IN :sourceObjectIds
                                                                 LIMIT 49999];
                    
                    // Group AssessmentIndValue records by SourceObjectId for efficient lookup
                    for (AssessmentIndValue picklistValue : allPicklistValues) {
                        if (!picklistValuesBySourceId.containsKey(picklistValue.SourceObjectId)) {
                            picklistValuesBySourceId.put(picklistValue.SourceObjectId, new List<AssessmentIndValue>());
                        }
                        picklistValuesBySourceId.get(picklistValue.SourceObjectId).add(picklistValue);
                    }
                }
                
                // Use Map to group by question key to eliminate duplicates (especially for multiselect picklists)
                Map<String, FailedIndicatorWrapper> wrapperMap = new Map<String, FailedIndicatorWrapper>();

                // Process each record with duplicate elimination
                for (InspectionAssessmentInd inspection : failedInspections) {
                    // Create unique key for grouping (Task + Definition Name)
                    String questionKey = inspection.AssessmentTask.Name + '|' + inspection.AssessmentIndDefinition.Name; 
                    // Get or create wrapper for this question
                    FailedIndicatorWrapper wrapper;
                    if (wrapperMap.containsKey(questionKey)) {
                        wrapper = wrapperMap.get(questionKey);
                    } else {
                        wrapper = new FailedIndicatorWrapper();
                        wrapper.assessmentTaskName = inspection.AssessmentTask.Name;
                        wrapper.assessmentIndDefinitionName = inspection.AssessmentIndDefinition.Name;
                        wrapper.result = inspection.Result;
                        wrapper.fieldType = inspection.AssessmentIndDefinition.DataType;
                        wrapper.sourceObjectId = inspection.Id;
                        wrapperMap.put(questionKey, wrapper);
                    }
                    
                    // Simple inline logic - check both fields for any value
                    String value = '';
                    if (String.isNotBlank(inspection.TextFieldResponse)) {
                        value = inspection.TextFieldResponse;
                    } else if (inspection.NumberFieldResponse != null) {
                        value = String.valueOf(inspection.NumberFieldResponse);
                    }
                    
                    // If we found a value, add it. If not, check for picklist values using pre-loaded Map
                    if (String.isNotBlank(value)) {
                        // Avoid duplicate values within same question
                        if (!wrapper.values.contains(value)) {
                            wrapper.values.add(value);
                        }
                    } else {
                        // Use pre-loaded Map instead of SOQL query - FIXES SOQL-IN-LOOP VIOLATION
                        List<AssessmentIndValue> picklistValues = picklistValuesBySourceId.get(inspection.Id);
                        if (picklistValues != null) {
                            for (AssessmentIndValue picklistValue : picklistValues) {
                                if (String.isNotBlank(picklistValue.AssessmentIndDefinedValue.Value)) {
                                    // Avoid duplicate values within same question
                                    if (!wrapper.values.contains(picklistValue.AssessmentIndDefinedValue.Value)) {
                                        wrapper.values.add(picklistValue.AssessmentIndDefinedValue.Value);
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Convert map values to list, filtering out empty wrappers
                for (FailedIndicatorWrapper wrapper : wrapperMap.values()) {
                    if (!wrapper.values.isEmpty()) {
                        wrapperList.add(wrapper);
                    }
                }
                
            } catch (Exception e) {
                CreateLogMessage.logMessageRecord('EA_FamilyMembersController', 'getFailedAssessmentIndicators', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            }
        }
        
        return wrapperList;
    }
    */
    
    /*
    ** @Method       :  getDispositionDetails
    ** @DESCRIPTION  :  Method to retrieve disposition details for a specific visit.
    **                  Called from Visualforce Component: EA_DisplayDispositionDetails
    ** @Author       :  Mahesh DHC-4965
    */
    /*
    public FailedIndicatorWrapper getDispositionDetails() {
        if (String.isBlank(visitId)) {
            return new FailedIndicatorWrapper();
        }
        FailedIndicatorWrapper wrapper = new FailedIndicatorWrapper();
        
        try {
            // Query 1: Notes for Coordinator - single record, order by CreatedDate ASC
            List<InspectionAssessmentInd> notesRecords = [SELECT Id, TextFieldResponse FROM InspectionAssessmentInd WHERE Visit__c = :visitId 
                                                        AND AssessmentTask.Name = 'Disposition Details' AND TextFieldResponse != NULL 
                                                        WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC  
                                                        LIMIT 1];
            
            if (!notesRecords.isEmpty()) {
                wrapper.notesForCoordinator = notesRecords[0].TextFieldResponse;
            }
            
            //  Combined query for both Final Disposition and Additional Findings
            List<AssessmentIndValue> combinedRecords = [SELECT Id, AssessmentIndDefinedValue.AssessmentIndicatorDefinition.Name,
                                                              AssessmentIndDefinedValue.Value
                                                       FROM AssessmentIndValue 
                                                       WHERE Visit__c = :visitId 
                                                       AND Assessment_Task__r.Name = 'Disposition Details' 
                                                       AND AssessmentIndDefinedValue.AssessmentIndicatorDefinition.Name IN ('Final Disposition of this Inspection', 'Additional Findings')
                                                       WITH SECURITY_ENFORCED 
                                                       LIMIT 49999];
                                                       
            Set<String> finalDispositionValues = new Set<String>();
            Set<String> additionalFindingsValues = new Set<String>();
            
            // Single loop to process both types - OPTIMIZATION: Reduced processing overhead
            for (AssessmentIndValue record : combinedRecords) {
                if (String.isNotBlank(record.AssessmentIndDefinedValue.Value)) {
                    if (record.AssessmentIndDefinedValue.AssessmentIndicatorDefinition.Name == 'Final Disposition of this Inspection') {
                        finalDispositionValues.add(record.AssessmentIndDefinedValue.Value);
                    } else if (record.AssessmentIndDefinedValue.AssessmentIndicatorDefinition.Name == 'Additional Findings') {
                        additionalFindingsValues.add(record.AssessmentIndDefinedValue.Value);
                    }
                }
            }
            
            // Convert Sets to comma-separated strings
            wrapper.finalDisposition = String.join(new List<String>(finalDispositionValues), ', ');
            wrapper.additionalFindings = String.join(new List<String>(additionalFindingsValues), ', ');
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('EA_FamilyMembersController', 'getDispositionDetails', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            // Return wrapper with empty strings (already initialized)
        }
        
        return wrapper;
    }
    
    */
    
    /*
    ** @Method       :  sendInspectionEmail
    ** @DESCRIPTION  :  Invocable method to send inspection completion email (attachments removed)          
    ** @Author       :  Mahesh - Inspection email implementation 
    */
    /*
    @InvocableMethod(label='Send Inspection Email' description='Sends inspection completion email')
    public static void sendInspectionEmail(List<Id> visitIds) {
        
        try {
            if (visitIds == null || visitIds.isEmpty()) {
                return;
            }
            
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            String emailTemplate = 'EA_Inspections_Completion_Notice';
            
            // Query for OrgWideEmailAddress
            OrgWideEmailAddress oweaList = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :Label.EA_OrgWideEmailAddress LIMIT 1];
            
            // Query for EmailTemplate
            EmailTemplate emailTemp = [SELECT Id, Subject, Body FROM EmailTemplate WHERE DeveloperName = :emailTemplate LIMIT 1];
            
            // Query Visit records with Provider recipient fieldse
            List<Visit> visitRecords = [SELECT Id, 
                                              Provider__r.EA_Inspection_Provider_Contact_1__c,
                                              Provider__r.EA_Inspection_Provider_Contact_2__c,
                                              Provider__r.EA_Inspection_Provider_Contact_3__c,
                                              Provider__r.EA_Inspection_Provider_Contact_4__c,
                                              Provider__r.EA_Inspection_Provider_Contact_5__c,
                                              Provider__r.EA_Inspection_Provider_Contact_6__c,
                                              Provider__r.EA_Inspection_Provider_Contact_7__c,
                                              Provider__r.EA_Regional_Director_Contact__r.Email,
                                              Provider__r.EA_Contract_Manager__r.Email,
                                              Visitor.Email,
                                              Provider__r.Name
                                       FROM Visit 
                                       WHERE Id IN :visitIds 
                                       WITH USER_MODE
                                       LIMIT 1]; // Fixed Review Now : ApexCRUDViolation
            
            if (visitRecords != null && !visitRecords.isEmpty() && oweaList != null && emailTemp != null) {
                Visit visitRecord = visitRecords[0];
                
                // Create email message
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setWhatId(visitRecord.Id);
                mail.setOrgWideEmailAddressId(oweaList.Id);
                mail.setTemplateId(emailTemp.Id);
                mail.setTreatTargetObjectAsRecipient(false);
                mail.setSaveAsActivity(false);
                Id targetObjectId = UserInfo.getUserId(); // Default fallback
                
                if (visitRecord.Provider__r.EA_Regional_Director_Contact__r.Email != null) {
                    // Try to use Regional Director as target for merge fields
                    List<User> targetUsers = [SELECT Id FROM User WHERE Email = :visitRecord.Provider__r.EA_Regional_Director_Contact__r.Email AND IsActive = true LIMIT 1];
                    if (!targetUsers.isEmpty()) {
                        targetObjectId = targetUsers[0].Id;
                    }
                }
                
                // Always set a targetObjectId (required for email templates)
                mail.setTargetObjectId(targetObjectId);
                
                // Build TO addresses list - Inspection Provider Contact emails
                List<String> toAddresses = new List<String>();
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_1__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_1__c);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_2__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_2__c);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_3__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_3__c);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_4__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_4__c);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_5__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_5__c);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_6__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_6__c);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Inspection_Provider_Contact_7__c)) {
                    toAddresses.add(visitRecord.Provider__r.EA_Inspection_Provider_Contact_7__c);
                }
                
                // Validation: Ensure at least one inspection provider contact email exists before sending
                if (toAddresses.isEmpty()) {
                    return; // Exit if no inspection provider contact emails are available
                }
                
                // Build CC addresses list
                List<String> ccAddresses = new List<String>();
                
                // Add Alberto's email from custom label
                if (String.isNotBlank(System.Label.EA_AlbertoEmail)) {
                    ccAddresses.add(System.Label.EA_AlbertoEmail);
                }
                
                if (String.isNotBlank(visitRecord.Provider__r.EA_Regional_Director_Contact__r.Email)) {
                    ccAddresses.add(visitRecord.Provider__r.EA_Regional_Director_Contact__r.Email);
                }
                if (String.isNotBlank(visitRecord.Provider__r.EA_Contract_Manager__r.Email)) {
                    ccAddresses.add(visitRecord.Provider__r.EA_Contract_Manager__r.Email);
                }
                if (String.isNotBlank(visitRecord.Visitor.Email)) {
                    ccAddresses.add(visitRecord.Visitor.Email);
                }
                
                // Set email addresses
                if (!toAddresses.isEmpty()) {
                    mail.setToAddresses(toAddresses);
                }
                if (!ccAddresses.isEmpty()) {
                    mail.setCcAddresses(ccAddresses);
                }
                
                emailList.add(mail);
            }
            
            // Send emails
            if (!emailList.isEmpty()) {
                Messaging.sendEmail(emailList);
            }
            
        } catch (Exception excp) {
            CreateLogMessage.logMessageRecord('EA_FamilyMembersController', 'sendInspectionEmail', excp.getMessage() + '>>Line No.' + excp.getLineNumber(), 'ERROR');
        }
    }
    /*
    /**
     * @description Unified wrapper class to hold both failed indicator data and disposition details data
     * @author Mahesh
     * @since DHC-4965
     * 
     */
    /*
    public class FailedIndicatorWrapper {
        public String assessmentTaskName {get; set;}
        public String assessmentIndDefinitionName {get; set;}
        public String result {get; set;}
        public String fieldType {get; set;}
        public List<String> values {get; set;}
        public String sourceObjectId {get; set;}
        public String notesForCoordinator {get; set;}
        public String finalDisposition {get; set;}
        public String additionalFindings {get; set;}

         // Enhanced constructor that initializes all fields for backward compatibility
        public FailedIndicatorWrapper() {
            this.values = new List<String>();
            // Initialize disposition fields to empty strings (matches original DispositionDetailsWrapper behavior)
            this.notesForCoordinator = '';
            this.finalDisposition = '';
            this.additionalFindings = '';
        }
    }
    */
    
    // DHC-4965 End
   
}