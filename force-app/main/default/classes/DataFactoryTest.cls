@isTest
public class DataFactoryTest {
  /**
  * @description Create case record
  
  * @return Case
  **/
  @isTest  
  public static Case createCase() {
        
    Account acct = new Account(Name='Master');
    insert acct;    

    Contact con = new Contact(FirstName= 'test', LastName='Test', Birthdate=Date.today().addYears(-15), Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse', Race__c = 'White',Do_Not_Have_SSN__c = false);
    insert con;

    // create a  record to attach it to a ContentVersion record
    // DHC-5482: Attempt to fetch RAFT Application record type id for stable test setup.
    Id raftRecordTypeId;
    // DHC-5482: Read case record type info by name to avoid hardcoded ids in test data.
    Map<String, Schema.RecordTypeInfo> caseRtByName = Schema.SObjectType.Case.getRecordTypeInfosByName();
    // DHC-5482: Assign record type id only when RAFT Application exists in the org metadata.
    if (caseRtByName.containsKey('RAFT Application')) {
        // DHC-5482: Store the discovered record type id for use on the test Case record.
        raftRecordTypeId = caseRtByName.get('RAFT Application').getRecordTypeId();
    }

    Case cs = new Case();   
      		cs.Renters_Contact__c = con.Id;
       		cs.Origin = 'Web';
            cs.Paid_To__c = 'Landlord';
            cs.status= 'Draft';
            cs.city__c = 'Acton';
    // DHC-5482: Populate skip-validation marker only when the Case field exists and is writeable in this org.
    if (cs.getSObjectType().getDescribe().fields.getMap().containsKey('EA_Skip_Validation_Rule__c')
        && cs.getSObjectType().getDescribe().fields.getMap().get('EA_Skip_Validation_Rule__c').getDescribe().isCreateable()) {
        // DHC-5482: Dynamic put prevents compile-time failures when custom field permissions/metadata differ.
        cs.put('EA_Skip_Validation_Rule__c', 'Test DataFactory bypass DHC-5482');
    }
    // DHC-5482: Set application type only when metadata allows create-time write in this environment.
    if (cs.getSObjectType().getDescribe().fields.getMap().containsKey('Application_Type__c')
        && cs.getSObjectType().getDescribe().fields.getMap().get('Application_Type__c').getDescribe().isCreateable()) {
        // DHC-5482: Dynamic put keeps factory behavior while avoiding hard dependency on field writeability.
        cs.put('Application_Type__c', 'Tenant');
    }
    // DHC-5482: Apply RAFT record type when available for predictable test data shape.
    if (raftRecordTypeId != null) {
        // DHC-5482: Assign discovered record type id to the Case test record.
        cs.RecordTypeId = raftRecordTypeId;
    }
    // DHC-5482: Set only if field exists and is createable in this org.
    Map<String, Schema.SObjectField> caseFields = Case.SObjectType.getDescribe().fields.getMap();
    if (caseFields.containsKey('Is_Shell_Case__c') &&
        caseFields.get('Is_Shell_Case__c').getDescribe().isCreateable()) {
        cs.put('Is_Shell_Case__c', true);
    }
    insert cs;
	system.assertEquals('Web',cs.Origin);
    return cs;

}
	@isTest
    public static CaseStatus__c createCaseStatus() {
       
    // create a  record for case status
    CaseStatus__c cs = new CaseStatus__c(); 

      		cs.Field_1043__c = '00001234';
       		cs.Field_2420__c = 'Submitted';
            cs.Field_7626__c = 'Test';
            
    insert cs;
	system.assertEquals('Submitted',cs.Field_2420__c);
    return cs;

}

    @isTest
    public static CaseStatus__c createCaseStatus1() {
       
    // create a  record for case status
    CaseStatus__c cs1 = new CaseStatus__c(); 

      		cs1.Field_1043__c = '000005239';
       		cs1.Field_2420__c = 'Under Review';
            cs1.Field_7626__c = 'Test0523';
            cs1.Field_1024__c = 'Under Review';
            
    insert cs1;
	system.assertEquals('Under Review',cs1.Field_2420__c);
    return cs1;

}
  public static List<ContentVersion> createContentVersionNLinks(Case createCase, Integer testCases) {        
      
    Test.startTest();
        
    // create ContetnVersion records first to attach ContentDocumentLink records 
    List<ContentVersion> contVersions = new List<ContentVersion>();
    for (Integer i = 0; i < testCases; i++) {
    
        ContentVersion contVersion = new ContentVersion();
        contVersion.Title = 'Test Content';
        contVersion.PathOnClient = 'TEST';
        contVersion.Guest_Record_fileupload__c = '00000123-test';
        contVersion.Anonymous_fileupload__c = createCase.Id +'-test';
        Blob body = Blob.valueOf('TEST BODY');
        contVersion.VersionData = body;
        contVersion.Origin = 'H';
        contVersions.add(contVersion);
    }      
    insert contVersions;
    Test.stopTest();
    // retrieve all ContentDocumentIds
    Set<Id> contentDocumentIds = new Set<Id>();
    for (ContentVersion cv : [SELECT ContentDocumentId from ContentVersion WHERE Id IN :contVersions LIMIT 50000]) {
        contentDocumentIds.add(cv.ContentDocumentId);
        ////System.debug(LoggingLevel.INFO, 'ContentDocumentId: ' + cv.ContentDocumentId + 'is added.');
    }
    ////System.debug(LoggingLevel.INFO, 'contentDocumentIds.size(): ' + contentDocumentIds.size());
    //create ContentDocumentLink records and connect it to the CCS_Application__c record and ContentVersion records
    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    for (Id conDocId : contentDocumentIds) {
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = createCase.Id;
        cdl.ContentDocumentId = conDocId;
        cdl.ShareType = 'I';
        cdl.Visibility = 'AllUsers';

        contentDocumentLinks.add(cdl);
        
    }   

    insert contentDocumentLinks;
  //  Test.stopTest();
    return contVersions;

  }  

}