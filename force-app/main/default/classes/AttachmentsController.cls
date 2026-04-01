public with sharing class AttachmentsController {
    
    @AuraEnabled(cacheable=true)
    Public static  List<ContentVersion> getAttachmentRecords(string recordId,String FieldAPIName){
        string ParentDocumentId='';
        Case caseRecord=new Case();
        Boolean isEAStaff = FeatureManagement.checkPermission('EA_Staff');
        Boolean isEAADAC = FeatureManagement.checkPermission('EA_ADAC');
        Boolean isEABusinessAdmin = FeatureManagement.checkPermission('EA_Business_Admin');
        Boolean isEAHearingTeams = FeatureManagement.checkPermission('EA_Appeals');
        if(string.isNotBlank(recordId)){
            if(isEAStaff || isEAADAC || isEABusinessAdmin || isEAHearingTeams){
                caseRecord = [Select id from case where Id =:recordId WITH SECURITY_ENFORCED LIMIT 1];   
            }
            else{

                caseRecord=[Select id,Select_Property_Details__c,Landlord_Contact__c,Select_Payment_Method__c from case where Id =:recordId WITH SECURITY_ENFORCED LIMIT 1];   
            }
        }
        if((!isEAStaff || !isEAADAC || !isEABusinessAdmin || !isEAHearingTeams) && FieldAPIName=='Select_Property_Details__c'){
            ParentDocumentId=caseRecord.Select_Property_Details__c;
        }
        else if((!isEAStaff || !isEAADAC || !isEABusinessAdmin || !isEAHearingTeams) && FieldAPIName=='Landlord_Contact__c'){
            ParentDocumentId=caseRecord.Landlord_Contact__c;
        }
        else if((!isEAStaff || !isEAADAC || !isEABusinessAdmin || !isEAHearingTeams) && FieldAPIName=='Select_Payment_Method__c'){
            ParentDocumentId=caseRecord.Select_Payment_Method__c;
        }
        else{
            ParentDocumentId=caseRecord.Id;
        }
        List<ContentDocumentLink> DocumentList=new List<ContentDocumentLink>();
        List<ContentVersion> DocumentContentVersionList=new List<ContentVersion>();    
        List<string> listOfContentDocumentIds=new List<string>();
        
        if(string.isNotBlank(ParentDocumentId)){
            DocumentList= [SELECT ContentDocumentId,Id FROM ContentDocumentLink WHERE LinkedEntityId =:ParentDocumentId LIMIT 50000];        }
        
        if(!DocumentList.isEmpty()){
            for(ContentDocumentLink cLink:DocumentList){
                listOfContentDocumentIds.add(cLink.ContentDocumentId);
                
            }
        }
        
        if(!listOfContentDocumentIds.isEmpty()){   
            DocumentContentVersionList=[ SELECT id,ContentDocumentId,CreatedById,CreatedByName__c,CreatedBy.FirstName,CreatedBy.LastName,LastModifiedDate,Title,Verified__c FROM ContentVersion WHERE ContentDocumentId in :listOfContentDocumentIds order by Verified__c DESC LIMIT 50000];
        } 
        
        return DocumentContentVersionList;
    }
}