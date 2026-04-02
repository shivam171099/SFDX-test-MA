@isTest
/*Class contain methods that can be called by test methods */
public class DataFactoryTest {
  /**
  * @description Create case record
  
  * @return Case
  **/
     //test Setup method : Added as part of review now fix
    @testSetup
    static void setupTestData() {        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
    }
  @isTest  
    // Create Case record
  public static Case createCase() {
        user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
      	Case cs; // Added Mahesh
      System.runAs(testUser) {
    Account acct = new Account(Name='Master');
    insert acct;    

    Contact con = new Contact(FirstName= 'test', LastName='Test', Birthdate=Date.today().addYears(-15), Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse', Race__c = 'White',Do_Not_Have_SSN__c = false);
    insert con;

    // create a  record to attach it to a ContentVersion record
            cs = new Case();   
      		cs.Renters_Contact__c = con.Id;
       		cs.Origin = 'Web';
            cs.Paid_To__c = 'Landlord';
            cs.status= 'Draft';
            cs.city__c = 'Acton';
    insert cs;
	system.assertEquals('Web',cs.Origin);
      }
    return cs;

}
	@isTest
    /*Method to create case status of Submitted*/
    public static CaseStatus__c createCaseStatus() {
        user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        CaseStatus__c cs; // Added Mahesh
     System.runAs(testUser) {
     // create a  record for case status
     cs = new CaseStatus__c(); 
      		cs.Field_1043__c = '00001234';
       		cs.Field_2420__c = 'Submitted';
            cs.Field_7626__c = 'Test';
    insert cs;
	system.assertEquals('Submitted',cs.Field_2420__c);
   
}
         return cs;
}

    @isTest
    /*Method to create case status of Under Review*/
    public static CaseStatus__c createCaseStatus1() {
       user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        CaseStatus__c cs1; // Added Mahesh
System.runAs(testUser) {
    // create a  record for case status
     cs1 = new CaseStatus__c(); 

      		cs1.Field_1043__c = '000005239';
       		cs1.Field_2420__c = 'Under Review';
            cs1.Field_7626__c = 'Test0523';
            cs1.Field_1024__c = 'Under Review';
            
    insert cs1;
	system.assertEquals('Under Review',cs1.Field_2420__c);
}
    return cs1;

}
  /*Method to create ContentVersionNLinks */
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