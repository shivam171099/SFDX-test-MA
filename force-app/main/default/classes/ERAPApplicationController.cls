/**
 * @description Global controller class for Emergency Rental Assistance Program (ERAP) applications
 * Implements VlocityOpenInterface and Callable interfaces for OmniStudio integration
 * Handles document management, case processing, AMI calculations, and ID.me integration
 *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
global with sharing class ERAPApplicationController implements omnistudio.VlocityOpenInterface , callable
{
    public static final String  classname ='ERAPApplicationController';
    public static final String errorType ='Error';

     /**
     * @description Entry point for callable interface implementation
     * @param action String - The method name to invoke
     * @param args Map<String, Object> - Arguments containing input, output, and options maps
     * @return Object - Result from invokeMethod call
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public Object call(String action, Map<String, Object> args) {
    Map<String, Object> input = (Map<String, Object>)args.get('input');
    Map<String, Object> output = (Map<String, Object>)args.get('output');
    Map<String, Object> options = (Map<String, Object>)args.get('options');

    return invokeMethod(action, input, output, options);
    }
    
     /**
     * @description Main method dispatcher that routes calls to appropriate handler methods
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        
        if(methodName.equals('apptype')) {
            try{
                getAccountType(input, output, options);
            }catch(Exception ex){
                CreateLogMessage.logMessageRecord('getAccountType', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
            
        } 
        
        if(methodName.equals('renterappstatus')) {
            try{
                getTenantAppStatus(input, output, options);
            }catch(Exception ex){
                CreateLogMessage.logMessageRecord('getTenantAppStatus', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        else if(methodName.equals('upddocdesc')) {
            try{
                updateDocumentTitle(input, output, options);
            }Catch(Exception ex){
                CreateLogMessage.logMessageRecord('updateDocumentTitle', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            } 
        }
        else if(methodName.equals('getUploadedDocs')) {
            try{
                getUploadedDocs(input, output, options);
            }Catch(Exception ex){
                CreateLogMessage.logMessageRecord('getUploadedDocs', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        else if(methodName.equals('getUploadedDocsLandlord')) {
            try{
                getUploadedDocsLandlord(input, output, options);
            }Catch(Exception ex){
                CreateLogMessage.logMessageRecord('getUploadedDocsLandlord', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        else if(methodName.equals('updateLoginDetails')) {
            try{
                updateLoginDetails(input,output,options);}
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        
        if(methodName.equals('convertCaseContact')) {
            try{
                createCaseContact(input,output,options);}
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        
        if(methodName.equals('getUploadedRADocs')) {
            try{
                getUploadedRADocs(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        
        /* if(methodName.equals('updateCaseOnAnonymousDocUpload')) {
        try{
        updateCaseOnAnonymousDocUpload(input,output,options);}
        catch(Exception ex){
        CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
        }
        }*/
        
        if(methodName.equals('getTenantDataForIdMe')) {
            try{
                getTenantDataForIdMe(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        
        if(methodName.equals('getCustomLabelsValuesHomeBase')) {
            try{
                getCustomLabelsValuesHomeBase(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        
        if(methodName.equals('getCustomLabelsValuesNonHomeBase')) {
            try{
                getCustomLabelsValuesNonHomeBase(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        
        if(methodName.equals('getCustomLabelsValuesLandlord')) {
            try{
                getCustomLabelsValuesLandlord(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        if(methodName.equals('createTask')) {
            try{
                createTask(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        if(methodName.equals('getValuesCasesNumber')) {
            try{
                getValuesCasesNumber(input,output,options);
            }
            catch(Exception ex){
                CreateLogMessage.logMessageRecord(methodName, classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        }
        return true;
    }
     /**
     * @description Dynamically generates SOQL query string for any SObject
     * @param objectName String - Name of the SObject to query
     * @return String - Complete SOQL query with all creatable and accessible fields
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/    
    public static string getObjectQuery(string objectName){
        Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
        List<String> fields = new List<String>();
        if (fMap != null){
            for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                if (fd.isCreateable() && fd.isAccessible()){ // field is creatable
                    fields.add(fd.getName());
                }
            }
        }
        String soql = 'select ' + String.join(fields, ',')
            + ' from ' + objectName;
        return soql; 
    }  
    
    /**
     * @description Retrieves the account type for the current user
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getAccountType(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        User usr = [Select Account.Type From User Where Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
        output.put('type',usr.Account.Type);
        output.put('tyadrVal',true);            
    }
    
     /**
     * @description Updates user login information by triggering UserLoginInfo flow
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void updateLoginDetails(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String, Object> Params = new Map<String, Object>();
        String caseId = String.valueof(input.get('CaseId'));
        if(caseId != null){
            Params.put('CaseId',caseId);           
            Flow.Interview.UserLoginInfo userLoginInfoFlow = new Flow.Interview.UserLoginInfo(Params);
            userLoginInfoFlow.start();                       
        }
        
        // Addded for EA Shelter as part of DHC-2911
        String contactId = String.valueof(input.get('ContactId'));
        if(contactId != null && caseId == null){
            Params.put('ContactId',contactId);           
            Flow.Interview.UserLoginInfo userLoginInfoFlow = new Flow.Interview.UserLoginInfo(Params);
            userLoginInfoFlow.start(); 
        }
        //DHC-2911 ends
    }
    
     /**
     * @description Creates case and contact records from prescreen data
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void createCaseContact(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        
        Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
        String LOIcaseId = String.valueof(input.get('LOIcid'));
        if(checkEligibility(LOIcaseId)){
            if(String.valueof(input.get('isApplyForAssistance')) == 'Yes'){ // For Converted Application Create & Edit
                Case[] csLOILst = database.query(getObjectQuery('Case') + ' Where id= \'' +String.escapeSingleQuotes(LOIcaseId) +'\' LIMIT 50000');
                
                if( csLOILst.size() > 0){ // to avoid duplicate clone
                    Case csObjConverted = csLOILst[0].clone(false,false,false,false);
                    csObjConverted.Status = 'Draft';
                    csObjConverted.RecordtypeId = CaseAppRTId; //TBC
                    csObjConverted.Program_Type__c = 'RAFT'; //TBC
                    csObjConverted.LOI_Case_Id__c = LOIcaseId;
                    csObjConverted.Date_Draft__c = Date.today();
                    csObjConverted.Landlord_or_Property_you_are_moving_to__c = 'Yes';
                    csObjConverted.ParentId = null;
                    csObjConverted.OwnerId = userinfo.getuserid();
                    csObjConverted.Case_Manager__c = null;
                    csObjConverted.Landlord_Contact__c= null;
                    csObjConverted.Signature_Date__c = null;
                    csObjConverted.Sent_Back_to_Draft_Date__c = null;
                    csObjConverted.Person_Account__c = null;
                    
                 //Explicitly setting fields to NULL to prevent mapping from parent LOI case(DHC-4079)
                csObjConverted.Step_3_Status__c = null;
                csObjConverted.Step_2_Status__c = null;
                csObjConverted.Step_1_Status__c = null;
                    
                    Schema.DescribeSObjectResult caseObjAccessCheck = Case.sObjectType.getDescribe();
                    if(Schema.sObjectType.Case.isCreateable()){
                        insert csObjConverted;
                        try {
                            CreateLogMessage.logMessageRecord('csObjConverted', 'csObjConverted', JSON.serialize(csObjConverted), 'Info');
                        } catch(Exception ex){
                            CreateLogMessage.logMessageRecord('ERAPApplicationController', 'createCaseContact', ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
                        }
                    } 
                    Output.put('cid', csObjConverted.id);
                    Output.put('ContextId', csObjConverted.id);
                    
                    case caseLOI = new case(id = LOIcaseId);
                    caseLOI.ParentId = csObjConverted.Id;
                    if(Schema.sObjectType.Case.isUpdateable()){
                        update caseLOI;
                    }
                    
                }
                else if ( csLOILst.size() > 0 && csLOILst[0].ParentId != null ){
                    Output.put('cid', csLOILst[0].ParentId);
                    Output.put('ContextId', csLOILst[0].ParentId);
                }
                
                
            }
            
        }
        else{
            output.put('alreadyActiveCase', 'Yes');
        }
        
    }
    
     /**
     * @description Checks if LOI case is eligible for conversion to application case
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static Boolean checkEligibility(String LOIcaseId){
        List<Case> lstCaseActivate = [SELECT Id,
                                      (SELECT Id from Cases WHERE Id=: LOIcaseId AND isLOIEligible__c = 'Yes' AND RecordType.DeveloperName = 'Letter_of_Intent' LIMIT 1)
                                      FROM Case
                                      WHERE LOI_Case_Id__c =: LOIcaseId AND IsClosed = false AND Is_Converted_LOI__c = true WITH SECURITY_ENFORCED LIMIT 1];
        if(!lstCaseActivate.isEmpty()){
            return false;
        }
        return true;
    }
    
     /**
     * @description Retrieves uploaded documents for landlord applications
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getUploadedDocsLandlord(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String,List<Object>> filesMap = new Map<String,List<Object>>();
        
        List<Object> files1 = new List<Object>();
        List<Object> files2 = new List<Object>();
        //Aleena_CR-DHC-1719_Doc_Upload
        List<Object> filesRentShare = new List<Object>();
        List<Object> filesOther = new List<Object>();
        //Aleena_CR-DHC-1719_Doc_Upload
        String caseId = String.valueOf(options.get('cid'));
        if(!String.isEmpty(caseId)) { 
            List<ContentDocumentLink> contentDocumentLink  = new List<ContentDocumentLink>();
            contentDocumentLink  = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink  Where LinkedEntityId=:caseId WITH SECURITY_ENFORCED LIMIT 50000 ];//added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix
            List<String> docIds = new List<String>();
            for(ContentDocumentLink contentDocumentLinkObj: contentDocumentLink) {
                docIds.add(contentDocumentLinkObj.ContentDocumentId);
            }
            List<ContentVersion> contentVersion  = [SELECT Title, FileExtension, ContentDocumentId, Id, ContentSize,CreatedDate FROM ContentVersion 
                                                    Where ContentDocumentId=:docIds WITH SECURITY_ENFORCED LIMIT 50000]; //added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix
            
            List<Object> fileuploads = null;
            Map<String,Object> uploadFiles = new Map<String,Object>();
            Map<String,Object> fileAttributes = null;
            
            for(ContentVersion contentVersionObj : contentVersion){
                fileAttributes = new Map<String,Object>();
                fileuploads = new List<Object>(); 
                //fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title+'.'+contentVersionObj.FileExtension);
                fileAttributes.put('size', contentVersionObj.ContentSize);
                fileAttributes.put('vId', contentVersionObj.Id);
                fileAttributes.put('isFileUploaded', false);
                fileAttributes.put('UploadedOn', contentVersionObj.CreatedDate.format('MM-dd-yyyy'));
                //fileAttributes.put('filename', contentVersionObj.Title+'.'+contentVersionObj.FileExtension);
                fileAttributes.put('data', contentVersionObj.ContentDocumentId); 
                if(contentVersionObj.Title.contains('VerificationOfCurrentHousing')){
                    fileAttributes.put('deleteLabel','Delete'+contentVersionObj.Title.replace('VerificationOfCurrentHousing-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('VerificationOfCurrentHousing-','')+'.'+contentVersionObj.FileExtension);
                    files1.add(fileAttributes); 
                } else if(contentVersionObj.Title.contains('OtherSupporting')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('OtherSupporting-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('OtherSupporting-','')+'.'+contentVersionObj.FileExtension);
                    files2.add(fileAttributes); 
                }
                //Aleena_CR-DHC-1719_Doc_Upload
                else if(contentVersionObj.Title.contains('RentShareLetter')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('RentShareLetter-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('RentShareLetter-','')+'.'+contentVersionObj.FileExtension);
                    filesRentShare.add(fileAttributes); 
                }
                else if(contentVersionObj.Title.contains('Other')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('Other-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('Other-','')+'.'+contentVersionObj.FileExtension);
                    filesOther.add(fileAttributes); 
                }
                //Aleena_CR-DHC-1719_Doc_Upload
            } 
        }      
        output.put('VerificationOfCurrentHousing_Files', files1);
        output.put('OtherSupporting_Files', files2);
        //Aleena_CR-DHC-1719_Doc_Upload
        output.put('RentShareLetter_Files', filesRentShare);
        output.put('Other_Files', filesOther);
        //Aleena_CR-DHC-1719_Doc_Upload
        //System.debug('Upload Json Values +++' + json.serialize(output));
    }
     /**
     * @description Retrieves uploaded documents for tenant applications
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getUploadedDocs(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String,List<Object>> filesMap = new Map<String,List<Object>>();
        
        List<Object> files1 = new List<Object>();
        List<Object> files2 = new List<Object>();
        List<Object> files3 = new List<Object>();
        List<Object> files4 = new List<Object>();
        List<Object> files5 = new List<Object>();
        List<Object> files6 = new List<Object>();
        List<Object> files7 = new List<Object>();
        List<Object> files8 = new List<Object>();
        List<Object> files9 = new List<Object>();
        List<Object> files10 = new List<Object>();
        List<Object> files11 = new List<Object>();
        List<Object> files12 = new List<Object>();
        List<Object> files13 = new List<Object>();
        List<Object> files14 = new List<Object>();
        List<Object> files15 = new List<Object>();
        List<Object> files16 = new List<Object>();
        List<Object> files17 = new List<Object>();
        List<Object> files18 = new List<Object>();
        List<Object> files19 = new List<Object>();
        List<Object> files20 = new List<Object>();
        List<Object> files21 = new List<Object>();
        List<Object> files22 = new List<Object>();
        List<Object> files23 = new List<Object>();
        List<Object> files24 = new List<Object>();
        List<Object> files25 = new List<Object>();
        List<Object> files26 = new List<Object>();
        List<Object> files27 = new List<Object>();
        List<Object> files28 = new List<Object>();
        List<Object> files29 = new List<Object>();
        List<Object> files30 = new List<Object>();
        
        String caseId = String.valueOf(options.get('CaseId'));
        String rentersContactId = String.valueOf(options.get('RentersContactId')); //Added as part of DHC-4790
        if(!String.isEmpty(caseId) || !String.isEmpty(rentersContactId)) { //Added OR condition as part of DHC-4790
            List<ContentDocumentLink> contentDocumentLink  = new List<ContentDocumentLink>();
            contentDocumentLink  = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink  Where LinkedEntityId=:caseId OR LinkedEntityId =:rentersContactId WITH SECURITY_ENFORCED LIMIT 50000]; //added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix
            List<String> docIds = new List<String>();
            for(ContentDocumentLink contentDocumentLinkObj: contentDocumentLink) {
                docIds.add(contentDocumentLinkObj.ContentDocumentId);
            }
            List<ContentVersion> contentVersion  = [SELECT Title, FileExtension, ContentDocumentId, Id, ContentSize,CreatedDate,Related_Case_Id__c FROM ContentVersion 
                                                    Where ContentDocumentId=:docIds WITH SECURITY_ENFORCED LIMIT 50000]; // Added Related_Case_Id__c as part of DHC-4790 //added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix
            
          
            List<Object> fileuploads = null;
            Map<String,Object> uploadFiles = new Map<String,Object>();
            Map<String,Object> fileAttributes = null;
            
            for(ContentVersion contentVersionObj : contentVersion){
                fileAttributes = new Map<String,Object>();
                fileuploads = new List<Object>(); 
                //fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title+'.'+contentVersionObj.FileExtension);
                fileAttributes.put('size', contentVersionObj.ContentSize);
                fileAttributes.put('vId', contentVersionObj.Id);
                fileAttributes.put('isFileUploaded', false);
                fileAttributes.put('UploadedOn', contentVersionObj.CreatedDate.format('MM-dd-yyyy'));
                //fileAttributes.put('filename', contentVersionObj.Title+'.'+contentVersionObj.FileExtension);
                fileAttributes.put('data', contentVersionObj.ContentDocumentId); 
                if(contentVersionObj.Title.contains('ProofOfIdentity')){
                    fileAttributes.put('deleteLabel','Delete'+contentVersionObj.Title.replace('ProofOfIdentity-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofOfIdentity-','')+'.'+contentVersionObj.FileExtension);
                    files1.add(fileAttributes); 
                } else if(contentVersionObj.Title.contains('ProofOfAddress')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofOfAddress-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofOfAddress-','')+'.'+contentVersionObj.FileExtension);
                    files2.add(fileAttributes);   
                } else if(contentVersionObj.Title.contains('ProofOfIncome') && contentVersionObj.Related_Case_Id__c == caseId){ // added as part of DHC-4790
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofOfIncome-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofOfIncome-','')+'.'+contentVersionObj.FileExtension);
                    files3.add(fileAttributes); 
                } else if(contentVersionObj.Title.contains('ProofOfHousing')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofOfHousing-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofOfHousing-','')+'.'+contentVersionObj.FileExtension);
                    files4.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('HousingCrisis')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('HousingCrisis-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('HousingCrisis-','')+'.'+contentVersionObj.FileExtension);
                    files5.add(fileAttributes); 
                } else if(contentVersionObj.Title.contains('SupportingDoc')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('SupportingDoc-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('SupportingDoc-','')+'.'+contentVersionObj.FileExtension);
                    files6.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('FrontDoorDiversion')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('FrontDoorDiversion-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('FrontDoorDiversion-','')+'.'+contentVersionObj.FileExtension);
                    files7.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('ShelterLetter')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ShelterLetter-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ShelterLetter-','')+'.'+contentVersionObj.FileExtension);
                    files8.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('Lease')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('Lease-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('Lease-','')+'.'+contentVersionObj.FileExtension);
                    files9.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('LOCCompliance')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('LOCCompliance-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('LOCCompliance-','')+'.'+contentVersionObj.FileExtension);
                    files10.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('DVBASReferral')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('DVBASReferral-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('DVBASReferral-','')+'.'+contentVersionObj.FileExtension);
                    files11.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('HostFamilyAgreement')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('HostFamilyAgreement-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('HostFamilyAgreement-','')+'.'+contentVersionObj.FileExtension);
                    files12.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('RentHomeBase')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('RentHomeBase-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('RentHomeBase-','')+'.'+contentVersionObj.FileExtension);
                    files13.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('RentArrearsDoc')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('RentArrearsDoc-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('RentArrearsDoc-','')+'.'+contentVersionObj.FileExtension);
                    files14.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('FurnitureInvoice')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('FurnitureInvoice-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('FurnitureInvoice-','')+'.'+contentVersionObj.FileExtension);
                    files15.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('OtherDoc')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('OtherDoc-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('OtherDoc-','')+'.'+contentVersionObj.FileExtension);
                    files16.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('ProviderChange')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProviderChange-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProviderChange-','')+'.'+contentVersionObj.FileExtension);
                    files17.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('UtilityNotice')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('UtilityNotice-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('UtilityNotice-','')+'.'+contentVersionObj.FileExtension);
                    files18.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('CurrentHousing')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('CurrentHousing-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('CurrentHousing-','')+'.'+contentVersionObj.FileExtension);
                    files19.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('OtherSupporting')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('OtherSupporting-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('OtherSupporting-','')+'.'+contentVersionObj.FileExtension);
                    files20.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('SupportingDocument')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('SupportingDocument-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('SupportingDocument-','')+'.'+contentVersionObj.FileExtension);
                    files20.add(fileAttributes);
                } else if(contentVersionObj.Title.contains('HomeBaseStabilization')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('HomeBaseStabilization-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('HomeBaseStabilization-','')+'.'+contentVersionObj.FileExtension);
                    files22.add(fileAttributes);
                }
                else if(contentVersionObj.Title.contains('ProofofFamilialRelationship')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofFamilialRelationship-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofofFamilialRelationship-','')+'.'+contentVersionObj.FileExtension);
                    files23.add(fileAttributes);
                }
                else if(contentVersionObj.Title.contains('ProofofResidency')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofResidency-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofofResidency-','')+'.'+contentVersionObj.FileExtension);
                    files24.add(fileAttributes);
                }
                else if(contentVersionObj.Title.contains('ProofofIncomeandAssets')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofIncomeandAssets-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofofIncomeandAssets-','')+'.'+contentVersionObj.FileExtension);
                    files25.add(fileAttributes);
                }
                else if(contentVersionObj.Title.contains('ProofofReasonforHomelessness')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofReasonforHomelessness-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofofReasonforHomelessness-','')+'.'+contentVersionObj.FileExtension);
                    files26.add(fileAttributes);
                }
                
                else if(contentVersionObj.Title.contains('ProofofImmigrationstatus')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofImmigrationstatus-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('ProofofImmigrationstatus-','')+'.'+contentVersionObj.FileExtension);
                    files29.add(fileAttributes);
                }

                else if(contentVersionObj.Title.contains('BreakdownFunds')){
                    fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('BreakdownFunds-','')+'.'+contentVersionObj.FileExtension);
                    fileAttributes.put('filename', contentVersionObj.Title.replace('BreakdownFunds-','')+'.'+contentVersionObj.FileExtension);
                    files30.add(fileAttributes);
                }
                
                
                
            } 
        }
        output.put('ProofOfIdentity_Files', files1);
        output.put('ProofOfAddress_Files', files2);
        output.put('ProofOfIncome_Files', files3);
        output.put('ProofOfHousing_Files', files4);
        output.put('HousingCrisis_Files', files5);
        output.put('SupportingDoc_Files', files6);
        output.put('FrontDoorDiversion_Files', files7);
        output.put('ShelterLetter_Files', files8);
        output.put('Lease_Files', files9);
        output.put('LOCCompliance_Files', files10);
        output.put('DVBASReferral_Files', files11);
        output.put('HostFamilyAgreement_Files', files12);
        output.put('RentHomeBase_Files', files13);
        output.put('RentArrearsDoc_Files', files14);
        output.put('FurnitureInvoice_Files', files15);
        output.put('OtherDoc_Files', files16);
        output.put('ProviderChange_Files', files17);
        output.put('UtilityNotice_Files', files18);
        output.put('CurrentHousing_Files', files19);
        output.put('OtherSupporting_Files', files20);
        output.put('SupportingDocument', files21);
        output.put('HomeBaseStabilization_Files', files22);
        output.put('ProofofIdentity_Files', files1);
        output.put('ProofofFamilialRelationship_Files', files23);
        output.put('ProofofResidency_Files', files24);
        output.put('ProofofIncomeandAssets_Files', files25);
        output.put('ProofofReasonforHomelessness_Files', files26);
        output.put('ProofofImmigrationstatus_Files', files29);
        output.put('BreakdownFunds_Files', files30);
        
        // System.debug('Upload Json Values +++' + json.serialize(output));
    }
     /**
     * @description Updates document titles with prefixes and creates document links
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void updateDocumentTitle(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        String fileName = String.valueOf(options.get('filename'));
        String caseId = String.valueOf(input.get('caseId'));
        String recordId = String.valueOf(options.get('idForConDocumentLink'));// summer release fix
        String isProofOfIncome = String.valueOf(options.get('isProofOfIncome'));//DHC-4790 if document is Proof Of Income update Related_Case_Id__c
        String caseRecordId = String.valueOf(options.get('caseRecordId')); //DHC-4790
        
        List<contentDocumentLink> contentDocumentLinkList = New List<contentDocumentLink>();
        if(!String.isEmpty(fileName)) {
            String fileKey = String.valueOf(options.get('vlcFileKey'));
            List<Object> files = (List<Object>) input.get(fileKey);
            List<String> docIdlist = new List<string>();
            for (Object file : files) {
                Map<String,Object> fileMap = (Map<String,Object>) file;
                String docId = String.valueOf(fileMap.get('data'));
                docIdlist.add(docId);
            }
            
            List<ContentDocument> conDocs = [ Select Id, Title From ContentDocument Where Id IN : docIdlist WITH SECURITY_ENFORCED LIMIT 50000]; //added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix//added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix
            List<ContentVersion> conVers = [ Select Id, Title,ContentDocumentId,Related_Case_Id__c From ContentVersion Where ContentDocumentId IN : docIdlist WITH SECURITY_ENFORCED  LIMIT 50000];//added WITH SECURITY_ENFORCED as part of ApexCRUDViolation Fix

            /*
            //Added by Aniruddha Regarding Uploaddoc issue
            String recordId = String.valueOf(options.get('idForConDocumentLink'));
            //CreateLogMessage.logMessageRecord('updateDocumentTitle', classname, recordId+''+'>>input>>>'+input+''+'>>output>>>'+output+''+'>>options>>>'+options, 'Debug');
            If(recordId != null){
            List<contentDocumentLink> contentDocumentLinkList = New List<contentDocumentLink>();
            if(conDocs != null && conDocs.size() > 0){
            for(ContentDocument  conDocTemp:conDocs){
            contentDocumentLink conDocLinkTemp = new contentDocumentLink();
            conDocLinkTemp.ContentDocumentId = conDocTemp.Id;
            conDocLinkTemp.LinkedEntityId = recordId;
            contentDocumentLinkList.add(conDocLinkTemp);   
            }
            if(contentDocumentLinkList != null && contentDocumentLinkList.size() > 0){
            insert contentDocumentLinkList;
            }
            }
            }
            //Added by Aniruddha Regarding Uploaddoc issue
            */
            
            List<ContentDocument> updateConDocs = new List<ContentDocument>();
            List<ContentVersion> updateConVers =  new List<ContentVersion>();   
            for(ContentDocument conDoc : conDocs) {
                if(!conDoc.Title.contains(fileName)){
                    conDoc.Title = fileName +'-' + conDoc.Title; 
                    updateConDocs.add(conDoc);
                }
                
                if(recordId != null){
                    contentDocumentLink conDocLinkTemp = new contentDocumentLink();
                    conDocLinkTemp.ContentDocumentId = conDoc.Id;
                    conDocLinkTemp.LinkedEntityId = recordId;
                    contentDocumentLinkList.add(conDocLinkTemp); 
                    //upsert conDocLinkTemp; 
                }
            }
            for(ContentVersion conVer : conVers) {
                if(!conVer.Title.contains(fileName) && String.isBlank(conVer.Related_Case_Id__c)){
                    conVer.Title = fileName +'-' + conVer.Title;
                    conVer.Related_Case_Id__c = isProofOfIncome == 'Yes' ? caseRecordId : recordId; //DHC-4790 if document is Proof Of Income update Related_Case_Id__c
                    updateConVers.add(conVer);
                }
            }
            
            updateDocumentTitleHelper(contentDocumentLinkList,updateConDocs,updateConVers,docIdlist);
             //updateDocumentTitleHelper(updateConDocs,recordId);
        }
    }
    
     //public static void updateDocumentTitleHelper(List<ContentDocument> updateConDocs,string recordId){
     /**
     * @description Helper method for document management operations
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void updateDocumentTitleHelper(List<contentDocumentLink> contentDocumentLinkList,List<ContentDocument> updateConDocs, List<ContentVersion> updateConVers,List<String> docIdlist){
        if(!contentDocumentLinkList.IsEmpty()){
            
            Database.UpsertResult[] srList;
            // SA TBD 
            srList= Database.upsert(contentDocumentLinkList,false);
            if(srList != null)
            {
                for (Database.UpsertResult sr : srList) { 
                    if (!sr.isSuccess()) {
                        for(Database.Error err : sr.getErrors()) { 
                            CreateLogMessage.logMessageRecord('ERAPApplicationController', 'updateDocumentTitleHelper', 'Database Error: ' + err.getMessage() + ' Fields: ' + err.getFields(), 'ERROR');
                        }
                    }
                }
            }
        }
       
        if(!updateConVers.IsEmpty()){
            update updateConVers;
        }
         if(!updateConDocs.IsEmpty()){// ApexCRUDViolation fix
            update updateConDocs;
        }
         /* Set<Id> caseIds = new Set<Id>();
        caseIds.add(recordId);
        system.debug('caseIds---'+caseIds+'---'+recordId);
        taskCreationHelper(caseIds); */
        //Changes for access starts
        /*soql Limit - Added as part of review now fix:Sunitha*/
        List<ContentDocumentLink> contentDocumnetLinkRecords = [Select Id,ContentDocumentId,LinkedEntityId, ShareType from ContentDocumentLink where ContentDocumentId IN : docIdlist WITH SECURITY_ENFORCED LIMIT 49999]; // ApexCRUDViolation fix 
        List<ContentDocumentLink> contentDocumnetLinkUpdate = new List<ContentDocumentLink>();
        if(!contentDocumnetLinkRecords.IsEmpty()){
            for(ContentDocumentLink cdl: contentDocumnetLinkRecords){
                if(cdl.LinkedEntityId != null && cdl.ShareType != 'I'){
                    //if(cdl.ShareType != 'I'){
                    cdl.ShareType = 'I';
                    contentDocumnetLinkUpdate.add(cdl); 
                    //} 
                }
            }
            if(!contentDocumnetLinkUpdate.IsEmpty()){
                update contentDocumnetLinkUpdate;
            }
        }
        //changes for access ends
         /*soql Limit - Added as part of review now fix:Sunitha*/
        List<ContentVersion> conVers = [ Select Id, Title,ContentDocumentId,Related_Case_Id__c From ContentVersion Where ContentDocumentId IN : docIdlist LIMIT 49999];
       
        Set<Id> caseIds = new Set<Id>();
        if(!conVers.IsEmpty()){
            for(ContentVersion cv:conVers)
            {
                if(cv.Related_Case_Id__c != null)
                {
                    caseIds.add(cv.Related_Case_Id__c);
                }
            }
            
            
            taskCreationHelper(caseIds);
            
            
        }
    }
      /**
     * @description Helper method for creating tasks when documents are uploaded
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void taskCreationHelper(Set<Id> caseIds){
        String eligibleCaseStatus = system.Label.Task_creation_case_status;
        List<String> caseStatusList = eligibleCaseStatus.split(',');
       
         /*soql Limit - Added as part of review now fix:Sunitha*/
        List<Case> eligibleCaseList = [Select Id, status,Step_1_Status__c from case where Id in :caseIds WITH SECURITY_ENFORCED LIMIT 49999];
        Set<Id> taskCreationCaseIds = new Set<Id>();
        if(!eligibleCaseList.IsEmpty()){
            for (case cs:eligibleCaseList){
                if(caseStatusList.contains(cs.status) || (cs.status =='Draft' && (cs.Step_1_Status__c =='Request for Additional Documents from Landlord' || cs.Step_1_Status__c =='Request for Additional Documents Tenant')) ){
                    taskCreationCaseIds.add(cs.Id);
                }
            }
        }
        if(!taskCreationCaseIds.IsEmpty()){
            
            //TaskCreationHandler.createTask(taskCreationCaseIds);
            Map<String,Set<ID>> caseMap = new Map<String,Set<ID>>();
            caseMap.put('caseIds', taskCreationCaseIds);
            Flow.Interview.createTaskforDocumentReview createTask = new Flow.Interview.createTaskforDocumentReview(caseMap);
            createTask.start();
        }
    }
     /**
     * @description Updates case AMI calculations based on household size and income
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    @Auraenabled
    public static String updateCaseAMI(Id caseId) {
        String returnVal = 'Case or AMI Value not found.';
        
        Case caseToUpdate = [SELECT Id,Applicable_AMI__c, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c,
                             Is_Converted_LOI__c, RecordType.DeveloperName, ParentId, Parent.City__c, LOI_Case_Id__c, LOI_Case_Id__r.City__c
                             FROM Case
                             WHERE Id = :caseId
                             WITH SECURITY_ENFORCED
                             LIMIT 1];
        
        ERAP_AMI_Value__mdt amiValues;
        Decimal incomeCount;
        String msgMissingIncome = '';
        Decimal totalIncomeUpdate;
        Boolean applicableAMIUpdated = false;
        Boolean totalHouseHoldIncomeUpdated = false;
        string howManyMembersResideInUnitFromDBOld = Null;//caseToUpdate.How_many_members_reside_in_the_unit__c;
        Decimal applicableAMIFromDBOld = caseToUpdate.Applicable_AMI__c;
        Decimal totalHouseHoldAnnualIncomeFromDBOld = caseToUpdate.Total_household_annual_income__c;
        
        if(caseToUpdate.RecordType.DeveloperName == 'Appeal'){
            
            if(caseToUpdate.ParentId == null || (caseToUpdate.Parent.City__c == null || String.isEmpty(caseToUpdate.Parent.City__c))){
                return 'Appeal needs Parent relationship. Missing Parent or Parent City.';
            }
            
            amiValues = getAMIValues(caseToUpdate.Parent.City__c);
            incomeCount = (Decimal)countIncome(caseToUpdate.ParentId);
            if(amiValues == null){
                return 'AMI value not found related Parent Case.';
            }
            msgMissingIncome = 'There is no Income Verified by Worker in related Parent Case.';
            totalIncomeUpdate = getSumTotalAnnualIncome(caseToUpdate.ParentId) - getSumOfDeduction(caseToUpdate.ParentId);
            howManyMembersResideInUnitFromDBOld = caseToUpdate.Parent.How_many_members_reside_in_the_unit__c;
        } else {
            
            amiValues = getAMIValues(caseToUpdate.City__c);
            incomeCount = (Decimal)countIncome(caseId);
            if(amiValues == null){
                return 'AMI value not found';
            }
            howManyMembersResideInUnitFromDBOld = caseToUpdate.How_many_members_reside_in_the_unit__c;
            msgMissingIncome = 'There is no Income Verified by Worker to recalculate.';
            totalIncomeUpdate = getSumTotalAnnualIncome(caseToUpdate.Id) - getSumOfDeduction(caseToUpdate.Id);
        }
        
        if(incomeCount > 0){
            Schema.DescribeSObjectResult conObjAccessCheck = Case.sObjectType.getDescribe();
            if(caseToUpdate != null && amiValues != null && conObjAccessCheck.isCreateable()){
                // helper method call
                returnVal =updateCaseAMIHelper(caseToUpdate,howManyMembersResideInUnitFromDBOld,amiValues,totalIncomeUpdate);
                
            } else{
                return 'AMI value not found.';
            }
            
        } else{
            return msgMissingIncome;
        }
        
        return returnVal;
    }
    //helper method to resolve cognitive complexity
     /**
     * @description Helper method for AMI calculations to reduce cognitive complexity
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static string updateCaseAMIHelper(Case caseToUpdate,string howManyMembersResideInUnitFromDBOld,ERAP_AMI_Value__mdt amiValues,Decimal totalIncomeUpdate){
        
        Decimal applicableAMIFromDBOld = caseToUpdate.Applicable_AMI__c;
        Decimal totalHouseHoldAnnualIncomeFromDBOld = caseToUpdate.Total_household_annual_income__c;
        Boolean applicableAMIUpdated = false;
        Boolean totalHouseHoldIncomeUpdated = false;
        String returnVal = null;
        
        Schema.DescribeSObjectResult conObjAccessCheck = Case.sObjectType.getDescribe();
        if(caseToUpdate != null && amiValues != null && conObjAccessCheck.isCreateable()){
            if(howManyMembersResideInUnitFromDBOld == '1'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_1_Person__c;
            }else if(caseToUpdate.How_many_members_reside_in_the_unit__c == '2'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_2_Person__c;
            } else if(caseToUpdate.How_many_members_reside_in_the_unit__c == '3'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_3_Person__c;
            } else if(caseToUpdate.How_many_members_reside_in_the_unit__c == '4'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_4_Person__c;
            } else if(caseToUpdate.How_many_members_reside_in_the_unit__c == '5'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_5_Person__c;
            } else if(caseToUpdate.How_many_members_reside_in_the_unit__c == '6'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_6_Person__c;
            } else if(caseToUpdate.How_many_members_reside_in_the_unit__c == '7'){
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_7_Person__c;
            } else{
                caseToUpdate.Applicable_AMI__c   = amiValues.Income_8_Person__c;
            }
            
            if(caseToUpdate.Applicable_AMI__c != applicableAMIFromDBOld || caseToUpdate.How_many_members_reside_in_the_unit__c != howManyMembersResideInUnitFromDBOld){
                applicableAMIUpdated = true;
            }

            Schema.DescribeSObjectResult caseObjAccessCheck = Case.sObjectType.getDescribe();
            if(caseObjAccessCheck.isUpdateable()){
                
                // Decimal totalIncomeUpdate = getSumTotalAnnualIncome(caseToUpdate.Id) - getSumOfDeduction(caseToUpdate.Id);
                
                if(totalIncomeUpdate < 0){
                    return 'The deduction cannot be bigger than the income.';
                }
                
                
                if((caseToUpdate.Total_household_annual_income__c != totalIncomeUpdate) && (totalIncomeUpdate >= 0)){
                    caseToUpdate.Total_household_annual_income__c = totalIncomeUpdate;
                }
                
                if(caseToUpdate.Total_household_annual_income__c != totalHouseHoldAnnualIncomeFromDBOld){
                    totalHouseHoldIncomeUpdated = true;
                }

                if(applicableAMIUpdated || totalHouseHoldIncomeUpdated){
                    
                    update caseToUpdate;
                }
                
            }
            returnVal = 'AMI Calculation Successful.';
        }
        return returnVal;
    }
    /**
     * @description Retrieves AMI values from metadata based on city
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static ERAP_AMI_Value__mdt getAMIValues(String city){
        
        ERAP_AMI_Value__mdt amiValues;
        try {
            amiValues = [SELECT Income__c, Income_1_Person__c, Income_2_Person__c, Income_3_Person__c,
                         Income_4_Person__c, Income_5_Person__c, Income_6_Person__c, Income_7_Person__c,
                         Income_8_Person__c, City__c
                         FROM ERAP_AMI_Value__mdt
                         WHERE City__c = :city
                         LIMIT 1];
            
            return amiValues;
            
        } catch (System.QueryException e) {
            CreateLogMessage.logMessageRecord('ERAPApplicationController', 'getAMIValues', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return amiValues;
        }
        
    }
    
    /**
     * @description Calculates sum of total annual income for verified records
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static Decimal getSumTotalAnnualIncome(String caseId){
        AggregateResult totalAnnualIncome = [SELECT SUM(Calculated_Annual_Income__c) FROM Income__c WHERE Case__c =: caseId AND Verification_Status__c = 'Verified by Worker' AND Category__c = 'Income' WITH SECURITY_ENFORCED]; // Added WITH SECURITY_ENFORCED as part of ApexCRUDViolation violation fix
        if((Decimal)totalAnnualIncome.get('expr0') == null){
            return 0;
        }
        return (Decimal)totalAnnualIncome.get('expr0');
    }
    
     /**
     * @description Calculates sum of deductions for verified records
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static Decimal getSumOfDeduction(String caseId){
        AggregateResult totalDeductionUpdate = [SELECT SUM(Calculated_Annual_Income__c) FROM Income__c WHERE Case__c =: caseId AND Verification_Status__c = 'Verified by Worker' AND Category__c = 'Deduction' WITH SECURITY_ENFORCED];// Added WITH SECURITY_ENFORCED as part of ApexCRUDViolation violation fix
        if((Decimal)totalDeductionUpdate.get('expr0') == null){
            return 0;
        }
        return (Decimal)totalDeductionUpdate.get('expr0');
    }
    /**
     * @description Counts verified income records for a case
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/ 
    public static Decimal countIncome(String caseId){
        AggregateResult countIncome = [SELECT COUNT(Id) FROM Income__c WHERE Case__c =:caseId  AND Verification_Status__c = 'Verified by Worker' AND Category__c = 'Income' WITH SECURITY_ENFORCED]; // Added WITH SECURITY_ENFORCED as part of ApexCRUDViolation violation fix
        
        return (Decimal)countIncome.get('expr0');
    }
     /**
     * @description Retrieves tenant application status for EA and non-EA programs
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getTenantAppStatus(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {             
        List<Case> csDetails=new List<Case>();
        List<PersonDisability__c> disabilityDetials = new List<PersonDisability__c>();
        List<Assessment> assessmentList = new List<Assessment>();
        List<Contact> conList = new List<Contact>(); 
        Map<Id, Case> caseMapNew; // added as part of DHC-3564,DHC-4120 
        Map<Id, Case> caseToAssessmentMapNew;// added as part of DHC-4584
        String accntId = [SELECT Id,contact.accountId,AccountId FROM User WHERE Id =:UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1].contact.AccountId ;        
        String caseId = String.valueOf(input.get('CaseId'));
        String recordTypeEA = String.valueOf(input.get('recordTypeEA'));
        String recordTypeEAAppeal = String.valueOf(input.get('recordTypeEAAppeal'));
        /*DHC-3856 start*/
        String nameofbutton = String.valueOf(input.get('nameofbutton'));
        String isDelegateUser = String.valueOf(input.get('isDelegateUser'));
        /*DHC-3856 end*/
        /*DHC-3735 start*/
        String type = String.valueOf(input.get('Type')); 
        /*DHC-3735 end*/
        
        
        // For EA Cases when viewing individual cases from eye icon
        if(string.isNotBlank(caseId) && (recordTypeEA == 'EA_Family_Shelter' || recordTypeEAAppeal == 'EA_Appeal'))  { 
           
            csDetails = [SELECT Id,CreatedBy.User_Type__c,Signature_Date__c, ParentId, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,EA_Case_Sub_Status__c,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,
                         Parent.ClosedDate,IsClosed,isLOIEligible__c,Contact.Name,EA_ShelterType__c,EA_Expected_TESI_Return_Date__c,ParentCaseStatus__c,EA_TESI_Extension_Requested__c,EA_TESI_Return_Requested__c,LOS_Cohort__c,
                         Reason_for_Hardship_Waiver__c,LOS_Extension_Status__c,Hardship_Waiver_Approval_Number__c,EA_Reason_for_Denial__c,EA_Appeal_Docket_Number__c
                         FROM Case WHERE Id=:caseId AND AccountId=:accntId WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 1];
            /*DHC-3664 start*/
            disabilityDetials = [SELECT Id,Case__c FROM PersonDisability__c WHERE Case__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            assessmentList = [SELECT Id,EA_ChildAssessmentCaseNumber__c,EA_ChildAssessmentContactNumber__c,AssessmentStatus FROM Assessment WHERE RecordType.DeveloperName = 'EA_ReasonableAccommodationAssessment' AND EA_ChildAssessmentCaseNumber__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            /*DHC-3664 end*/
            /*DHC-3564,DHC-4120  start*/

                caseMapNew = new Map<Id, Case>([
                SELECT Id, (SELECT Id FROM Cases_Family__r WHERE Type__c IN ('EAR','PAAHM') AND Status__c = 'Denied' AND Case__r.Status IN ('Recommended Outcome', 'Waitlist', 'Placement Offered', 'Family Placed')),
                           (SELECT Id FROM NonComplianceEvents__r WHERE Is_Eligible_For_EA_Appeal__c = true),
                           (SELECT Id FROM Cases WHERE RecordType.DeveloperName = 'EA_TESI_Return' AND IsClosed = false),
                           (SELECT Id,AssessmentStatus,EA_DateClosed__c  FROM Assessments WHERE RecordType.DeveloperName='Hardship_Waiver' AND EA_Hardship_Waiver_Requested__c = true ) // DHC-4247 Hardship Wavier Request
                FROM Case 
                WHERE Id IN :csDetails 
                WITH SECURITY_ENFORCED 
                LIMIT 50000
            ]);
            
            /*DHC-3564,DHC-4120  end*/
            
            //DHC-4584 start
            caseToAssessmentMapNew = new Map<Id, Case>([SELECT Id, (SELECT Id FROM Assessments WHERE RecordType.DeveloperName='Hardship_Waiver' AND EA_Hardship_Waiver_Reconsideration__c = true)
                                                   	 FROM Case
                                                     WHERE Id IN :csDetails
                                                     WITH SECURITY_ENFORCED 
                									 LIMIT 50000
                                                    ]);
            //DHC-4584 ends
        }
        
        // For Non EA Cases when viewing individual cases from eye icon
        else if(string.isNotBlank(caseId) && String.isBlank(recordTypeEA) && String.isBlank(recordTypeEAAppeal)){
            csDetails = [SELECT Id,CreatedBy.User_Type__c,Signature_Date__c, ParentId, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.ClosedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE Id=:caseId AND AccountId=:accntId WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 1];
        }
        
        // For EA Cases when viewing all the cases
        else if(recordTypeEA == 'EA_Family_Shelter' && recordTypeEAAppeal == 'EA_Appeal'){
            /*DHC-3856 start*/
            
            // If loggedIn user is delegate and tab is Group Recent Cases then get all cases matching with loggedIn user accountId. (EA Family Shelter and EA Appeal types)
            if(isDelegateUser == 'yes'){
                if(nameofbutton == 'Group Recent Cases'){
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,EA_Case_Sub_Status__c,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                             Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                             LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name,EA_ShelterType__c,EA_Expected_TESI_Return_Date__c,ParentCaseStatus__c,EA_TESI_Extension_Requested__c,EA_TESI_Return_Requested__c,Reason_for_Hardship_Waiver__c,LOS_Extension_Status__c,Hardship_Waiver_Approval_Number__c,EA_Reason_for_Denial__c,LOS_Cohort__c,EA_Appeal_Docket_Number__c
                             FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName = 'EA_Family_Shelter' OR RecordType.DeveloperName = 'EA_Appeal' OR RecordType.DeveloperName ='EA_TESI_Return') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
                    
               // If loggedIn user is delegate and tab is My Recent Cases then get all cases createdBy loggedIn user. (EA Family Shelter and EA Appeal types)
                }else If(nameofbutton == 'My Recent Cases' || nameofbutton == ''){
                    Id userContactId = [SELECT ContactId FROM User WHERE Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED].ContactId; // Added WITH SECURITY_ENFORCED as part of ApexCRUDViolation violation fix
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,EA_Case_Sub_Status__c,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                             Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                             LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name,EA_ShelterType__c,EA_Expected_TESI_Return_Date__c,ParentCaseStatus__c,EA_TESI_Extension_Requested__c,EA_TESI_Return_Requested__c,Reason_for_Hardship_Waiver__c,LOS_Extension_Status__c,Hardship_Waiver_Approval_Number__c,EA_Reason_for_Denial__c,LOS_Cohort__c,EA_Appeal_Docket_Number__c
                             FROM Case WHERE AccountId=:accntId AND ContactId =:userContactId AND (RecordType.DeveloperName = 'EA_Family_Shelter' OR RecordType.DeveloperName = 'EA_Appeal' OR RecordType.DeveloperName ='EA_TESI_Return') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
                }
            }
            
             // For Non-delegate user there will be only one tab 'My Recent Cases'
            // If loggedIn user is not a delegate then get all cases matching with loggedIn user accountId. (EA Family Shelter and EA Appeal types)
            else{
                csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,EA_Case_Sub_Status__c,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name,EA_ShelterType__c,EA_Expected_TESI_Return_Date__c,ParentCaseStatus__c,EA_TESI_Extension_Requested__c,EA_TESI_Return_Requested__c,LOS_Cohort__c,Reason_for_Hardship_Waiver__c,LOS_Extension_Status__c,Hardship_Waiver_Approval_Number__c,EA_Reason_for_Denial__c,EA_Appeal_Docket_Number__c
                         FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName = 'EA_Family_Shelter' OR RecordType.DeveloperName = 'EA_Appeal' OR RecordType.DeveloperName ='EA_TESI_Return') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
            }
            /*DHC-3856 end*/
            /*DHC-3664 start*/
            disabilityDetials = [SELECT Id,Case__c FROM PersonDisability__c WHERE Case__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            assessmentList = [SELECT Id,EA_ChildAssessmentCaseNumber__c,EA_ChildAssessmentContactNumber__c,AssessmentStatus FROM Assessment WHERE RecordType.DeveloperName = 'EA_ReasonableAccommodationAssessment' AND EA_ChildAssessmentCaseNumber__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            /*DHC-3664 end*/ 
           /*DHC-3564,DHC-4120  start*/
              caseMapNew = new Map<Id, Case>([
                SELECT Id, (SELECT Id FROM Cases_Family__r WHERE Type__c IN ('EAR','PAAHM') AND Status__c = 'Denied' AND Case__r.Status IN ('Recommended Outcome', 'Waitlist', 'Placement Offered', 'Family Placed')),
                           (SELECT Id FROM NonComplianceEvents__r WHERE Is_Eligible_For_EA_Appeal__c = true),
                           (SELECT Id FROM Cases WHERE RecordType.DeveloperName = 'EA_TESI_Return' AND IsClosed = false),
                           (SELECT Id,AssessmentStatus,EA_DateClosed__c FROM Assessments WHERE RecordType.DeveloperName='Hardship_Waiver' AND EA_Hardship_Waiver_Requested__c = true LIMIT 1) // DHC-4247 Hardship Wavier Request
                FROM Case 
                WHERE Id IN :csDetails 
                WITH SECURITY_ENFORCED 
                LIMIT 50000
            ]);
        /*DHC-3564,DHC-4120  END*/

        //DHC-4584 start
            caseToAssessmentMapNew = new Map<Id, Case>([SELECT Id, (SELECT Id FROM Assessments WHERE RecordType.DeveloperName='Hardship_Waiver' AND EA_Hardship_Waiver_Reconsideration__c = true)
                                                   	 FROM Case
                                                     WHERE Id IN :csDetails
                                                     WITH SECURITY_ENFORCED 
                									 LIMIT 50000
                                                    ]);
          //DHC-4584 ends
        }
        /*DHC-3735 start*/
        
        //This block is for RAFT or HomeBASE Cases
        else if(string.isNotBlank(type) && (type == 'RAFT' || type == 'HomeBASE')){
         
            /*DHC-3856/4010 start*/
            
            // If loggedIn user is delegate 
            // And if tab is Group Recent Cases then get all cases matching with loggedIn user accountId based on program type (RAFT or HomeBase)
            if(isDelegateUser == 'yes'){
                if(nameofbutton == 'Group Recent Cases'){
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Program_Type__c,Parent_Program_Type__c,RecordType.DeveloperName,Program_Name__c,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case
                         WHERE AccountId=:accntId 
                         AND ((RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal' AND RecordType.DeveloperName != 'Appeal' AND Program_Type__c=:type) 
                              OR (RecordType.DeveloperName='Appeal' AND (Parent_Program_Type__c=:type OR Parent.Program_Name__c =:type)) // added OR condition as part of DHC-4822
                              OR (RecordType.DeveloperName='Letter_Of_Intent' AND Program_Name__c=:type))  WITH SECURITY_ENFORCED 
                         
                         ORDER BY LastModifiedDate desc limit 10];
                    
                 // If loggedIn user is delegate and tab is My Recent Cases then get all cases createdBy loggedIn user based on program type (RAFT or HomeBase)
                }else If(nameofbutton == 'My Recent Cases' || nameofbutton == ''){
                     Id userContactId = [SELECT ContactId FROM User WHERE Id =: UserInfo.getUserId()].ContactId;
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Program_Type__c,Parent_Program_Type__c,RecordType.DeveloperName,Program_Name__c,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case
                         WHERE AccountId=:accntId 
                         AND ((RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal' AND RecordType.DeveloperName != 'Appeal' AND Program_Type__c=:type) 
                              OR (RecordType.DeveloperName='Appeal' AND (Parent_Program_Type__c=:type OR Parent.Program_Name__c =:type))  // added OR condition as part of DHC-4822
                              OR (RecordType.DeveloperName='Letter_Of_Intent' AND Program_Name__c=:type))
                              AND ContactId =:userContactId  WITH SECURITY_ENFORCED 
                         
                         ORDER BY LastModifiedDate desc limit 10];
                }
            }
           
            
            // For Non-delegate user there will be only one tab 'My Recent Cases'
            // If loggedIn user is not a delegate then get all cases matching with loggedIn user accountId based on program type (RAFT or HomeBase)
            else{
                csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Program_Type__c,Parent_Program_Type__c,RecordType.DeveloperName,Program_Name__c,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case
                         WHERE AccountId=:accntId 
                         AND ((RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal' AND RecordType.DeveloperName != 'Appeal' AND Program_Type__c=:type) 
                              OR (RecordType.DeveloperName='Appeal' AND (Parent_Program_Type__c=:type OR Parent.Program_Name__c =:type))  // added OR condition as part of DHC-4822
                              OR (RecordType.DeveloperName='Letter_Of_Intent' AND Program_Name__c=:type))  WITH SECURITY_ENFORCED 
                         
                         ORDER BY LastModifiedDate desc limit 10];
            }
            /*DHC-3856/4010 start*/
            
        }
        
        //This block is for Landlord Cases
        else{
             /*DHC-3856/4010 start*/
              // If loggedIn user is delegate 
              // If tab is Group Recent Cases then get all cases matching with loggedIn user accountId
             if(isDelegateUser == 'yes'){
                if(nameofbutton == 'Group Recent Cases'){
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
                    
               // If loggedIn user is delegate and tab is My Recent Cases then get all cases createdBy loggedIn user
                }else If(nameofbutton == 'My Recent Cases' || nameofbutton == ''){
                    Id userContactId = [SELECT ContactId FROM User WHERE Id =: UserInfo.getUserId()].ContactId;
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                    Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,RecordType.DeveloperName,
                    LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                    FROM Case WHERE AccountId=:accntId AND ContactId =:userContactId AND (RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
                }
            }
            
            // For Non-delegate user there will be only one tab 'My Recent Cases'
            // If loggedIn user is not a delegate then get all cases matching with loggedIn user accountId
            else{
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c,Signature_Date__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ toLabel(Step_1_Status__c),toLabel(Step_2_Status__c),toLabel(Step_3_Status__c),Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
            }
            /*DHC-3856/4010 start*/
        }
        
        /*DHC-3735 end*/
        List<Unit_Details__c> unitDetails = [SELECT Id, Street__c, Apartment__c, City__c, State__c, Zipcode__c, Address_Block__c,
                                             Case__c from Unit_Details__c where Case__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
        User usr = [SELECT Account.Type FROM User WHERE Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
        
		Turn_Off_RAFT_Homebase_Setting__mdt turnOffApplyForAssistance = Turn_Off_RAFT_Homebase_Setting__mdt.getInstance('Disable_Apply_For_Assistance_Button');//[select id,DeveloperName,Disable__c from Turn_Off_RAFT_Homebase_Setting__mdt where DeveloperName ='Disable_Apply_For_Assistance_Button' LIMIT 1];
        Turn_Off_RAFT_Homebase_Setting__mdt  raftApp = Turn_Off_RAFT_Homebase_Setting__mdt.getInstance('Disable_Raft_Application');
		Turn_Off_RAFT_Homebase_Setting__mdt  homeBaseApp = Turn_Off_RAFT_Homebase_Setting__mdt.getInstance('Disable_HomeBase_Application');        
        
        List<Map<String, Object>> lst = new List<Map<String, Object>>(); 
        
        String isAppealEligible = 'No';
        String isLOIEligible = 'No';

        
        for(Case cse:csDetails){
            isAppealEligible = 'No';
            isLOIEligible = 'No';
            Map<String, Object> caseMap = new Map<String, Object>();
            caseMap.put('Id', cse.Id);
            caseMap.put('ParentId', cse.ParentId);
            caseMap.put('ParentCaseNumber', cse.parent.CaseNumber);
            caseMap.put('LOICaseId', cse.LOI_Case_Id__c);
            caseMap.put('casenumber', String.valueOf(cse.CaseNumber));
            caseMap.put('chaserStatus', cse.Step_1_Status__c);
            caseMap.put('cstatus', cse.Citizen_Portal_Status__c);
            caseMap.put('status', cse.Status);
            caseMap.put('type', usr.Account.Type);   
            caseMap.put('recType', cse.RecordType.Name);
            caseMap.put('userLang', UserInfo.getLanguage());
            caseMap.put('isClosed',cse.IsClosed);
            caseMap.put('applicantName', cse.Contact.Name);
            casemap.put('RaftSignDateIsNotBlank',  raftApp.Disable__c && cse.Signature_Date__c != NULL ? true :false);
            caseMap.put('ignoreRaftSignDate', raftApp.Disable__c== false ? true :false);
            casemap.put('HomeBaseSignDateIsNotBlank', homeBaseApp.Disable__c && cse.Signature_Date__c != NULL  ? true :false);
            caseMap.put('ignoreHomeBaseSignDate', homeBaseApp.Disable__c== false ? true :false);
            casemap.put('disableApplyForAssistance', turnOffApplyForAssistance!= NULL && turnOffApplyForAssistance.Disable__c == true ? true :false);
            if(cse.RecordType.DeveloperName == 'EA_Family_Shelter' || cse.RecordType.DeveloperName == 'EA_Appeal' || cse.RecordType.DeveloperName == 'EA_TESI_Return'){
                caseMap.put('ExpectedTESIReturnDate',cse.EA_Expected_TESI_Return_Date__c); //Added as part of DHC-4120
                caseMap.put('ParentEACaseStatus',cse.ParentCaseStatus__c); //Added as part of DHC-4120
                caseMap.put('hideTESIExtensionButton', cse.EA_TESI_Extension_Requested__c); //Added as part of DHC-4121
                caseMap.put('hideTESIReturnButton', cse.EA_TESI_Return_Requested__c); //Added as part of DHC-3562
                caseMap.put('easubstatus', cse.EA_Case_Sub_Status__c); //added as part of DHC-4200
                caseMap.put('ShelterType', cse.EA_ShelterType__c); //added as part of DHC-4091
                caseMap.put('EligibleforAppeal',cse.Eligible_for_RA_Appeal__c);
                caseMap.put('AppealCaseType',cse.EA_Whatareyouappealing__c);
                caseMap.put('AppealDocketNumber',cse.EA_Appeal_Docket_Number__c);
                                
                /*DHC-4629 start*/
                if(cse.EA_Reason_for_Denial__c != null) {
                    Set<String> denialReasons = new Set<String>(cse.EA_Reason_for_Denial__c.split(';'));
                    if(denialReasons.contains('You did not present as a household with children or a pregnant woman. 760 CMR 67.02(1)(a),(b).') ||
                       denialReasons.contains('You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).') || 
                       denialReasons.contains('You did not verify identity, Massachusetts residency, relationship. 760 CMR 67.02(1)(c).')) {
                       caseMap.put('hideAppealButton', true);
                    } else {
                       caseMap.put('hideAppealButton', false);
                    }
                } else {
                    caseMap.put('hideAppealButton', false);
                }
                /*DHC-4629 end*/

                 /*DHC-3664 start*/
                Boolean eligibleForRADocs = getEATenantAppStatusHelper(cse,assessmentList,disabilityDetials);
                caseMap.put('EligibleForRADocs',eligibleForRADocs);
                 /*DHC-3664 end*/
                
                /*DHC-4120 start*/
                /*Display Request TESI button on Resume Page*/
                Boolean RequestTESIButton = false;
                if(((caseMapNew.get(cse.Id)?.cases.size() > 0) && cse.Status == 'Family Placed') ||  (cse.EA_ShelterType__c=='CSR Site' || cse.EA_ShelterType__c =='Rapid Shelter')){//){
                    RequestTESIButton = true;                
                }
                  caseMap.put('showRequestTESIButton',RequestTESIButton);
                
            	/*DHC-4120 end*/
                
                /*DHC-4247 start*/
                /*Display Wavier Request button on Resume Page*/
                Boolean showRequestHardshipWaiverButton = false;
				Integer daysSinceCohort = cse.LOS_Cohort__c <> NULL ? cse.LOS_Cohort__c.daysBetween(Date.today()) : NULL;
                if(caseMapNew.get(cse.Id)?.Assessments.size() == 0 && cse.Status == 'Family Placed'&& (daysSinceCohort <> NULL && daysSinceCohort >= 120 && daysSinceCohort <= 160) && cse.Reason_for_Hardship_Waiver__c !='Child under 6' && cse.LOS_Extension_Status__c != 'Hardship Waiver Approved' && cse.Hardship_Waiver_Approval_Number__c != 1 ){
                    showRequestHardshipWaiverButton = true;  
                    
                }
                  caseMap.put('showRequestHardshipWaiverButton',showRequestHardshipWaiverButton); 
                 /*DHC-4247 End*/
                
                //DHC-4584 start
              	Boolean showHardshipReconsideration = false;
                Boolean isEmptyList = caseMapNew.get(cse.Id)?.Assessments.isEmpty();
                if(!isEmptyList && caseMapNew.get(cse.Id)?.Assessments[0]?.AssessmentStatus == 'Denied' ){
                    Date assessmentDeniedDate = (caseMapNew.get(cse.Id)?.Assessments <> NULL) ? caseMapNew.get(cse.Id)?.Assessments[0]?.EA_DateClosed__c : NULL;
                    Integer daysSinceDenied = (assessmentDeniedDate <> NULL) ? assessmentDeniedDate.daysBetween(Date.today()) : NULL;
                    if((daysSinceDenied >= 0 && daysSinceDenied <=7 ) && caseToAssessmentMapNew.get(cse.Id)?.Assessments.size() == 0){
                        showHardshipReconsideration = true;
                        caseMap.put('HWRAssessmentId',caseMapNew.get(cse.Id)?.Assessments[0]?.Id);
                    }
                }
                caseMap.put('showHardshipReconsideration',showHardshipReconsideration);
                //DHC-4584 ends
                                
                /*DHC-4120 & DHC-4121 start*/
                /*Display Condition for TESI Extension & TESI Return button on Resume Page*/
                Boolean TESIExtensionButton = (cse.EA_Expected_TESI_Return_Date__c >= Date.today()) ? true : false;
                caseMap.put('TESIExtensionButton', TESIExtensionButton);
                /*DHC-4120 & DHC-4121 end*/   
                
                 /*DHC-3564 start*/
				Boolean isEligibleForEAAppeal = false;
                if(caseMapNew.get(cse.Id)?.Cases_Family__r.size() > 0){
                    isEligibleForEAAppeal = true;
                } else if(caseMapNew.get(cse.Id)?.NonComplianceEvents__r.size() > 0){
				    isEligibleForEAAppeal = true;
                }
                 caseMap.put('IsEligibleForEAAppeal',isEligibleForEAAppeal);
          	    /*DHC-3564 end*/
            }
            
            /*DHC-3735 start*/
            if(string.isNotBlank(type)){
                caseMap.put('caseType', type);
            }
            /*DHC-3735 end*/

            if(cse.CreatedBy.User_Type__c=='Tenant Advocate'){
                caseMap.put('applicantName', cse.renters_contact__r.name);
            }
            else{
                caseMap.put('applicantName', cse.Contact.Name);
            }
            
            caseMap.put('isLOIEligible__c',cse.isLOIEligible__c);
            caseMap.put('subStatus','Under Review'); /*DHC-4616 Start*/
            List<string> subStatusList = new  List<string>{Label.Request_Additional_info_from_tenant, Label.Request_Additional_Doc_from_landlord, Label.Request_Additional_Doc_from_Tenant, Label.Request_Additional_Info_from_Landlord};
                if(!string.isBlank(cse.Step_3_Status__c) && cse.Citizen_Portal_Status__c == Label.Under_Review && cse.Status =='Funding Decision' && subStatusList.Contains(cse.Step_3_Status__c) ){
                    caseMap.put('subStatus',+ Label.Under_Review + ' – '+ cse.Step_3_Status__c);
                } else if(!string.isBlank(cse.Step_2_Status__c) &&  cse.Citizen_Portal_Status__c == Label.Under_Review && cse.Status =='QA/QC Review' && subStatusList.Contains(cse.Step_2_Status__c)){
                    caseMap.put('subStatus',+ Label.Under_Review + ' – '+ cse.Step_2_Status__c);
                }else if(!string.isBlank(cse.Step_1_Status__c) && cse.Citizen_Portal_Status__c == Label.Under_Review && cse.Status =='Application Review' && subStatusList.Contains(cse.Step_1_Status__c)){
                    caseMap.put('subStatus',+ Label.Under_Review + ' – '+ cse.Step_1_Status__c);
                } /* DHC-4616 END */
            lst.addAll(getTenantAppStatusHelper(cse,caseMap,unitDetails));
            /*if(cse.RecordType.Name=='Landlord Application'){
            caseMap.put('TenantName',cse.First_Name__c+' '+cse.Last_Name__c);
            }
            else if(cse.Renters_Contact__c!=null  && cse.Renters_Contact__r.Name!=null){
            caseMap.put('TenantName', cse.Renters_Contact__r.Name);     
            }
            Set<String> setOfDeniedValues = new Set<String>{'Denied','Negada', 'Te Refize', 'Отклонено', '否決', 'បានបដិសេធ', 'Từ chối'};
            Set<String> setOfApprovedValues = new Set<String>{'Approved','Aprovado', 'Te Apwouve', 'Утверждено', '批准', 'បានអនុម័ត', 'Chấp thuận', 'Aprobada'};
            Datetime parentClosedDate;
            if(cse.parent.closeddate !=null){
            parentClosedDate = cse.parent.closeddate.addDays(14);
            }
            if((setOfDeniedValues.contains(cse.Status) && datetime.now() <=  cse.closedDate.addDays(14)) || (cse.RecordType.Name=='Appeal' && datetime.now() <= parentClosedDate)){
            isAppealEligible = 'Yes';
            }

            if(setOfApprovedValues.contains(cse.Status) &&  datetime.now() <= cse.closedDate.addDays(90)){
            isLOIEligible = 'Yes';
            }

            caseMap.put('isAppealEligible', isAppealEligible);
            caseMap.put('isLOIEligible', isLOIEligible);

            for(Unit_Details__c unit:unitDetails){
            if(unit.Case__c == cse.Id && unit.City__c != null){
            caseMap.put('address', unit.Street__c + (String.isEmpty(unit.Apartment__c) ? '' : ', ' + unit.Apartment__c) + (String.isEmpty(unit.City__c) ? '' : ', ' + unit.City__c) + (String.isEmpty(unit.State__c) ? '' : ', ' + unit.State__c) + unit.Zipcode__c);    
            }
            }
            if(cse.City__c != null ){
            caseMap.put('address', cse.Street__c + (String.isEmpty(cse.Apartment__c) ? '' : ', ' + cse.Apartment__c) + (String.isEmpty(cse.City__c) ? '' : ', ' + cse.City__c) + (String.isEmpty(cse.State__c) ? '' : ', ' + cse.State__c) + cse.ZipCode__c);     
            }
            lst.add(caseMap);  */ 
        }
       
        output.put('records',lst);
    } 

     /*DHC-3664 start*/
     /**
     * @description Determines EA tenant eligibility for reasonable accommodation documents
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static Boolean getEATenantAppStatusHelper(Case cse,List<Assessment> assessmentList,List<PersonDisability__c> disabilityDetials){
        Map<Id,PersonDisability__c> disabilitiesMap = new Map<Id,PersonDisability__c>();
        Map<Id,Assessment> assessmentMap = new Map<Id,Assessment>();
        Map<Id,Assessment> incompletedAssessmentMap = new Map<Id,Assessment>();
        Map<Id,Contact> contactMap = new Map<Id,Contact>();
            if(assessmentList.size() > 0){
                for(Assessment acs : assessmentList){
                    assessmentMap.put(acs.EA_ChildAssessmentCaseNumber__c,acs);
                    if(acs.AssessmentStatus != 'Completed'){
                        incompletedAssessmentMap.put(acs.EA_ChildAssessmentCaseNumber__c,acs);
                    }
                }
            }
            if(disabilityDetials.size() >0 ){
                for(PersonDisability__c pd : disabilityDetials){
                    disabilitiesMap.put(pd.Case__c,pd);
                }
            }
                if(disabilitiesMap.get(cse.Id) != NULL && assessmentMap.get(cse.Id) == NULL){ return true;
                }
                else if(assessmentMap.get(cse.Id) != NULL && incompletedAssessmentMap.get(cse.Id) != NULL){return true;
                }
                else{
                    return false;
                }
    } 
     /*DHC-3664 end*/
    
    //seperated method to resolve Cognitive complexity
    /**
     * @description Retrieves tenant application status for EA and non-EA programs
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static List<Map<String, Object>> getTenantAppStatusHelper(case cse, Map<String, Object> caseMap, List<Unit_Details__c> unitDetails){
        String isAppealEligible = 'No';
        String isLOIEligible = 'No';
        String showAppealForShelter='No';
        List<Map<String, Object>> lst = new List<Map<String, Object>>(); 
        if(cse.RecordType.Name=='Appeal' && cse.parent.RecordType.Name=='EA Family Shelter'){
            showAppealForShelter='Yes';
            caseMap.put('showAppealForShelter',showAppealForShelter);
        }
        
        if(cse.RecordType.Name=='Landlord Application'){
            caseMap.put('TenantName',cse.First_Name__c+' '+cse.Last_Name__c);
        }
        else if(cse.Renters_Contact__c!=null  && cse.Renters_Contact__r.Name!=null){
            caseMap.put('TenantName', cse.Renters_Contact__r.Name);     
        }
        Set<String> setOfDeniedValues = new Set<String>{'Denied','Negada', 'Te Refize', 'Отклонено', '否決', 'បានបដិសេធ', 'Từ chối'};
            Set<String> setOfApprovedValues = new Set<String>{'Approved','Aprovado', 'Te Apwouve', 'Утверждено', '批准', 'បានអនុម័ត', 'Chấp thuận', 'Aprobada'};
                Datetime parentClosedDate;
        if(cse.RecordType.Name=='Appeal' && cse.parent.closeddate !=null){
            parentClosedDate = cse.parent.closeddate.addDays(14);
        }
        if((cse.RecordType.Name!='EA Family Shelter' && setOfDeniedValues.contains(cse.Status) && datetime.now() <=  cse.closedDate.addDays(14)) || (cse.RecordType.Name=='Appeal' && datetime.now() <= parentClosedDate)){
            isAppealEligible = 'Yes';
        }
        //  if((cse.RecordType.Name=='EA Family Shelter' && cse.ClosedDate != Null && datetime.now() <=  cse.closedDate.addHours(1))){
        //    isAppealEligible = 'Yes';
        // }
        if(setOfApprovedValues.contains(cse.Status) &&  datetime.now() <= cse.closedDate.addDays(90)){
            isLOIEligible = 'Yes';
        }
        
        caseMap.put('isAppealEligible', isAppealEligible);
        caseMap.put('isLOIEligible', isLOIEligible);
        
        for(Unit_Details__c unit:unitDetails){
            if(unit.Case__c == cse.Id && unit.City__c != null){
                caseMap.put('address', unit.Street__c + (String.isEmpty(unit.Apartment__c) ? '' : ', ' + unit.Apartment__c) + (String.isEmpty(unit.City__c) ? '' : ', ' + unit.City__c) + (String.isEmpty(unit.State__c) ? '' : ', ' + unit.State__c) + unit.Zipcode__c);    
            }
        }
        if(cse.City__c != null ){
            caseMap.put('address', cse.Street__c + (String.isEmpty(cse.Apartment__c) ? '' : ', ' + cse.Apartment__c) + (String.isEmpty(cse.City__c) ? '' : ', ' + cse.City__c) + (String.isEmpty(cse.State__c) ? '' : ', ' + cse.State__c) + cse.ZipCode__c);     
        }
        lst.add(caseMap);
        return lst;
    }
    
    
    //Method which invokes validation
    public static void DeleteValidation(List<SObject> sObjList){
        String loggedInUser = UserInfo.getUserName();
        for(SObject sobj: sObjList){
            if(!loggedInUser.equals(Label.SystemAdminUserName))
            {
                sobj.addError(System.Label.EA_ErrorMessageForDeletingRecord);/*Add Error should use custom labels- Added By Neha review Now: fix*/
            }
        }
    }
    
    //Method which invokes validation 
    public static void caseReadyforPaymentValidation(Map<Id, Case> caseOldMap, Map<Id, Case> caseNewMap) {
        Set<Id> caseIds = new Set<Id>();
        
        for(Case cs: caseNewMap.values()){
            if(caseOldMap.get(cs.id).Status != cs.Status && cs.status == 'Ready for Payment' &&  cs.application_Type__c == 'Tenant') {
                caseIds.add(cs.Id);
            }
        }
        
        if(caseIds.size() > 0) {
            List<Payment__c> pymntIds = [Select Id, Case__c From Payment__c where Case__c IN : caseIds and Status__c = 'Verified By Worker' WITH SECURITY_ENFORCED LIMIT 50000];
            
            if(pymntIds.size() == 0) {
                for(Id csId: caseIds){
                    caseNewMap.get(csId).addError(System.Label.ReadyforPaymentError);
                }
            }
        }
    }
    
    //DHC-1936 -Make Case Comments unDeletable and unEditable
    
    public static void restrictCaseManagerToModifyCaseComment(List<CaseComment> caseCommentList,string action){
        String usrProfileName = [select u.Profile.Name from User u where u.id = :Userinfo.getUserId() LIMIT 1].Profile.Name;
        if(!caseCommentList.isEmpty()){
            for(CaseComment cc :caseCommentList){
                if(string.IsNotBlank(usrProfileName) && string.IsNotBlank(action) && usrProfileName =='Case Manager' && action =='Update'){
                    cc.addError(System.Label.EA_ErrorMessageCaseCommentsNotEditable);/*Add Error should use custom labels- Added By Neha review Now: fix*/
                } else if(string.IsNotBlank(usrProfileName) && string.IsNotBlank(action) && usrProfileName =='Case Manager' && action =='Delete'){
                    cc.addError(System.Label.EA_ErrorMessageCaseCommentsNotRemovable);/*Add Error should use custom labels- Added By Neha review Now: fix*/
                }
            }
        }       
    } 
    // Commenting method as this is no longer used 
    /* public static void updateCaseOnAnonymousDocUpload(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) { 
String caseId = String.valueOf(input.get('GuestCaseId'));
Map<String, Object> Params = new Map<String, Object>();
if(caseId != null){
Params.put('caseIdFromAnonymousFlow',caseId);           
Flow.Interview.UpdateCaseStatusFromAnonymousDocUpload updateCaseStatusFlow = new Flow.Interview.UpdateCaseStatusFromAnonymousDocUpload(Params);
updateCaseStatusFlow.start();                       
}
}   */  
    /**
     * @description Retrieves tenant data for ID.me verification process
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getTenantDataForIdMe(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        List<Case> caseList = [SELECT id,contactId FROM Case WHERE createdbyID =: UserInfo.getUserId() AND 
                               (ID_me_Verification__c ='Requested by Worker' OR ID_me_Verification__c ='Requested by Pallium') 
                               AND (contact.ID_me_Verification__c ='Requested by Worker' OR contact.ID_me_Verification__c ='Requested by Pallium') WITH SECURITY_ENFORCED LIMIT 50000];
        integer caseRequiresIdMeVerificationResult = caseList.size() >0 ? caseList.size() : 0;
        if(caseList.size() > 0 ){
            string tenantId = string.isNotBlank(caseList[0].contactId) ? caseList[0].contactId : null;
            output.put('tenantId',tenantId);
            output.put('caseRequiresIdMeVerification',caseRequiresIdMeVerificationResult);
        }
    }
     /**
     * @description Invocable method to call ID.me API for identity verification
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    @invocablemethod(label='callIdME')
    public static void callIdME(List<String> lstAuthCodeIdME){
        
        String accessToken;
        try {
            Http http = new Http();
            HttpRequest requestStep3 = new HttpRequest();
            requestStep3.setEndpoint(Label.idMeUrlOAuth);
            requestStep3.setMethod('POST');
            requestStep3.setHeader('Content-Type', 'application/json;charset=UTF-8');
             String requestBody='{"code":"'+lstAuthCodeIdME[0]+Label.idMeBodyRequest;
            requestStep3.setBody(requestBody);/*Avoid hardcoded credentials in request end points. - Added as part of review now fix:Neha*/
            HttpResponse response3 = http.send(requestStep3);
            Map<String, String> valuesStep3 = (Map<String, String>) JSON.deserialize(response3.getBody(), Map<String, String>.class);
            accessToken = valuesStep3.get('access_token');
            getIdMEResponse(accessToken,http);
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('callIdME -> access token', className, accessToken, 'Error');
        } 
    }
    /**
     * @description Processes ID.me API response to extract user attributes
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/    
    public static void getIdMEResponse(String accessToken, Http http){
        HttpRequest requestStep4 = new HttpRequest();
        requestStep4.setEndpoint(Label.idMeUrlAttributes+accessToken);
        requestStep4.setMethod('GET');
        
        HttpResponse response4 = http.send(requestStep4);
        
        //System.debug('The status code: ' + response4.getStatusCode() + ' ' + response4.getStatus());
        
        
        
        Map<String, Object> mapIntegrationReturned = (Map<String, Object>) JSON.deserializeUntyped(response4.getBody());
        // System.debug(response4.getBody());
        Object mapIntegrationAttributes = (Object) mapIntegrationReturned.get('attributes');
        List<Object> lstIntegrationAttributes = (List<Object>)mapIntegrationAttributes;
        
        String firstName;
        String lastName;
        String tenantId;
        String uniqueIdentifier;
        // Date requestedDate;
        
        if(lstIntegrationAttributes != null){
            for(Object varObject : lstIntegrationAttributes){
                
                String serializeObj = JSON.serialize(varObject);
                Map<String, String> mapObjAttr = (Map<String, String>) JSON.deserialize(serializeObj, Map<String, String>.class);
                // System.debug('mapObjAttr >> ' + JSON.serializePretty(mapObjAttr));
                if(mapObjAttr.get('handle') == 'fname'){
                    firstName = mapObjAttr.get('value');
                }
                if(mapObjAttr.get('handle') == 'lname'){
                    lastName = mapObjAttr.get('value');
                }
                if(mapObjAttr.get('handle') == 'identifier'){
                    tenantId = mapObjAttr.get('value');
                }
                if(mapObjAttr.get('handle') == 'uuid'){
                    uniqueIdentifier = mapObjAttr.get('value');
                }
            }
            
            callUpdateFlow(firstName,lastName,tenantId,uniqueIdentifier, 'ID.me response -> ' + response4.getBody() + ' Access Token -> ' + accessToken);
        }
    }
     /**
     * @description Calls flow to update tenant records with ID.me verification data
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void callUpdateFlow(String firstname, String lastname, String tenantId,String uniqueIdentifier, String idmeResponseLogResponse){
        try
        {Map<String, Object> params = new Map<String, Object>();
        params.put('tenantId',tenantId);
        params.put('firstNameIdME',firstname);
        params.put('lastNameIdME',lastname);
        params.put('uniqueIdentifier', uniqueIdentifier);
        params.put('idmeResponseLogResponse', idmeResponseLogResponse);
        
        Flow.Interview idmeFlow = new Flow.Interview.IdMENamesUpdate(params);
        idmeFlow.start();
         }catch (Exception e) {/*No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('ERAPApplicationController', 'callUpdateFlow', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
    /**
     * @description Retrieves related contacts for landlord and property management scenarios
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    @Auraenabled(cacheable=true)
    public static List<Contact> getRelatedContacts(Id contactId) {
        Contact con = [Select Id, AccountId,Contact_Type__c,Account.ParentId  from Contact where Id =: contactId WITH SECURITY_ENFORCED LIMIT 1];
        List<Contact> relatedContacts = new List<Contact>();
        if(con.Contact_Type__c == 'Property Manager' || con.Contact_Type__c == 'Landlord Advocate' || Test.isrunningtest()){
            if(!String.isBlank(con.AccountId )){
                relatedContacts = [Select Id, name,email, phone, title from Contact where account.ParentId =: con.AccountId WITH SECURITY_ENFORCED LIMIT 50000];
            }
        }
        else if(con.Contact_Type__c == 'Owner' || Test.isrunningtest()){
            if(!String.isBlank(con.Account.ParentId )){
                relatedContacts = [Select Id, name,email, phone, title from Contact where account.ParentId =: con.Account.ParentId and Id != :contactId WITH SECURITY_ENFORCED LIMIT 50000];
            }
        }
        return relatedContacts;
    }
    
    /**
     * @description Retrieves custom label values for HomeBase program certification
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getCustomLabelsValuesHomeBase(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        
        output.put('Certification',Label.Certification);
        
        output.put('applicationCertification',Label.applicationCertification);
        output.put('ApplicationCertificationInformationText',Label.ApplicationCertificationInformationText);
        output.put('ApplicationCertificationInformationText1',Label.ApplicationCertificationInformationText1);
        output.put('ApplicationCertificationInformationText2',Label.ApplicationCertificationInformationText2);
        output.put('ApplicationCertificationInformationText3',Label.ApplicationCertificationInformationText3);
        output.put('ApplicationCertificationInformationText4',Label.ApplicationCertificationInformationText4);
        output.put('ApplicationCertificationInformationText5',Label.ApplicationCertificationInformationText5);
        
        output.put('ProgramParticipantObligationsConsent',Label.ProgramParticipantObligations);
        output.put('ProgramParticipantObligations1',Label.ProgramParticipantObligations1);
        output.put('ProgramParticipantObligations2',Label.ProgramParticipantObligations2);
        output.put('ProgramParticipantObligations3',Label.ProgramParticipantObligations3);
        output.put('ProgramParticipantObligations4',Label.ProgramParticipantObligations4);
        
        output.put('AgreementbyParticipantConsent',Label.AgreementbyParticipant);
        output.put('AgreementbyParticipant1',Label.AgreementbyParticipant1);
        output.put('AgreementbyParticipant2',Label.AgreementbyParticipant2);
        
        output.put('VoluntaryAuthorizationConsent',Label.VoluntaryAuthorization);
        output.put('VoluntaryAuthorization1',Label.VoluntaryAuthorization1);
        output.put('VoluntaryAuthorization2',Label.VoluntaryAuthorization2);
        output.put('VoluntaryAuthorization2_Delta',Label.VoluntaryAuthorization2_Delta);
        output.put('VoluntaryAuthorization3',Label.VoluntaryAuthorization3);
        output.put('VoluntaryAuthorization4',Label.VoluntaryAuthorization4);
        output.put('VoluntaryAuthorization5',Label.VoluntaryAuthorization5);
        
        output.put('SignedBy1',Label.SignedByHTML);
        output.put('SignedDate1',Label.SignedDateHTML);
        
    }
    
     /**
     * @description Retrieves custom label values for non-HomeBase programs
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getCustomLabelsValuesNonHomeBase(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        
        output.put('Certification',Label.Certification);
        
        output.put('applicationCertification',Label.applicationCertification);
        output.put('statementOfAffirmation',Label.statementOfAffirmation);
        output.put('AdvocateAffirmation1',Label.AdvocateAffirmation1);
        output.put('AdvocateAffirmation2',Label.AdvocateAffirmation2);
        output.put('AdvocateAffirmation3',Label.AdvocateAffirmation3);
        output.put('Authorization_and_Release',Label.Authorization_and_Release);
        output.put('AuthorizationAndRelease1',Label.AuthorizationAndRelease1);
        output.put('AuthorizationAndRelease2',Label.AuthorizationAndRelease2);
        output.put('AuthorizationAndRelease3',Label.AuthorizationAndRelease3);
        output.put('AuthorizationAndRelease3_Delta',Label.AuthorizationAndRelease3_Delta);
        output.put('AuthorizationAndRelease4',Label.AuthorizationAndRelease4);
        output.put('ParticipantObligations',Label.ParticipantObligations);
        output.put('ParticipantObligations1',Label.ParticipantObligations1);
        output.put('ParticipantObligations2',Label.ParticipantObligations2);
        output.put('ParticipantObligations2_Delta',Label.ParticipantObligations2_Delta);
        output.put('ParticipantObligations3',Label.ParticipantObligations3);
        output.put('ParticipantObligations3_Delta',Label.ParticipantObligations3_Delta);
        
        output.put('AdvocateCertification',Label.AdvocateCertification);
        output.put('AdvocateCertification1',Label.AdvocateCertification1);
        output.put('AdvocateCertification2',Label.AdvocateCertification2);
        output.put('AdvocateCertification3',Label.AdvocateCertification3);
        output.put('AdvocateCertification4',Label.AdvocateCertification4);
        output.put('AdvocateCertification5',Label.AdvocateCertification5);
        output.put('AdvocateCertification7',Label.AdvocateCertification7);
        output.put('AdvocateCertification7_Delta',Label.AdvocateCertification7_Delta);
        output.put('AdvocateCertification8',Label.AdvocateCertification8);
        output.put('AdvocateCertification8_Delta',Label.AdvocateCertification8_Delta);
        output.put('AdvocateCertification6',Label.AdvocateCertification6);
        
        output.put('SignedBy1',Label.SignedByHTML);
        output.put('SignedDate2',Label.SignedDateHTML);
        
        
    }
    
     /**
     * @description Retrieves custom label values for landlord certification screens
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/
    public static void getCustomLabelsValuesLandlord(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        
        output.put('StatementsOfAffirmations',Label.StatementsOfAffirmations);
        output.put('SignSubHeading',Label.SignSubHeading);
        output.put('LandlordAffrimation1',Label.LandlordAffrimation1);
        output.put('LandlordAffrimation12',Label.LandlordAffrimation12);
        output.put('LandlordAffrimation2',Label.LandlordAffrimation2);
        output.put('LandlordAffrimationSharingInfo',Label.LandlordAffrimationSharingInfo);
        output.put('LandlordAffrimationTrue',Label.LandlordAffrimationTrue);
        output.put('LandlordAffrimationAuthorized',Label.LandlordAffrimationAuthorized);
        output.put('LandlordAffrimationFunds',Label.LandlordAffrimationFunds);
        output.put('LandlordAffrimationEligibility',Label.LandlordAffrimationEligibility);
        output.put('LandlordAffirmationReinstate',Label.LandlordAffirmationReinstate);
        output.put('LandlordAffirmationEviction',Label.LandlordAffirmationEviction);
        output.put('LandlordAffirmationComply',Label.LandlordAffirmationComply);
        output.put('LandlordAffirmationReturn',Label.LandlordAffirmationReturn);
        output.put('LandlordAffirmationReturnBalance',Label.LandlordAffirmationReturnBalance);
        output.put('LandlordAffirmationPrecludes',Label.LandlordAffirmationPrecludes);
        output.put('LandlordAffrimation3',Label.LandlordAffrimation3);
        output.put('LandlordAdvocateConsentMain',Label.LandlordAdvocateConsentMain);
        
        output.put('Affirmation01',Label.Affirmation01);
        output.put('Affirmation02',Label.Affirmation02);
        output.put('Affirmation03',Label.Affirmation03);
        
        output.put('SignedBy1',Label.SignedByHTML);
        output.put('SignedDate2',Label.SignedDateHTML);
        
    }
    
    /** 
		This method is used to get RA Documents which are associated to RA Assessmemts which are shown in RA Upload Documents screen which is invkoed from Resume screen Upload RA Document Button
		This method is used to get Contact Attachments which are shown in edit mode
	**/
    public static void getUploadedRADocs(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String,List<Object>> filesMap = new Map<String,List<Object>>();
        List<Object> files27 = new List<Object>();
        List<Object> allUploadedFiles = new List<Object>();
        String caseId = String.valueOf(options.get('CaseId'));
        String parentAssessmentId = String.valueOf(options.get('ParentAssessmentRecId')); // Added as part of DHC-4877
        Set<Id> contactIds = new Set<Id>();
        Map<Id, String> contactMap = new  Map<Id, String>();
        if(!String.isEmpty(caseId)) { 
            //DHC-4301 changes start
               List<Case_Family__c> caseFamilyList = [SELECT Id,Contact__c,Contact__r.Name FROM Case_Family__c 
                                                      WHERE Case__c =: caseId AND 
                                                      Status__c NOT IN('Removed','Denied') AND
                                                      Contact__r.EA_Is_this_person_still_part_household__c <> 'No'
                                                      WITH SECURITY_ENFORCED LIMIT 50000];
               if(!caseFamilyList.isEmpty()){
                for(Case_Family__c cf : caseFamilyList){
                    contactIds.add(cf.Contact__c);
                    contactMap.put(cf.Contact__c, cf.Contact__r.Name);
                }
            }
   			//DHC-4301 changes end
            if(parentAssessmentId <> NULL || !contactIds.isEmpty()){
                List<ContentDocumentLink> contentDocumentLink  = new List<ContentDocumentLink>();
                contentDocumentLink  = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink  Where (LinkedEntityId =: parentAssessmentId OR LinkedEntityId IN: contactIds) WITH SECURITY_ENFORCED LIMIT 50000];
                Map<String,String> contentDocumentLinkMap = new Map<String,String>();
                Map<String,String> contentDocumentLinkMap1 = new Map<String,String>();
                Map<String,String> contentDocumentLinkMap2 = new Map<String,String>();
                List<String> docIds = new List<String>();
                for(ContentDocumentLink contentDocumentLinkObj: contentDocumentLink) {
                    docIds.add(contentDocumentLinkObj.ContentDocumentId);
                    contentDocumentLinkMap.put(contentDocumentLinkObj.ContentDocumentId,contentDocumentLinkObj.LinkedEntityId);

                }
                
                if(!docIds.isEmpty()){
                    List<ContentVersion> contentVersion  = [SELECT Title, FileExtension, ContentDocumentId, Id, ContentSize,CreatedDate FROM ContentVersion 
                                                            Where ContentDocumentId=:docIds WITH SECURITY_ENFORCED Order By CreatedDate LIMIT 50000]; //ApexCRUDViolation fix
                    List<Object> fileuploads = null;
                    Map<String,Object> uploadFiles = new Map<String,Object>();
                    Map<String,Object> fileAttributes = null;
                    Map<String,Object> fileAttributesRA = null;  // Added as part of DHC-4877
                    
                    
                    for(ContentVersion contentVersionObj : contentVersion){
                        fileAttributes = new Map<String,Object>();
                        fileAttributesRA = new Map<String,Object>();  // Added as part of DHC-4877
                        fileuploads = new List<Object>(); 
                        
                        //DHC-4301 changes start
                        if(contactMap <> NULL && !contentVersionObj.Title.contains('RARequest') ){
                            fileAttributes.put('HouseholdMemberName',contactMap.get(contentDocumentLinkMap.get(contentVersionObj.ContentDocumentId))); 
                            fileAttributes.put('size', contentVersionObj.ContentSize);
                            fileAttributes.put('vId', contentVersionObj.Id);
                            fileAttributes.put('isFileUploaded', false);
                            fileAttributes.put('UploadedOn', contentVersionObj.CreatedDate.format('MM/dd/yyyy'));
                            fileAttributes.put('data', contentVersionObj.ContentDocumentId); 
                            fileAttributes.put('LinkedEntityId',contentDocumentLinkMap.get(contentVersionObj.ContentDocumentId));
                        }
                        //DHC-4301 changes end
                        //Added as part of DHC-4877
                        if(contentVersionObj.Title.contains('RARequest')){
                            fileAttributesRA.put('size', contentVersionObj.ContentSize);
                            fileAttributesRA.put('vId', contentVersionObj.Id);
                            fileAttributesRA.put('isFileUploaded', false);
                            fileAttributesRA.put('UploadedOn', contentVersionObj.CreatedDate.format('MM-dd-yyyy'));
                            fileAttributesRA.put('deleteLabel','Delete '+contentVersionObj.Title.replace('RARequest-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributesRA.put('filename', contentVersionObj.Title.replace('RARequest-','')+'.'+contentVersionObj.FileExtension);
                            files27.add(fileAttributesRA);
                            
                        }
                        //DHC-4301 changes start
                         else if(contentVersionObj.Title.contains('ProofOfIdentity')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofOfIdentity-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofOfIdentity-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.EA_ProofofIdentity);
                            allUploadedFiles.add(fileAttributes);
   
                        }
                         else if(contentVersionObj.Title.contains('ProofofLawfulStatus')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofLawfulStatus-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofofLawfulStatus-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.EA_ProofofImmigrationstatus);
                            allUploadedFiles.add(fileAttributes);
                              
                        }
                         else if(contentVersionObj.Title.contains('ProofofResidency')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofResidency-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofofResidency-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.EA_ProofofResidency);
                            allUploadedFiles.add(fileAttributes);
                           
                        }
                         else if(contentVersionObj.Title.contains('ProofofIncomeandAssets')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofIncomeandAssets-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofofIncomeandAssets-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.EA_ProofofIncomeandAssets);
                            allUploadedFiles.add(fileAttributes);
                           
                        }
                         else if(contentVersionObj.Title.contains('OtherDocuments')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('OtherDocuments-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('OtherDocuments-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.UploadSupportingDocuments);
                            allUploadedFiles.add(fileAttributes);
                             
                        }
                        else if(contentVersionObj.Title.contains('ProofofSSN')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofSSN-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofofSSN-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.Proof_of_Social_Security);
                            allUploadedFiles.add(fileAttributes);
                             
                        }
                       else if(contentVersionObj.Title.contains('ProofofImmigrationstatus')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofofImmigrationstatus-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofofImmigrationstatus-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.EA_ProofOfImmigrationStatusText);
                            allUploadedFiles.add(fileAttributes);
                        }
                        else if(contentVersionObj.Title.contains('ProofOfIncome')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('ProofOfIncome-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('ProofOfIncome-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentType',System.Label.ProofOfIncome);
                            allUploadedFiles.add(fileAttributes);
                        }
                       
                        //DHC-4301 changes end
                    } 
                }
            }
   
        }
        if(files27.size() == 0){
            output.put('ReasonableAccomodationFilesPresent', false);
        }
        else{
            output.put('ReasonableAccomodationFiles', files27);
            output.put('RARequest_Files', files27);
            output.put('ReasonableAccomodationFilesPresent', true);
        }
        
        //DHC-4301 changes start
        if(allUploadedFiles.size() == 0){
            output.put('UploadedFilesPresent', false);
        }
        else{
            output.put('UploadedFilesOnContact', allUploadedFiles);
            output.put('UploadedFilesPresent', true);
        }
        //DHC-4301 changes end
    }


      /**
     * @description Creates tasks for case management and workflow automation
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Neha*/    
    public static void createTask(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){

        try {
            String CaseOwner = (String)options.get('CaseOwnerId');
            String HomeLessCoordinatorSupervisor = (String)options.get('HomeLessCoordinatorSupervisorId');
            String CaseId = (String)options.get('CaseId');
            String taskDueDate = String.valueOf(options.get('taskDueDate'));
            String taskPriority = (String)options.get('taskPriority');
            String taskStatus = (String)options.get('taskStatus');
            String taskSubject = (String)options.get('taskSubject');
           
            Map<String, String> params = new Map<String, String>();
            params.put('CaseOwner', CaseOwner);
            params.put('HomeLessCoordinatorSupervisor', HomeLessCoordinatorSupervisor);
            params.put('CaseId', CaseId);
            params.put('DueDate', taskDueDate);
            params.put('taskPriority', taskPriority);
            params.put('taskStatus', taskStatus);
            params.put('taskSubject', taskSubject);

            Flow.Interview.HASTaskReassigned hasTaskReassigned = new Flow.Interview.HASTaskReassigned(params);
            hasTaskReassigned.start();
            
        } catch (Exception ex) {
            //system.debug('Error >> '+ex.getMessage()+ ' Line Number > '+ex.getLineNumber());
            output.put('ex.message()',ex.getMessage());
            throw ex;
        }


    }

          /**
     * @description getValuesCasesNumber for case management and workflow automation
     *//*ApexDoc comments at Class and method level. - Added as part of review now fix:Eduardo*/    
    public static void getValuesCasesNumber(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){

        try {
            List < Map < String, String >> UIoptions = new List < Map < String, String >> ();
            for(Case varCase : [SELECT Id, CaseNumber FROM Case WHERE Record_Type_Name__c = 'EA_Family_Shelter' WITH SECURITY_ENFORCED LIMIT 20]){// Added WITH SECURITY_ENFORCED as part of ApexCRUDViolation violation fix
                Map < String, String > tempMap = new Map < String, String > ();
                tempMap.put('name', varCase.Id);
                tempMap.put('value', varCase.CaseNumber);
                UIoptions.add(tempMap);
            }

            output.put('options', UIoptions);
            
        } catch (Exception ex) {
            //system.debug('Error >> '+ex.getMessage()+ ' Line Number > '+ex.getLineNumber());
            output.put('ex.message()',ex.getMessage());
            throw ex;
        }


    }
    /** @description Retrieves all cases related to the same Person Account as the provided case
     * Used by eaPersonAccountRelatedCases LWC component to display related cases in a data table
     */
     @AuraEnabled(cacheable=true)
    public static List<Case> getPersonAccountRelatedCases(Id caseId) {
        try {
            // Get the current case to find its Person_Account__c
            Case currentCase = [SELECT Id, Person_Account__c,Renters_Contact__r.Person_Account__c FROM Case WHERE Id = :caseId WITH SECURITY_ENFORCED LIMIT 1];
            
            // If no Person_Account__c, return empty list
            if (currentCase.Renters_Contact__r.Person_Account__c == null) {
                return new List<Case>();
            }
            
            //Get all renters contact associated to the person account
            Map<Id,Contact> conMap = new Map<Id,Contact>([SELECT Id FROM Contact WHERE Person_Account__c = :currentCase.Renters_Contact__r.Person_Account__c
                WITH SECURITY_ENFORCED
                LIMIT 49999]);
            
            // Get all cases related to the same Person Account (including current case)
            return [
                SELECT Id, CaseNumber, CreatedDate, Status, EA_Case_Sub_Status__c, Record_Type_Name__c
                FROM Case 
                WHERE Renters_Contact__c = :conMap.KeySet()
                WITH SECURITY_ENFORCED
                ORDER BY CreatedDate DESC
                LIMIT 1000
            ];
            
        } catch (Exception ex) {
             CreateLogMessage.logMessageRecord('classname', 'getPersonAccountRelatedCases', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
            return new List<Case>();
        }
    }
}