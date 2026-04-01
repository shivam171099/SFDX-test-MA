global with sharing class ERAPApplicationController implements omnistudio.VlocityOpenInterface,Callable 
{
    public static final String  classname ='ERAPApplicationController';
    public static final String errorType ='Error';
     public Object call(String action, Map<String, Object> args) {

    Map<String, Object> input = (Map<String, Object>)args.get('input');
    Map<String, Object> output = (Map<String, Object>)args.get('output');
    Map<String, Object> options = (Map<String, Object>)args.get('options');

    return invokeMethod(action, input, output, options);
    }
    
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
        
        return true;
    }
    
    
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
            + ' from ' + objectName ;
        system.debug('soql----'+soql);
        return soql; 
    }  
    
    /*Method to getAccountType*/
    public static void getAccountType(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        User usr = [Select Account.Type From User Where Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
        output.put('type',usr.Account.Type);
        output.put('tyadrVal',true);            
    }
    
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
    
    /*Method to Create Case and Contact - Data from Prescreen & Application Screens */
    public static void createCaseContact(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        
        Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
        String LOIcaseId = String.valueof(input.get('LOIcid'));
        if(checkEligibility(LOIcaseId)){
            if(String.valueof(input.get('isApplyForAssistance')) == 'Yes'){ // For Converted Application Create & Edit
                Case[] csLOILst = database.query(getObjectQuery('Case') + ' Where id= \'' +String.escapeSingleQuotes(LOIcaseId) +'\'');
                system.debug('csLOILst----'+csLOILst);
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
                    Schema.DescribeSObjectResult caseObjAccessCheck = Case.sObjectType.getDescribe();
                    if(Schema.sObjectType.Case.isCreateable()){
                        insert csObjConverted;
                        try {
                            CreateLogMessage.logMessageRecord('csObjConverted', 'csObjConverted', JSON.serialize(csObjConverted), 'Info');
                        } catch(Exception ex){
                            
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
            contentDocumentLink  = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink  Where LinkedEntityId=:caseId LIMIT 50000];
            List<String> docIds = new List<String>();
            for(ContentDocumentLink contentDocumentLinkObj: contentDocumentLink) {
                docIds.add(contentDocumentLinkObj.ContentDocumentId);
            }
            List<ContentVersion> contentVersion  = [SELECT Title, FileExtension, ContentDocumentId, Id, ContentSize,CreatedDate FROM ContentVersion 
                                                    Where ContentDocumentId=:docIds LIMIT 50000];
            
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
        System.debug('Upload Json Values +++' + json.serialize(output));
    }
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
        
        String caseId = String.valueOf(options.get('CaseId'));
        system.debug('caseId > '+caseId);
        if(!String.isEmpty(caseId)) { 
            List<ContentDocumentLink> contentDocumentLink  = new List<ContentDocumentLink>();
            contentDocumentLink  = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink  Where LinkedEntityId=:caseId LIMIT 50000];
            system.debug('contentDocumentLink > '+contentDocumentLink);
            List<String> docIds = new List<String>();
            for(ContentDocumentLink contentDocumentLinkObj: contentDocumentLink) {
                docIds.add(contentDocumentLinkObj.ContentDocumentId);
            }
            List<ContentVersion> contentVersion  = [SELECT Title, FileExtension, ContentDocumentId, Id, ContentSize,CreatedDate FROM ContentVersion 
                                                    Where ContentDocumentId=:docIds LIMIT 50000];
            
            system.debug('contentVersion > '+contentVersion);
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
                } else if(contentVersionObj.Title.contains('ProofOfIncome')){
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
                
                system.debug('fileAttributes > '+fileAttributes);
                system.debug('files1 > '+files1);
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
        
        // System.debug('Upload Json Values +++' + json.serialize(output));
    }
    
    public static void updateDocumentTitle(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        String fileName = String.valueOf(options.get('filename'));
        String caseId = String.valueOf(options.get('caseId'));
        String recordId = String.valueOf(options.get('idForConDocumentLink'));// summer release fix
        List<contentDocumentLink> contentDocumentLinkList = New List<contentDocumentLink>();
        
        if(!String.isEmpty(fileName)) {
            String fileKey = String.valueOf(options.get('vlcFileKey'));
            system.debug('fileKey---'+fileKey);
            List<Object> files = (List<Object>) input.get(fileKey);
            List<String> docIdlist = new List<string>();
            for (Object file : files) {
                Map<String,Object> fileMap = (Map<String,Object>) file;
                String docId = String.valueOf(fileMap.get('data'));
                docIdlist.add(docId);
            }
            system.debug('docIdlist---'+docIdlist);
            List<ContentDocument> conDocs = [ Select Id, Title From ContentDocument Where Id IN : docIdlist LIMIT 50000];
            List<ContentVersion> conVers = [ Select Id, Title,ContentDocumentId,Related_Case_Id__c From ContentVersion Where ContentDocumentId IN : docIdlist LIMIT 50000];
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
                    conVer.Related_Case_Id__c = caseId;
                    updateConVers.add(conVer);
                }
            }
            
            updateDocumentTitleHelper(contentDocumentLinkList,updateConDocs,updateConVers,docIdlist);
            
        }
    }
    
    public static void updateDocumentTitleHelper(List<contentDocumentLink> contentDocumentLinkList,List<ContentDocument> updateConDocs, List<ContentVersion> updateConVers,List<String> docIdlist){
        if(!contentDocumentLinkList.IsEmpty()){
            
            Database.UpsertResult[] srList;
            // SA TBD 
            srList= Database.upsert(contentDocumentLinkList,false);
            if(srList != null)
                for (Database.UpsertResult sr : srList) { 
                    if (!sr.isSuccess()) {
                        for(Database.Error err : sr.getErrors()) { 
                            System.debug('Error '+ err.getMessage());
                        }
                    }
                }
        }
        if(!updateConDocs.IsEmpty()){
            update updateConDocs;
        }
        if(!updateConVers.IsEmpty()){
            update updateConVers;
        }
        
        //Changes for access starts
        List<ContentDocumentLink> contentDocumnetLinkRecords = [Select Id,ContentDocumentId,LinkedEntityId, ShareType from ContentDocumentLink where ContentDocumentId IN : docIdlist ]; 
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
        List<ContentVersion> conVers = [ Select Id, Title,ContentDocumentId,Related_Case_Id__c From ContentVersion Where ContentDocumentId IN : docIdlist];
        Set<Id> caseIds = new Set<Id>();
        system.debug('conVers----'+conVers);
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
    
    public static void taskCreationHelper(Set<Id> caseIds){
        String eligibleCaseStatus = system.Label.Task_creation_case_status;
        List<String> caseStatusList = eligibleCaseStatus.split(',');
        
        List<Case> eligibleCaseList = [Select Id, status,Step_1_Status__c from case where Id in :caseIds WITH SECURITY_ENFORCED];
        system.debug('eligibleCaseList----'+eligibleCaseList);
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
            system.debug('caseMap ' + caseMap);
            Flow.Interview.createTaskforDocumentReview createTask = new Flow.Interview.createTaskforDocumentReview(caseMap);
            createTask.start();
        }
    }
    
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
            system.debug('caseToUpdate.Applicable_AMI__c--'+caseToUpdate.Applicable_AMI__c);
            system.debug('applicableAMIFromDB---'+applicableAMIFromDBOld);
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
                system.debug('caseToUpdate.Total_household_annual_income__c--'+caseToUpdate.Total_household_annual_income__c);
                system.debug('totalHouseHoldAnnualIncomeFromDB--'+totalHouseHoldAnnualIncomeFromDBOld);
                system.debug('applicableAMIUpdated--->'+applicableAMIUpdated);
                system.debug('totalHouseHoldIncomeUpdated--->'+totalHouseHoldIncomeUpdated);
                if(applicableAMIUpdated || totalHouseHoldIncomeUpdated){
                    
                    update caseToUpdate;
                    system.debug('updated statement executed');
                }
                
            }
            returnVal = 'AMI Calculation Successful.';
        }
        return returnVal;
    }
    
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
            System.debug(e.getMessage());
            return amiValues;
        }
        
    }
    
    public static Decimal getSumTotalAnnualIncome(String caseId){
        AggregateResult totalAnnualIncome = [SELECT SUM(Calculated_Annual_Income__c) FROM Income__c WHERE Case__c =: caseId AND Verification_Status__c = 'Verified by Worker' AND Category__c = 'Income'];
        if((Decimal)totalAnnualIncome.get('expr0') == null){
            return 0;
        }
        return (Decimal)totalAnnualIncome.get('expr0');
    }
    
    public static Decimal getSumOfDeduction(String caseId){
        AggregateResult totalDeductionUpdate = [SELECT SUM(Calculated_Annual_Income__c) FROM Income__c WHERE Case__c =: caseId AND Verification_Status__c = 'Verified by Worker' AND Category__c = 'Deduction'];
        if((Decimal)totalDeductionUpdate.get('expr0') == null){
            return 0;
        }
        return (Decimal)totalDeductionUpdate.get('expr0');
    }
    
    public static Decimal countIncome(String caseId){
        AggregateResult countIncome = [SELECT COUNT(Id) FROM Income__c WHERE Case__c =:caseId  AND Verification_Status__c = 'Verified by Worker' AND Category__c = 'Income'];
        
        return (Decimal)countIncome.get('expr0');
    }
    
    public static void getTenantAppStatus(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {             
        List<Case> csDetails=new List<Case>();
        List<PersonDisability__c> disabilityDetials = new List<PersonDisability__c>();
        List<Assessment> assessmentList = new List<Assessment>();
        List<Contact> conList = new List<Contact>();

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
        
        if(string.isNotBlank(caseId) && (recordTypeEA == 'EA_Family_Shelter' || recordTypeEAAppeal == 'EA_Appeal'))  {        
            csDetails = [SELECT Id,CreatedBy.User_Type__c, ParentId, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.ClosedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE Id=:caseId AND AccountId=:accntId WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 1];
            /*DHC-3664 start*/
            disabilityDetials = [SELECT Id,Case__c FROM PersonDisability__c WHERE Case__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            assessmentList = [SELECT Id,EA_ChildAssessmentCaseNumber__c,EA_ChildAssessmentContactNumber__c,AssessmentStatus FROM Assessment WHERE RecordType.DeveloperName = 'EA_ReasonableAccommodationAssessment' AND EA_ChildAssessmentCaseNumber__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            /*DHC-3664 end*/
        }
        else if(string.isNotBlank(caseId) && String.isBlank(recordTypeEA) && String.isBlank(recordTypeEAAppeal)){
            csDetails = [SELECT Id,CreatedBy.User_Type__c, ParentId, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.ClosedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE Id=:caseId AND AccountId=:accntId WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 1];
        }
        else if(recordTypeEA == 'EA_Family_Shelter' && recordTypeEAAppeal == 'EA_Appeal'){
            /*DHC-3856 start*/
            if(isDelegateUser == 'yes'){
                if(nameofbutton == 'Group Recent Cases'){
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                             Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                             LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                             FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName = 'EA_Family_Shelter' OR RecordType.DeveloperName = 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
                }else If(nameofbutton == 'My Recent Cases' || nameofbutton == ''){
                    csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                             Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                             LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                             FROM Case WHERE AccountId=:accntId AND CreatedBy.Id =:UserInfo.getUserId() AND (RecordType.DeveloperName = 'EA_Family_Shelter' OR RecordType.DeveloperName = 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
                }
            }
            else{
                csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Eligible_for_RA_Appeal__c,EA_Whatareyouappealing__c,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName = 'EA_Family_Shelter' OR RecordType.DeveloperName = 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
            }
            /*DHC-3856 end*/
            /*DHC-3664 start*/
            disabilityDetials = [SELECT Id,Case__c FROM PersonDisability__c WHERE Case__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            assessmentList = [SELECT Id,EA_ChildAssessmentCaseNumber__c,EA_ChildAssessmentContactNumber__c,AssessmentStatus FROM Assessment WHERE RecordType.DeveloperName = 'EA_ReasonableAccommodationAssessment' AND EA_ChildAssessmentCaseNumber__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
            /*DHC-3664 end*/ 
        }
        /*DHC-3735 start*/
        else if(string.isNotBlank(type) && (type == 'RAFT' || type == 'HomeBASE')){
            
            csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,Program_Type__c,Parent_Program_Type__c,RecordType.DeveloperName,Program_Name__c,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case
                         WHERE AccountId=:accntId 
                         AND ((RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal' AND RecordType.DeveloperName != 'Appeal' AND Program_Type__c=:type) 
                              OR (RecordType.DeveloperName='Appeal' AND Parent_Program_Type__c=:type)
                              OR (RecordType.DeveloperName='Letter_Of_Intent' AND Program_Name__c=:type))  WITH SECURITY_ENFORCED 
                         
                         ORDER BY LastModifiedDate desc limit 10];
            
        }
        else{
            
            csDetails = [SELECT Id, ParentId,CreatedBy.User_Type__c, CaseNumber,CreatedDate,LOI_Case_Id__c,Status,Renters_Contact__c,Renters_Contact__r.Name,First_Name__c,Last_Name__c,
                         Citizen_Portal_Status__c,RecordType.Name,Case_Approved_Date__c,ClosedDate,parent.RecordType.Name,parent.CaseNumber,RecordType.DeveloperName,
                         LastModifiedDate,/*Applied_For_Assistance__c,State_Review_LOI__c,*/ Step_1_Status__c,Step_2_Status__c,Step_3_Status__c,Apartment__c,Street__c,State__c,City__c,ZipCode__c,Parent.closedDate,IsClosed,isLOIEligible__c,Contact.Name
                         FROM Case WHERE AccountId=:accntId AND (RecordType.DeveloperName != 'EA_Family_Shelter' AND RecordType.DeveloperName != 'EA_Appeal') WITH SECURITY_ENFORCED ORDER BY LastModifiedDate desc limit 10];
            
        }
        
        /*DHC-3735 end*/
        List<Unit_Details__c> unitDetails = [SELECT Id, Street__c, Apartment__c, City__c, State__c, Zipcode__c, Address_Block__c,
                                             Case__c from Unit_Details__c where Case__c IN :csDetails WITH SECURITY_ENFORCED LIMIT 50000];
        User usr = [SELECT Account.Type FROM User WHERE Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
        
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
            if(cse.RecordType.DeveloperName == 'EA_Family_Shelter' || cse.RecordType.DeveloperName == 'EA_Appeal'){
                caseMap.put('EligibleforAppeal',cse.Eligible_for_RA_Appeal__c);
                caseMap.put('AppealCaseType',cse.EA_Whatareyouappealing__c);
                 /*DHC-3664 start*/
                Boolean eligibleForRADocs = getEATenantAppStatusHelper(cse,assessmentList,disabilityDetials);
                caseMap.put('EligibleForRADocs',eligibleForRADocs);
                 /*DHC-3664 end*/
            }
            
            /*DHC-3735 start*/
            if(string.isNotBlank(type)){
                caseMap.put('caseType', type);
            }
            /*DHC-3735 end*/
            
            if(cse.CreatedBy.User_Type__c=='Tenant Advocate'){
                caseMap.put('applicantName', cse.renters_contact__r.name);}
            else
                caseMap.put('applicantName', cse.Contact.Name);
            
            caseMap.put('isLOIEligible__c',cse.isLOIEligible__c);
            caseMap.put('subStatus','Under Review');
            List<string> subStatusList = new  List<string>{'Request for Additional Information from Tenant','Request for Additional Documents from Landlord','Request for Additional Documents Tenant','Request for Additional Information from Landlord'};
                if(!string.isBlank(cse.Step_3_Status__c) && cse.Citizen_Portal_Status__c == 'Under Review' && cse.Status =='Funding Decision' && subStatusList.Contains(cse.Step_3_Status__c) ){
                    caseMap.put('subStatus',+'Under Review – '+cse.Step_3_Status__c);
                } else if(!string.isBlank(cse.Step_2_Status__c) &&  cse.Citizen_Portal_Status__c == 'Under Review'&& cse.Status =='QA/QC Review' && subStatusList.Contains(cse.Step_2_Status__c)){
                    caseMap.put('subStatus',+'Under Review – '+cse.Step_2_Status__c);
                }else if(!string.isBlank(cse.Step_1_Status__c) && cse.Citizen_Portal_Status__c == 'Under Review'&& cse.Status =='Application Review' && subStatusList.Contains(cse.Step_1_Status__c)){
                    caseMap.put('subStatus',+'Under Review – '+cse.Step_1_Status__c);
                }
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
        System.debug('lst >> ' + JSON.serializePretty(lst));
        output.put('records',lst);
    } 

     /*DHC-3664 start*/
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
    
    
    
    public static void DeleteValidation(List<SObject> sObjList){
        String loggedInUser = UserInfo.getUserName();
        for(SObject sobj: sObjList){
            if(!loggedInUser.equals(Label.SystemAdminUserName))
                sobj.addError('The record can not be deleted');
        }
    }
    
    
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
                    cc.addError('Case Comments are not editable. If you have made a mistake, please add another comment with your correction.');
                } else if(string.IsNotBlank(usrProfileName) && string.IsNotBlank(action) && usrProfileName =='Case Manager' && action =='Delete'){
                    cc.addError('Case Comments are not removable. If you have made a mistake, please add another comment with your correction.');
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
    
    @invocablemethod(label='callIdME')
    public static void callIdME(List<String> lstAuthCodeIdME){
        
        String accessToken;
        try {
            Http http = new Http();
            HttpRequest requestStep3 = new HttpRequest();
            requestStep3.setEndpoint(Label.idMeUrlOAuth);
            requestStep3.setMethod('POST');
            requestStep3.setHeader('Content-Type', 'application/json;charset=UTF-8');
            requestStep3.setBody('{"code":"'+lstAuthCodeIdME[0]+Label.idMeBodyRequest);
            HttpResponse response3 = http.send(requestStep3);
            System.debug(response3.getBody());
            Map<String, String> valuesStep3 = (Map<String, String>) JSON.deserialize(response3.getBody(), Map<String, String>.class);
            accessToken = valuesStep3.get('access_token');
            getIdMEResponse(accessToken,http);
            
        } catch (Exception e) {
            CreateLogMessage.logMessageRecord('callIdME -> access token', className, accessToken, 'Error');
        } 
    }
    
    public static void getIdMEResponse(String accessToken, Http http){
        HttpRequest requestStep4 = new HttpRequest();
        requestStep4.setEndpoint(Label.idMeUrlAttributes+accessToken);
        requestStep4.setMethod('GET');
        
        HttpResponse response4 = http.send(requestStep4);
        
        System.debug('The status code: ' + response4.getStatusCode() + ' ' + response4.getStatus());
        
        
        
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
    
    public static void callUpdateFlow(String firstname, String lastname, String tenantId,String uniqueIdentifier, String idmeResponseLogResponse){
        Map<String, Object> params = new Map<String, Object>();
        params.put('tenantId',tenantId);
        params.put('firstNameIdME',firstname);
        params.put('lastNameIdME',lastname);
        params.put('uniqueIdentifier', uniqueIdentifier);
        params.put('idmeResponseLogResponse', idmeResponseLogResponse);
        
        Flow.Interview idmeFlow = new Flow.Interview.IdMENamesUpdate(params);
        idmeFlow.start();
    }
    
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
    
    public static void getUploadedRADocs(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        Map<String,List<Object>> filesMap = new Map<String,List<Object>>();
        List<Object> files27 = new List<Object>();
        String caseId = String.valueOf(options.get('CaseId'));
        system.debug('caseId > '+caseId);
        if(!String.isEmpty(caseId)) { 
            List<PersonDisability__c> personDisability = [SELECT Id FROM PersonDisability__c WHERE Case__c =: caseId LIMIT 50000];
            Set<Id> pdIds = new Set<Id>();
            for(PersonDisability__c personDis :personDisability){
                pdIds.add(personDis.Id);
            }
            List<Assessment> assessmentRecs = [Select Id,EA_PersonDisability__r.HouseholdMember__r.Name from Assessment WHERE EA_PersonDisability__c IN : pdIds LIMIT 50000];
            Set<Id> assessmentIds = new Set<Id>();
            Map<Id,String> assessmentMap = new Map<Id,String>();
            for(Assessment assessmentId :assessmentRecs){
                assessmentIds.add(assessmentId.Id);
                assessmentMap.put(assessmentId.Id,assessmentId.EA_PersonDisability__r.HouseholdMember__r.Name);
            }
            if(!assessmentIds.isEmpty()){
                List<ContentDocumentLink> contentDocumentLink  = new List<ContentDocumentLink>();
                contentDocumentLink  = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink  Where LinkedEntityId IN : assessmentIds LIMIT 50000];
                Map<String,Id> contentDocumentLinkMap = new Map<String,Id>();
                List<String> docIds = new List<String>();
                for(ContentDocumentLink contentDocumentLinkObj: contentDocumentLink) {
                    docIds.add(contentDocumentLinkObj.ContentDocumentId);
                    contentDocumentLinkMap.put(contentDocumentLinkObj.ContentDocumentId,contentDocumentLinkObj.LinkedEntityId);
                }
                
                if(!docIds.isEmpty()){
                    List<ContentVersion> contentVersion  = [SELECT Title, FileExtension, ContentDocumentId, Id, ContentSize,CreatedDate FROM ContentVersion 
                                                            Where ContentDocumentId=:docIds LIMIT 50000];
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
                        fileAttributes.put('LinkedEntityId',contentDocumentLinkMap.get(contentVersionObj.ContentDocumentId));
                        fileAttributes.put('HouseholdMemberName',assessmentMap.get(contentDocumentLinkMap.get(contentVersionObj.ContentDocumentId)));
                        if(contentVersionObj.Title.contains('RARequest')){
                            fileAttributes.put('deleteLabel','Delete '+contentVersionObj.Title.replace('RARequest-','')+'.'+contentVersionObj.FileExtension);
                            fileAttributes.put('DocumentName', contentVersionObj.Title.replace('RARequest-','')+'.'+contentVersionObj.FileExtension);
                            files27.add(fileAttributes); 
                        }
                    } 
                }
            }
            
        }
        if(files27.size() == 0){
            output.put('ReasonableAccomodationFilesPresent', false);
        }
        else{
            output.put('ReasonableAccomodationFiles', files27);
            output.put('ReasonableAccomodationFilesPresent', true);
        }
        System.debug('Upload Json Values +++' + json.serialize(output));
    }
}