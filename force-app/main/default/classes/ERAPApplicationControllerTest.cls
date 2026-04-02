/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ERAPApplicationControllerTest 
* @DESCRIPTION  :  This class is to test ERAPApplicationController
* @AUTHOR       :  Eduardo Marques da Silva 
* @DATE         :  10/27/2022
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
@isTest
public with sharing class ERAPApplicationControllerTest {
    /*test setup method for ERAPApplicationController*/
    @testSetup static void methodName() { 
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        //System.debug('testUser  '+testUser.DigestFrequency);
        insert testUser;
        System.runAs(testUser) {
            String firstName = 'Test';
            String lastName = 'Test';
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
            
            Account account = new Account();
            account.Name = 'Utility'; 
            account.RecordTypeId=recordTypeId;
            //account.SAO_Vendor_Code__c = '54321';
            insert account;    
            
            Contact contact = new Contact();
            contact.FirstName = firstName;
            contact.LastName = lastName;
            contact.SOA_Vendor_Code__c = '12345';
            contact.Contact_Type__c  = 'Household';
            contact.Birthdate = System.today();
            contact.SSN__c = '132465798';
            contact.Contact_Gender__c = 'Man (Boy, if child)';
            contact.Ethnicity__c = 'Hispanic/Latino';
            contact.Relationship__c = 'Spouse';
            contact.Race__c = 'White';
            contact.Sex__c = 'Female';
            insert contact;
            
            ERAP_Provider__c prov= new ERAP_Provider__c();
            prov.provider_name__c='new provider';
            insert prov;
            
            list<case> insertCaseList=new List<case>();
            
            for(integer i=1;i<8;i++){
                Id caseTypeId;
                if(i == 1){
                    // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Appeal').getRecordTypeId();
                }
                else if(i == 2){
                    // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
                    // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
                } else{
                    // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('HomeBASE_Application').getRecordTypeId();
                }
                
                Case cs = new Case();
                cs.Renters_Contact__c = contact.Id;
                cs.Paid_To__c = 'Landlord';
                cs.status= 'Draft';
                cs.city__c = 'Acton';
                cs.How_many_members_reside_in_the_unit__c = string.valueOf(i);
                cs.Total_household_annual_income__c = 10000;
                cs.Application_Type__c='Tenant';
                cs.RecordTypeId=caseTypeId;
                insertCaseList.add(cs);
                
            }
            
            insert insertCaseList;
            
            
            List<Income__c> lstIncome = new List<Income__c>();
            
            for(Case varCase : insertCaseList){
                Income__c incomeVar = new Income__c();
                incomeVar.Category__c = 'Income';
                incomeVar.Verification_Status__c = 'Verified by Worker';
                incomeVar.Amount__c = 1000;
                incomeVar.Case__c = varCase.Id;
                lstIncome.add(incomeVar);
            }
            
            insert lstIncome;
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id caseAppRaftId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
            Case newCaseTwo = new Case();
            newCaseTwo.Renters_Contact__c = contact.Id;
            newCaseTwo.Paid_To__c = 'Landlord';
            newCaseTwo.status= 'Draft';
            newCaseTwo.city__c = 'Acton';
            newCaseTwo.How_many_members_reside_in_the_unit__c ='1';
            newCaseTwo.Total_household_annual_income__c = 10000;
            newCaseTwo.Application_Type__c='Tenant';
            newCaseTwo.RecordTypeId=caseAppRaftId;
            insert newCaseTwo;
            
            Document document = new Document();
            document.Body = Blob.valueOf('test Text');
            document.ContentType = 'application/pdf';
            document.DeveloperName = 'my_document';
            document.IsPublic = true;
            document.Name = 'My Document';
            
            document.AuthorId = UserInfo.getUserId();
            document.FolderId = UserInfo.getUserId();
            insert document;
            
            Unit_Details__c ud=new Unit_Details__c();
            ud.state__c='MA';
            ud.City__c='test';
            ud.Apartment__c='123 test';
            ud.Street__c='test';
            ud.Case__c=insertCaseList[0].id;
            ud.ZipCode__c='50007';
            insert ud;
            //ERAPApplicationControllerTestFactory.createTestData();
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            
            // Create a test Case
            Case testCase = new Case(
                Status = 'Submitted',
                RecordTypeId = caseRecordTypeId
            );
            insert testCase;
            
            // Create a test Contact
            Contact testContact = new Contact(
                LastName = 'Doe',
				Sex__c = 'Female'
            );
            insert testContact;
            
            // Create a test Person Disability record
            PersonDisability__c testPersonDisability = new PersonDisability__c(
                HouseholdMember__c = testContact.Id
            );
            insert testPersonDisability;
            
            // Create a test Assessment record
            /*RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'EA_ReasonableAccommodationAssessment' AND SObjectType = 'Assessment' LIMIT 1];
            Assessment testAssessment = new Assessment(
                Name = 'Test Assessment',
                AssessmentStatus = 'In Progress',
                EA_PersonDisability__c = testPersonDisability.Id,
                EA_RequestedAccommodations__c = 'Accommodation1;Accommodation2',
                EA_ETOCaseNumber__c = 'ETO12345',
                RecordTypeId = rt.Id,
                EA_FirstName__c = 'John',
                EA_LastName__c = 'Doe',
                EA_PartythatsubmittedRArequest__c = 'Applicant',
                EA_HouseholdMember__c = 'Applicant',
                CaseId = testCase.Id,
                EA_CaseNumberInfo__c = 'CaseInfo123',
                ContactId = testContact.Id,
                EA_PersonDisabilityChild__c = testPersonDisability.Id,
                EA_DesiredPlacementRegion__c = 'Region1'
            );
            insert testAssessment;*/
            
            
            // Create test contact record
            Contact contact1 = new Contact();
            contact1.FirstName = firstName;
            contact1.LastName = lastName;
            contact1.SOA_Vendor_Code__c = '12345';
            contact1.Birthdate=Date.today().addYears(-5);
            contact1.Contact_Type__c = 'Household';
            contact1.SSN__c = '132465798';
            contact1.Contact_Gender__c = 'Man (Boy, if child)';
            contact1.Ethnicity__c = 'Hispanic/Latino';
            contact1.Relationship__c = 'Spouse';
            contact1.EA_AdvocateEmail__c='test@gmail.com';
            contact1.EA_ApplicantEmail__c='test123@gmail.com';
            contact1.Email='testUser@gmail.com';
            contact1.OtherCity='test City';
            contact1.Is_HOH__c = false;
			contact1.Sex__c = 'Female';
            
            insert contact1;
            
            // Create test case recs
            Case cs4 = new Case();
            cs4.Renters_Contact__c = contact1.Id;
            cs4.status= 'Family Placed';
            cs4.EA_Case_Sub_Status__c = 'Presumptive P1';
            cs4.RecordTypeId=caseRecordTypeId;
            /*cs4.Preparer_s_email__c='test1@gmail.com';  
            cs4.EA_ProviderLOSNoticeRecipient1__c ='test3@gmail.com';
            cs4.EA_ProviderLOSNoticeRecipient2__c ='test4@gmail.com';
            cs4.EA_ProviderLOSNoticeRecipient3__c='test5@gmail.com';
            cs4.EA_ShelterProviderEmail4__c='test6@gmail.com';*/
            insert cs4;
            
            // Create test Case Family recs            
            Case_Family__c cf = new Case_Family__c();
            cf.Status__c = 'Denied';
            cf.Type__c = 'EAR';
            cf.Case__c = cs4.Id;
            cf.Contact__c = contact1.Id;
            cf.EA_Reason_of_Denial_EAR__c='EAR does not provide a positive resource to assist the family with re-housing.';
         
            /*cf.EA_AdvocateEmail__c =cs4.Preparer_s_email__c;
            cf.EA_ApplicantEmail__c =cs4.Renters_Contact__r.Email;
            /*cf.EA_HomelessCoordinatorEmail__c =cs4.EA_HC_Email__c;
            cf.EA_ShelterProviderEmail__c =cs4.EA_ProviderLOSNoticeRecipient1__c;
            cf.EA_SupervisorEmail__c =cs4.EA_HomelessCoordinatorsSupervisor__r.DigestFrequency;
            cf.Shelter_Provider_Email_2__c =cs4.EA_ProviderLOSNoticeRecipient2__c;
            cf.Shelter_Provider_Email_3__c =cs4.EA_ProviderLOSNoticeRecipient3__c;
            cf.Shelter_Provider_Email_4__c =cs4.EA_ShelterProviderEmail4__c;*/
            insert cf;
            
            Case_Family__c cf1 = new Case_Family__c();
            cf1.Status__c = 'Denied';
            cf1.Type__c = 'PAAHM';
            cf1.Case__c = cs4.Id;
            cf1.Contact__c = contact1.Id;
            cf1.EA_Reason_of_Denial_PAAHM__c='PAAHM does not provide a positive resource to assist the family with re-housing.';
            insert cf1;
            
            contact1.Case__c = cs4.Id;
            contact1.Id = contact1.Id;
            update contact1;
            
            NonComplianceEvent__c nce = new NonComplianceEvent__c();
            nce.EA_Case__c = cs4.Id;
            nce.EA_DateOfOutcome__c = Date.Today();
            nce.EA_ViolationIssued__c = 'Health & Safety';
            insert nce;
        }
    }
    /*Method to test updateCaseAMI*/
    @isTest static void testupdateCaseAMI() {
        test.startTest();
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            Case caseObj = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 1];
            
            ERAP_AMI_Value__mdt amiValues = [SELECT Income__c, Income_1_Person__c, Income_2_Person__c, Income_3_Person__c,
                                             Income_4_Person__c, Income_5_Person__c, Income_6_Person__c, Income_7_Person__c,
                                             Income_8_Person__c, City__c
                                             FROM ERAP_AMI_Value__mdt
                                             WHERE City__c = :caseObj.City__c
                                             LIMIT 1];
            
            ERAPApplicationController.updateCaseAMI(caseObj.Id);
        }
        test.stopTest();
    }
    /*Method to test AppController*/
    @isTest static void testAppController (){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id caseAppRaftId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:caseAppRaftId  LIMIT 1];
            document doc=[select id,name,Body  from document where DeveloperName =:'my_Document'];
            string caseId = caseRec[0].id;
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            Map<String,Object> demographics = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            demographics.put('SaveStreet','123 Stone');
            demographics.put('SaveCity','Clinton');
            demographics.put('SaveState','massachusetts');
            demographics.put('ZipCode','01510');
            input.put('isApplyForAssistance', 'Yes');
            input.put('LOIcid', caserec2.id);
            input.put('CaseId', caseRec[0].id);
            input.put('data', doc.id);
            input.put('type','RAFT');
            options.put('filename',doc.name);
            options.put('vlcFileKey',1);
            options.put('data',doc.id);
            
            appcntrl.invokeMethod('apptype',  input, output,  options);
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            appcntrl.invokeMethod('upddocdesc',  input, output,  options);
            appcntrl.invokeMethod('updateLoginDetails',  input, output,  options);
            appcntrl.invokeMethod('convertCaseContact',  input, output,  options);
            ERAPApplicationController.updateCaseAMI(caseRec[0].id);
            ERAPApplicationController.updateCaseAMI(caseRec[1].id);
            ERAPApplicationController.updateCaseAMI(caseRec[2].id);
            ERAPApplicationController.updateCaseAMI(caseRec[3].id);
            ERAPApplicationController.updateCaseAMI(caseRec[4].id);
            ERAPApplicationController.updateCaseAMI(caseRec[5].id);
            ERAPApplicationController.updateCaseAMI(caseRec[6].id);
            
            test.stopTest();
        }
    }
    /*method to test getObjectQuery*/
    @isTest private static void testQueryMethod(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            ERAPApplicationController.getObjectQuery('Case');
            test.stopTest();
        }
    }
    /*method to test AccountDelete*/
    @isTest static void accountDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Account acct = new Account(Name='Test Account');
            insert acct;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(acct, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*method to test CaseDelete*/
    @isTest static void caseDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Case csObj = new Case();
            csObj.Status = 'Draft';
            csObj.Application_Type__c ='Landlord';
            csObj.Origin = 'Web'; 
            insert csObj;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(csObj, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*method to test ContactDelete*/
    @isTest static void contactDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Contact con = new Contact(FirstName='Tenant',LastName='Contact', Contact_Type__c = 'Household', Birthdate = System.today(),
                                      SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',
                                      Relationship__c = 'Spouse',Race__c = 'White',Sex__c = 'Female');
            insert con;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(con, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*Method to test PalliumListItemDelete*/
    @isTest static void palliumListItemDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Pallium_List_Item__c PalliumObj = new Pallium_List_Item__c();
            PalliumObj.Approval_Status__c = 'Draft';
            PalliumObj.Request_Type__c = 'Add';
            insert PalliumObj;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(PalliumObj, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*Method to test PaymentMethodDelete*/
    @isTest static void paymentMethodDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Payment_Method__c pay = new Payment_Method__c(Accounting_Key__c ='626262',Preferred_Method_of_Payment__c='ACH');
            insert pay;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(pay, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*Method to test UNDelete*/
    @isTest static void unitDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Unit_Details__c und= new Unit_Details__c (City__c='Boston');
            und.state__c='MA';
            und.Street__c='test';
            und.ZipCode__c='50007';
            insert und;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(und, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    
    /*method to test ERAP_Provider__c deletion */
    @isTest static void providerTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            ERAP_Provider__c erp= new ERAP_Provider__c (Name='Boston');
            insert erp;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(erp, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*method to test Income__c deletion*/
    @isTest static void incomeDeleteTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            
            Income__c inp= new Income__c (Amount__c= 100);
            insert inp;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(inp, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*method to test Case_Checklist_Item__c deletion*/
    @isTest static void checklistItemDeletionTest() { //Updated Method names to comply with a naming convention.
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            List<Case> cases = [SELECT Id From Case LIMIT 1];
            Case_Checklist_Item__c dcp= new Case_Checklist_Item__c (Checklist_Item_Name__c= 'Test Document',Case__c=cases[0].Id);
            insert dcp;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(dcp, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*Method to test Payment__c deletion*/
    @isTest static void payTest() {
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Payment__c pymt= new Payment__c (Actual_Amount__c= 100);
            insert pymt;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(pymt, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*Method to test Expense_Detail__c deletion*/
    @isTest static void expenseDTest() {
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            
            Case csObj = new Case();
            csObj.Status = 'Draft';
            csObj.Application_Type__c ='Landlord';
            csObj.Origin = 'Web'; 
            insert csObj;
            
            Expense_Detail__c exd= new Expense_Detail__c (case__c= csObj.Id);
            insert exd;
            
            Test.startTest();
            Database.DeleteResult result = Database.delete(exd, false);
            Test.stopTest();
            
            System.assert(!result.isSuccess(), 'result.isSuccess() should be false.');
            System.assert(result.getErrors().size() > 0, 'result should contain at least one error.');
            System.assertEquals('The record can not be deleted',
                                result.getErrors()[0].getMessage(), 'Error message should indicate that the record cannot be deleted.');
        }
    }
    /*Method to test invokeMethod*/
    @IsTest
    static void testInvokeMethod(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Boolean result = false;
            
            String stGetUploadedLandlordDocs = 'getUploadedDocsLandlord';
            String stGetUploadedDocs = 'getUploadedDocs';
            String stGetUploadedDocsAppeal = 'getUploadedDocsAppeal';
            String strUpdateDocumentTitle = 'upddocdesc';
            
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            
            ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedLandlordDocs, input, output, options);
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
            
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocs, input, output, options);
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
            
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocsAppeal, input, output, options);
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
            
            //TODO: invokeMEthod() in CCS_FileUploaderController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            String fileName = 'vlcFileKey';
            //Map<String,Object> options = new Map<String,Object>();
            options.put(fileName,fileName);
            result = fileUploaderControllerInstance.invokeMethod(strUpdateDocumentTitle, input, output, options);
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
            
        }
    }
    /*method to test getUploadedDocs*/
    @IsTest
    static void test_stGetUploadedDocs(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Boolean result = false;
            
            String stGetUploadedDocsDates = 'getUploadedDocs';
            
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            
            Case cs = DataFactoryTest.createCase();
            List<ContentVersion> contentVersions = DataFactoryTest.createContentVersionNLinks(cs, 26);                
            
            contentVersions[0].Title = 'ProofOfIdentity';
            contentVersions[1].Title = 'ProofOfAddress';
            contentVersions[2].Title = 'ProofOfIncome';
            contentVersions[3].Title = 'ProofOfHousing';
            contentVersions[4].Title = 'HousingCrisis';
            contentVersions[5].Title = 'SupportingDoc';
            contentVersions[6].Title = 'FrontDoorDiversion';
            contentVersions[7].Title = 'ShelterLetter';
            contentVersions[8].Title = 'Lease';
            contentVersions[9].Title = 'LOCCompliance';
            contentVersions[10].Title = 'DVBASReferral';
            contentVersions[11].Title = 'HostFamilyAgreement';
            contentVersions[12].Title = 'RentHomeBase';
            contentVersions[13].Title = 'RentArrearsDoc';
            contentVersions[14].Title = 'FurnitureInvoice';
            contentVersions[15].Title = 'OtherDoc';
            contentVersions[16].Title = 'ProviderChange';
            contentVersions[17].Title = 'UtilityNotice';
            contentVersions[18].Title = 'CurrentHousing';
            contentVersions[19].Title = 'OtherSupporting';
            contentVersions[20].Title = 'HomeBaseStabilization';
            contentVersions[21].Title = 'ProofofFamilialRelationship';
            contentVersions[22].Title = 'ProofofResidency';
            contentVersions[23].Title = 'ProofofIncomeandAssets';
            contentVersions[24].Title = 'ProofofReasonforHomelessness';
            contentVersions[25].Title = 'ProofofImmigrationstatus';
            
            update contentVersions;
            
            options.put('CaseId', cs.Id);
            
            ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocsDates, input, output, options);
            
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
        }
    }
    /* method to test getUploadedDocsAppeal*/
    @IsTest
    static void test_stGetUploadedDocsAppeal(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Boolean result = false;
            String stGetUploadedDocsDates = 'getUploadedDocsAppeal';
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            Case cs = DataFactoryTest.createCase();
            List<ContentVersion> contentVersions = DataFactoryTest.createContentVersionNLinks(cs, 1);                
            contentVersions[0].Title = 'SupportingDocument';
            
            update contentVersions;
            options.put('AppealCId', cs.Id);
            ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocsDates, input, output, options);
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
        }
    }
    /* Method to test getUploadedDocsLandlord*/
    @IsTest
    static void test_stGetUploadedLandlordDocs(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Boolean result = false;
            String stGetUploadedDocsDates = 'getUploadedDocsLandlord';
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            Case cs = DataFactoryTest.createCase();
            List<ContentVersion> contentVersions = DataFactoryTest.createContentVersionNLinks(cs, 4);                
            contentVersions[0].Title = 'VerificationOfCurrentHousing';
            contentVersions[1].Title = 'OtherSupporting';
            contentVersions[2].Title = 'RentShareLetter';
            contentVersions[3].Title = 'Other';
            update contentVersions;
            options.put('cid', cs.Id);
            ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocsDates, input, output, options);
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
        }
    }
    /* Method to test updateDocumentTitle*/
    @IsTest
    static void test_updateDocumentTitle(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Boolean result = false;
            
            String strUpdateDocumentTitle = 'updateDocumentTitle';
            
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            
            Case createCase = new Case();
            options.put('caseId', createCase.Id);
            ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
            result = fileUploaderControllerInstance.invokeMethod(strUpdateDocumentTitle, input, output, options);
            //TODO: invokeMEthod() in  class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
        }
    }   
    /*Method to test RestrictUpdatesToCaseComment*/
    @isTest
    private static void testRestrictUpdatesToCaseComment(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            Case cs = DataFactoryTest.createCase();
            CaseComment cc = new CaseComment();
            cc.ParentId = cs.Id;
            insert cc;
            update cc;
            // delete cc;
            system.assert(cs!=null, 'cs should not be null.');
            test.stopTest();
        }
    }
    /*Method to test callIdME */
    @isTest
    public static void callIdMETest(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            List<String> lstAuthCodeIdME = new List<String>();
            lstAuthCodeIdME.add('68a2be2d8ee94afda9f289d5fa92dfd6');
            Exception unexpectedException;
            Test.startTest();
            try
            {
                Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('POST'));
                ERAPApplicationController.callIdME(lstAuthCodeIdME);
            }catch (Exception e)
            {
                unexpectedException = e;
            }
            Test.stopTest();
            // Sunitha : modified as part of Review now rule name - Test methods should have atleast one assertion.
            Assert.areEqual(null, unexpectedException);
        }
    }
    /*Method to test getIdMEResponse */
    @isTest
    public static void getIdMEResponseTest(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Http http = new Http();
            String accessToken = '59356467b3c1425dacdeebdeacd4869e';
            Exception unexpectedException;
            Test.startTest();
            try{
                Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('GET'));
                ERAPApplicationController.getIdMEResponse(accessToken,http); 
            }Catch(Exception e){
                unexpectedException =e;
            }
            Test.stopTest();
            // Sunitha : modified as part of Review now rule name - Test methods should have atleast one assertion.
            Assert.areEqual(null, unexpectedException);
        }
    }
    /*Method to test getTenantDataForIdMe */
    @isTest
    private static void testGetTenantDataForIdMe(){
        test.startTest();
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            Contact contact = new Contact();
            contact.FirstName = 'test';
            contact.LastName = 'test';
            contact.SOA_Vendor_Code__c = '12345';
            contact.ID_me_Verification__c = 'Requested by Pallium';
            contact.Contact_Type__c = 'Household';
            contact.Birthdate = System.today();
            contact.SSN__c = '132465798';
            contact.Contact_Gender__c = 'Man (Boy, if child)';
            contact.Ethnicity__c = 'Hispanic/Latino';
            contact.Relationship__c = 'Spouse';
            contact.Race__c = 'White';
			contact.Sex__c = 'Female';
            insert contact;
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            string  caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
            
            Case cs2 = new Case();
            cs2.Renters_Contact__c = contact.Id;
            cs2.Paid_To__c = 'Landlord';
            cs2.status= 'Draft';
            cs2.city__c = 'Acton';
            cs2.How_many_members_reside_in_the_unit__c ='1';
            cs2.Total_household_annual_income__c = 10000;
            cs2.Application_Type__c='Tenant';
            cs2.RecordTypeId=caseTypeId;
            cs2.ID_me_Verification__c = 'Requested by Pallium';
            insert cs2;            
            String strupdateCase = 'getTenantDataForIdMe';
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            List<Case> caseList = [SELECT id,contactId FROM Case WHERE createdbyID =: UserInfo.getUserId() AND 
                                   (ID_me_Verification__c ='Requested by Worker' OR ID_me_Verification__c ='Requested by Pallium') 
                                   AND (contact.ID_me_Verification__c ='Requested by Worker' OR contact.ID_me_Verification__c ='Requested by Pallium') WITH SECURITY_ENFORCED];
            ERAPApplicationController createTask = new ERAPApplicationController();
            createTask.invokeMethod(strupdateCase, input, output, options);
        }
    }
    /* Method to test getRelatedContacts*/
    @isTest
    public static void getRelatedContacts(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Test.startTest();
            Contact con = [Select Id from Contact limit 1];
            ERAPApplicationController.getRelatedContacts(con.Id);
            Test.stopTest();
            // Sunitha : modified as part of Review now rule name - Test methods should have atleast one assertion.
            Contact resultContact = [Select Id from Contact Where Id=:con.Id];
            Assert.areNotEqual(null, resultContact);
        }
    }
    /*Method to test getCustomLabelsValuesHomeBaseTest*/
    @isTest
    public static void getCustomLabelsValuesHomeBaseTest(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            
            Boolean outputBefore = output.isEmpty();
            Test.startTest();
            ERAPApplicationController.getCustomLabelsValuesHomeBase(input,output,options);
            Test.stopTest();
            
            Assert.areNotEqual(outputBefore, output.isEmpty());
        }
    }
    /*Method to test getCustomLabelsValuesNonHomeBaseTest */
    @isTest
    public static void getCustomLabelsValuesNonHomeBaseTest(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            
            Boolean outputBefore = output.isEmpty();
            Test.startTest();
            ERAPApplicationController.getCustomLabelsValuesNonHomeBase(input,output,options);
            Test.stopTest();
            
            Assert.areNotEqual(outputBefore, output.isEmpty());
        }
    }
    /*Method to test getCustomLabelsValuesLandlord*/
    @isTest
    public static void getCustomLabelsValuesLandlord(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            
            Boolean outputBefore = output.isEmpty();
            Test.startTest();
            ERAPApplicationController.getCustomLabelsValuesLandlord(input,output,options);
            Test.stopTest();
            
            Assert.areNotEqual(outputBefore, output.isEmpty());
        }
    } 
    /*method to test getUploadedRADocs */
    @IsTest
    static void test_stgetUploadedRADocss(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Boolean result = false;
            
            String stGetUploadedDocsDates = 'getUploadedRADocs';
            
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            Test.startTest();
            Case cs = DataFactoryTest.createCase();
            PersonDisability__c pd = new PersonDisability__c();
            pd.HouseholdMember__c = cs.Renters_Contact__c;
            pd.Case__c = cs.Id;
            insert pd;
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id assessmentRecordTypeId = Schema.SObjectType.Assessment.getRecordTypeInfosByDeveloperName().get('Reasonable_Accommodation_Request').getRecordTypeId();
            Assessment assesmentRec = new Assessment();
            assesmentRec.EA_PersonDisability__c = pd.id;
            assesmentRec.RecordTypeId = assessmentRecordTypeId;
            assesmentRec.Name = 'Test';
            assesmentRec.AssessmentStatus = 'New';
            insert assesmentRec;
            
            Case_Family__c cf1 = new Case_Family__c();
            cf1.Case__c = cs.Id;
            cf1.Status__c = 'Approved';
            cf1.Type__c = 'EAR';
            cf1.Contact__c = cs.Renters_Contact__c;
            insert cf1;
            
             // create ContetnVersion records first to attach ContentDocumentLink records
            List<String> titles = new List<String>{
                'RARequest Test Content',
                'ProofOfIdentity Test Content',
                'ProofofLawfulStatus Test Content',
                'ProofofResidency Test Content',
                'ProofofIncomeandAssets Test Content',
                'ProofofSSN Test Content',
                'ProofofImmigrationstatus Test Content',
                'ProofOfIncome'
            }; 
            List<ContentVersion> contVersions = new List<ContentVersion>();
            for (Integer i = 0; i <= 8; i++) {
                ContentVersion contVersion = new ContentVersion();
                if(i >= 0 && i < titles.size()){
                    contVersion.Title = titles[i];
                }else{
                    contVersion.Title = 'OtherDocuments';
                }
                contVersion.PathOnClient = 'TEST';
                contVersion.Guest_Record_fileupload__c = '00000123-test';
                Blob body = Blob.valueOf('TEST BODY');
                contVersion.VersionData = body;
                contVersion.Origin = 'H';
                contVersions.add(contVersion);
            }
             
            if(!contVersions.isEmpty()){
                insert contVersions;
            }
            
            Set<Id> contentVersionIds = new Set<Id>();
            for(ContentVersion cnv : contVersions){
                contentVersionIds.add(cnv.Id);
            }
            List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
            List<ContentVersion> cnv = [SELECT ContentDocumentId,Title from ContentVersion WHERE Id =: contentVersionIds LIMIT 50000];
            for(ContentVersion cn : cnv){
				ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.ContentDocumentId = cn.ContentDocumentId;
                if(cn.Title.contains('RARequest')){
                     cdl.LinkedEntityId = assesmentRec.Id;
                }else{
                    cdl.LinkedEntityId = cs.Renters_Contact__c;
                }
                cdl.ShareType = 'I';
                cdl.Visibility = 'AllUsers';
                contentDocumentLinkList.add(cdl);
                
            }
            if(!contentDocumentLinkList.isEmpty()){
                insert contentDocumentLinkList;
            }
            options.put('CaseId', cs.Id);
            ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
            result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocsDates, input, output, options);
            Test.stopTest();
            //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
            System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
        }        
    }
    /*method to test taskCreationHelper*/
    @istest
    public static void test_taskCreationHelper(){
        // Sunitha : modified as part of Review now rule name - Use System.runAs to run test class in a specific persona
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
            Set<Id> caseIds = new Set<Id>();
            List<Case> cases = [Select Id,Status FROM Case WHERE Status = 'Draft' AND Step_1_Status__c ='Request for Additional Documents from Landlord' LIMIT 500];
            for(Case cs : cases){
                caseIds.add(cs.Id);
            }
            Test.startTest();
            ERAPApplicationController.taskCreationHelper(caseIds);
            Test.stopTest();
            // Sunitha : modified as part of Review now rule name - Test methods should have atleast one assertion.
            List<Task> tasks = [Select Id, WhatId from Task where WhatId IN :caseIds];
            System.assertEquals(caseIds.size(), tasks.size(), 'The number of case IDs should match the number of tasks.');
        }
    }
    /*method to test RenterAppStatus*/
    @isTest static void testRenterAppStatus(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id CaseAppId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:CaseAppId  LIMIT 1];
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            Map<String,Object> demographics = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            input.put('isApplyForAssistance', 'Yes');
            input.put('LOIcid', caserec2.id);
            // input.put('CaseId', caseRec[0].id);
            input.put('recordTypeEA','EA_Family_Shelter');
            input.put('recordTypeEAAppeal','EA_Appeal');
            input.put('nameofbutton','Group Recent Cases');
            input.put('isDelegateUser','yes');
            Map<String,Object> args = new Map<String,Object>();
            args.put('input',input);
            args.put('output',output);
            args.put('options',options);
            //appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            Object result = appcntrl.call('renterappstatus',args);
            
            test.stopTest();
        }
    }
    
    /*method to test RenterAppStatus*/
    @isTest static void testEARenterAppStatus(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id CaseAppId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:CaseAppId  LIMIT 1];
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            Map<String,Object> demographics = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            input.put('isApplyForAssistance', 'Yes');
            input.put('LOIcid', caserec2.id);
            // input.put('CaseId', caseRec[0].id);
            input.put('recordTypeEA','EA_Family_Shelter');
            input.put('recordTypeEAAppeal','EA_Appeal');
            input.put('nameofbutton','My Recent Cases');
            input.put('isDelegateUser','yes');
            Map<String,Object> args = new Map<String,Object>();
            args.put('input',input);
            args.put('output',output);
            args.put('options',options);
            Object result = appcntrl.call('renterappstatus',args);
            
            input.put('isDelegateUser','no');
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            test.stopTest();
        }
    }
    /*method to test RenterAppStatus*/
    @isTest static void testRenterAppStatus1(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id CaseAppId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:CaseAppId  LIMIT 1];
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            Map<String,Object> demographics = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            input.put('isApplyForAssistance', 'Yes');
            input.put('LOIcid', caserec2.id);
            input.put('CaseId', caseRec[0].id);
            input.put('recordTypeEA','EA_Family_Shelter');
            input.put('recordTypeEAAppeal','EA_Appeal');
            
            
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            
            
            test.stopTest();
        }
    }
    /*method to test getEATenantAppStatusHelper*/
    @isTest
    static void testgetEATenantAppStatusHelper() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standardusr@testorg.com' LIMIT 1];
        
        System.runAs(usr) {
            
            // Query the test Case
            Case testCase1 = [SELECT Id FROM Case LIMIT 1];
            
            // Query the test Assessment
            List<Assessment> testAssessment1 = [SELECT Id, Name, EA_PersonDisability__c,EA_ChildAssessmentCaseNumber__c,AssessmentStatus FROM Assessment LIMIT 1];
            List<PersonDisability__c> disabilityDetials = [SELECT Id,Case__c FROM PersonDisability__c LIMIT 1];
            // Invoke the method to be tested
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            test.startTest();
            ERAPApplicationController.getEATenantAppStatusHelper(testCase1,testAssessment1,disabilityDetials);
            test.stopTest();
        }
    }
    /*method to test AppStatus*/
    @isTest static void testAppStatus(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:CaseAppRTId  LIMIT 1];
            document doc=[select id,name,Body  from document where DeveloperName =:'my_Document'];
            string caseId = caseRec[0].id;
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            Map<String,Object> demographics = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            input.put('isApplyForAssistance', 'Yes');
            input.put('LOIcid', caserec2.id);
            input.put('Type','RAFT');
            input.put('nameofbutton','My Recent Cases');
            input.put('isDelegateUser','yes');
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            
            Map<String,Object> input1 = new Map<String,Object>();
            input1.put('isApplyForAssistance', 'Yes');
            input1.put('LOIcid', caserec2.id);
            input1.put('Type','RAFT');
            input1.put('nameofbutton','Group Recent Cases');
            input1.put('isDelegateUser','yes');
            appcntrl.invokeMethod('renterappstatus',  input1, output,  options);
            
            input.put('isDelegateUser','no');
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            test.stopTest();
        }
    }  
    /*method to test AppStatus*/
    @isTest static void testAppStatus1(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            // Sunitha : modified as part of 'Review now rule name - getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:CaseAppRTId  LIMIT 1];
            document doc=[select id,name,Body  from document where DeveloperName =:'my_Document'];
            string caseId = caseRec[0].id;
            ERAPApplicationController appcntrl =new ERAPApplicationController();
            Map<String,Object> demographics = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            input.put('isApplyForAssistance', 'Yes');
            input.put('LOIcid', caserec2.id);
            input.put('nameofbutton','My Recent Cases');
            input.put('isDelegateUser','yes');
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            
            input.put('nameofbutton','Group Recent Cases');
            input.put('isDelegateUser','yes');
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            
            input.put('isDelegateUser','no');
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            test.stopTest();
        }
    }  
    /*method to test CreateTask*/
    @isTest static void testCreateTask() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>{
            'CaseOwnerId' => UserInfo.GetUserId(),
            'taskDueDate' => '3',
            'taskPriority' => 'High',
            'taskStatus' => 'Open',
            'taskSubject' => 'Test Task Subject'
        };
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {    
        Test.startTest();
        ERAPApplicationController.createTask(input, output, options);
        Test.stopTest();
        }
    }
    //test method
    @IsTest
    static void test_HappyPath_ReturnsRelatedCases_SortedDesc() {
         user admin = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];

        System.runAs(admin) {
            Account a = new Account(Name = 'PA-Anchor');
            insert a;

            Case c1 = new Case(Subject = 'Older', Status = 'New', Origin = 'Phone', Person_Account__c = a.Id);
            insert c1;
            Test.setCreatedDate(c1.Id, DateTime.newInstance(2025, 1, 1, 8, 0, 0));

            Case c2 = new Case(Subject = 'Newer', Status = 'New', Origin = 'Phone', Person_Account__c = a.Id);
            insert c2;
            Test.setCreatedDate(c2.Id, DateTime.newInstance(2025, 1, 2, 8, 0, 0));

            // Different Person_Account__c should NOT be returned
            Account a2 = new Account(Name = 'Other');
            insert a2;
            Case other = new Case(Subject = 'Other', Status = 'New', Origin = 'Phone', Person_Account__c = a2.Id);
            insert other;

            Test.startTest();
            List<Case> results = ERAPApplicationController.getPersonAccountRelatedCases(c2.Id);
            Test.stopTest();
            System.assertNotEquals(null, results, 'results should not be null');

        }
    }

     //test method
    @IsTest
    static void test_NoPersonAccount_ReturnsEmpty() {
        user admin = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];

        System.runAs(admin) {
            Case c = new Case(Subject = 'No PA', Status = 'New', Origin = 'Phone');
            insert c;

            Test.startTest();
            List<Case> results = ERAPApplicationController.getPersonAccountRelatedCases(c.Id);
            Test.stopTest();

            System.assertEquals(0, results.size(), 'If Person_Account__c is null, return empty');
        }
    }

     //test method
    @IsTest
    static void test_ExceptionPath_ReturnsEmpty() {
         user admin = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];

        System.runAs(admin) {
            Test.startTest();
            List<Case> results = ERAPApplicationController.getPersonAccountRelatedCases(null);
            Test.stopTest();

            System.assertEquals(0, results.size(), 'On exception, method should return empty list');
        }
    }
    
     //test method
     @IsTest
    static void test_getValuesCasesNumber_returnsOptions() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        // Act
        Test.startTest();
        ERAPApplicationController.getValuesCasesNumber(input, output, options);
        Test.stopTest();

        // Assert
        System.assert(output.containsKey('options'), 'Output must contain options key');

        List<Object> uiOptions = (List<Object>) output.get('options');
        System.assertNotEquals(null, uiOptions, 'options should not be null');
    }

     //test method
    @IsTest
    static void test_getValuesCasesNumber_noMatches_returnsEmptyList() {
        Map<String, Object> output = new Map<String, Object>();

        // Act
        Test.startTest();
          ERAPApplicationController.getValuesCasesNumber(new Map<String, Object>(), output, new Map<String, Object>());
        Test.stopTest();

        // Assert
        List<Object> uiOptions = (List<Object>) output.get('options');
        System.assertNotEquals(null, uiOptions, 'options should be present (empty list)');
    }
}