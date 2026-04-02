@istest
/*Test class for BatchTimeoutCasesTest*/
public with sharing class BatchTimeoutCasesTest {
    /*setup data to validate BatchTimeoutCases*/
    @testSetup static void setupData() {
        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        
        System.runAs(testUser) {
            String firstName = 'Test';
            String lastName = 'Test';
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
            
            Account account = new Account();
            account.Name = 'Utility'; 
            account.RecordTypeId=recordTypeId;
            insert account;    
            
            Contact landlordContact = new Contact();
            landlordContact.FirstName = firstName;
            landlordContact.LastName = lastName;
            landlordContact.SOA_Vendor_Code__c = '12345';
            landlordContact.Verification_Status__c = 'Verified by Worker';
            landlordContact.Birthdate=Date.today().addYears(-5);
            landlordContact.Contact_Type__c = 'Household';
            landlordContact.SSN__c = '132465798';
            landlordContact.Contact_Gender__c = 'Man (Boy, if child)';
            landlordContact.Ethnicity__c = 'Hispanic/Latino';
            landlordContact.Relationship__c = 'Spouse';
            insert landlordContact;
    
            Contact contact = new Contact();
            contact.FirstName = firstName;
            contact.LastName = lastName;
            contact.SOA_Vendor_Code__c = '12345';
            contact.Birthdate=Date.today().addYears(-5);
            contact.Contact_Type__c = 'Household';
            contact.SSN__c = '132465798';
            contact.Contact_Gender__c = 'Man (Boy, if child)';
            contact.Ethnicity__c = 'Hispanic/Latino';
            contact.Relationship__c = 'Spouse';
            insert contact;
            
            Payment_Method__c pm = new Payment_Method__c();
            pm.Name_on_the_Account__c = landlordContact.id;
            pm.Verification_Status__c = 'Verified by Worker';
            pm.Preferred_Method_of_Payment__c ='ACH';
            insert pm;
            
            Unit_Details__c ud=new Unit_Details__c();
            ud.state__c='MA';
            ud.City__c='test';
            ud.Apartment__c='123 test';
            ud.Street__c='test';
            ud.ZipCode__c='44001511';
            insert ud;
            
            
            Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
            Id caseTypeIdHomeBASE = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('HomeBASE_Application').getRecordTypeId();
            Id caseTypeIdLandlord = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Landlord_Application').getRecordTypeId();
            Case cs = new Case();
            cs.Renters_Contact__c = contact.Id;
            cs.Landlord_Contact__c = landlordContact.Id;
            cs.status= 'Draft';
            cs.Application_Type__c='Tenant';
            cs.RecordTypeId=caseTypeId;
            cs.Living_situation__c = 'Moving: I need to leave where I am currently staying (i.e., homeless, couch surfing, or living in unsafe conditions).';
            cs.Signature_Date__c = null;      
            insert cs;
            Test.setCreatedDate(cs.Id, System.now().addDays(-23));
    
            
            Case cs1 = new Case();
            cs1.Renters_Contact__c = contact.Id;
            cs1.Landlord_Contact__c = landlordContact.Id;        
            cs1.Paid_To__c = 'Landlord';
            cs1.status= 'Application Match';
            cs1.Application_Type__c='Landlord';
            cs1.RecordTypeId=caseTypeIdLandlord;
            cs1.Select_Payment_Method__c = pm.id;
            cs1.Select_Property_Details__c = ud.id;
            cs1.Date_Submitted__c = System.today().addDays(-30);
            insert cs1;
            
            
            Case csHome = new Case();
            csHome.Renters_Contact__c = contact.Id;
            csHome.Landlord_Contact__c = landlordContact.Id;
            csHome.status= 'Draft';
            csHome.Application_Type__c='Tenant';
            csHome.RecordTypeId=caseTypeIdHomeBASE;
            csHome.Living_situation__c = 'Moving: I need to leave where I am currently staying (i.e., homeless, couch surfing, or living in unsafe conditions).';
            csHome.Signature_Date__c = System.today();
            csHome.Sent_Back_to_Draft_Date__c = System.today().addDays(-16);   
            insert csHome;
        }

    }
    /*Method to test BatchTimeoutCases*/ 
	@isTest
    public static void batchTimeoutTestMethod() { //Updated Method names to comply with a naming convention.
         //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            BatchTimeoutCases timeoutCases = new BatchTimeoutCases();
            Id batchId = Database.executeBatch(timeoutCases,200);
            System.assertNotEquals(batchId, null, 'batchId should not be null after batch execution.');
            Test.stopTest();
        }
    }
   
}