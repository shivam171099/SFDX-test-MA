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
            conSignList = [SELECT Id, Name, EA_Signed_By__c, EA_Contact__r.Is_HOH__c, EA_Signed_Date__c, EA_Case__c, EA_Contact__c FROM EA_Case_Contact_Junction__c 
                           WHERE EA_Case__c = :caseId AND EA_Contact__r.Contact_Type__c =:CONTACT_TYPE AND EA_Contact__r.Is_HOH__c =false WITH SECURITY_ENFORCED];
                           
            EA_Case_Contact_Junction__c hoh= [SELECT Id, Name, EA_Signed_By__c, EA_Contact__r.Is_HOH__c, EA_Signed_Date__c, EA_Case__c, EA_Contact__c FROM EA_Case_Contact_Junction__c 
                           WHERE EA_Case__c = :caseId AND EA_Contact__r.Contact_Type__c =:CONTACT_TYPE AND EA_Contact__r.Is_HOH__c =TRUE WITH SECURITY_ENFORCED LIMIT 1];
            conSignList.add(hoh);
        }
        return conSignList;
    }
    //Called from Visualforce Component:EA_FamilyMembersInfo
    // List of <Contact> records
    public List<Contact> getFamilyContacts() {
        List<Contact> familyConList = new List<Contact>();
        system.debug('caseId'+caseId);
        if (String.isNotBlank(caseId)) {
            familyConList = [SELECT Id, Name, Contact_Type__c, Birthdate,Is_HOH__c,EA_Grade__c,Age__c, EA_ssn__c,Contact_Gender__c, EA_RelationshipToHeadOfHousehold__c FROM Contact
                             WHERE Case__c = :caseId AND Contact_Type__c =: CONTACT_TYPE AND Is_HOH__c =false WITH SECURITY_ENFORCED];
            
        }
        return familyConList;
    }
    
    //Called from Visualforce Component:EA_LocationFieldsInfo
    // List of <Location> records
    public List<Schema.Location> getLocationFields() {
        List<Schema.Location> locations = new List<Schema.Location>();
        if (String.isNotBlank(caseId)) {
            locations = [SELECT Id, Name, EA_HostPhoneNumber__c, EA_HostOrLandlordName__c, EA_Start_Date__c FROM Location
                         WHERE Case__c = :caseId AND EA_DoYouLiveAtCurrentAddress__c=:ADDRESS_TYPE_CURRENT WITH SECURITY_ENFORCED];
        }
        return locations;
    }
    
    //Called from Visualforce Component:EA_CaseLanguageDisplay
    // List of <Case> records
    public List<Case> getCaseLanguage() {
        List<Case> caseLanguageList = new List<Case>();
        if (String.isNotBlank(caseId)) {
            caseLanguageList = [SELECT Id, Languages__c FROM Case WHERE Id = :caseId WITH SECURITY_ENFORCED];
        }
        return caseLanguageList;
    }
      //Called from Visualforce Component:EA_DisplayFamilyDemographics
    // List of <Contact> records
    public List<Contact> getFamilyDemographics() {
        List<Contact> familyConList = new List<Contact>();
        if (String.isNotBlank(caseId)) {
            // Query contacts with security enforced
            familyConList = [SELECT Id, Name, Contact_Type__c, Birthdate, Is_HOH__c, EA_Grade__c,Age__c,Contact_Gender__c, 
                             EA_RelationshipToHeadOfHousehold__c  FROM Contact WHERE Case__c = :caseId WITH SECURITY_ENFORCED];
            
            for (Contact con : familyConList) {
                // Check and update EA_RelationshipToHeadOfHousehold__c
                if (con.EA_RelationshipToHeadOfHousehold__c == null && con.Is_HOH__c) {
                    con.EA_RelationshipToHeadOfHousehold__c = 'Self';
                }
                
                // Check and update EA_Grade__c
                if (con.EA_Grade__c == null) {
                    con.EA_Grade__c = 'N/A';
                }
            }
        }
        
        return familyConList;
    }
    
    
    /*
** @Method       :  getAssesssmntList
** @DESCRIPTION  :  Method for DHC-3096 Reasonable Accommodation Request Decision.
**                  Called from Visualforce Component: EA_ReasonableAccommodationRequest
** @Author       :  Anshul Goel
*/
    
    public String contactId {get;set;}
    public String AssessmentDecisionType {get;set;}
    public boolean PendingAccomodation {get;set;}
    public String selectedLanguage{get;set;}
    public List<Assessment> finalReasonableAccomodationReq{get;set;}
    
    public List<Assessment> getAssesssmntList(){
        PendingAccomodation = true;
        List<Assessment> AssessmentRecordInfo = new List<Assessment>();
        List<Assessment> reasonableAccomodationReq = new List<Assessment>();
        List<String> deniedReasonableAccomodationReq = new List<String>();
        List<String> approvedReasonableAccomodationReq = new List<String>();  
        if (String.isNotBlank(contactId)) {
            AssessmentRecordInfo = [SELECT Id,Name,EA_RequestedAccommodation__c,EA_AccommodationPending__c,EA_AccommodationPendingExplanation__c,Owner.Name,EA_IfRAdeniedReasonForDenial__c,EA_FinalDecisionType__c,EA_AlternativeAccommodationAcceptedDescr__c  FROM Assessment WHERE EA_ChildAssessmentContactNumber__c =: contactId  WITH SECURITY_ENFORCED];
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
    
    
}