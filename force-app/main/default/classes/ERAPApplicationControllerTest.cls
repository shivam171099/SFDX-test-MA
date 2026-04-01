@isTest
public with sharing class ERAPApplicationControllerTest {
    @testSetup static void methodName() { 
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        System.runAs(testUser) {
            String firstName = 'Test';
            String lastName = 'Test';
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Standard Account').getRecordTypeId();
            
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
            insert contact;
            
            ERAP_Provider__c prov= new ERAP_Provider__c();
            prov.provider_name__c='new provider';
            insert prov;
            
            list<case> insertCaseList=new List<case>();
            
            
            
            
            for(integer i=1;i<8;i++){
                Id caseTypeId;
                if(i == 1){
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Appeal').getRecordTypeId();
                }
                else if(i == 2){
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('EA Family Shelter').getRecordTypeId();
                } else{
                    caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('HomeBASE Application').getRecordTypeId();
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
            
            Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
            Case cs2 = new Case();
            cs2.Renters_Contact__c = contact.Id;
            cs2.Paid_To__c = 'Landlord';
            cs2.status= 'Draft';
            cs2.city__c = 'Acton';
            cs2.How_many_members_reside_in_the_unit__c ='1';
            cs2.Total_household_annual_income__c = 10000;
            cs2.Application_Type__c='Tenant';
            cs2.RecordTypeId=CaseAppRTId;
            insert cs2;
            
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
            Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('EA Family Shelter').getRecordTypeId();
            
            // Create a test Case
            Case testCase = new Case(
                Status = 'Submitted',
                RecordTypeId = caseRecordTypeId
            );
            insert testCase;
            
            // Create a test Contact
            Contact testContact = new Contact(
                LastName = 'Doe'
            );
            insert testContact;
            
            // Create a test Person Disability record
            PersonDisability__c testPersonDisability = new PersonDisability__c(
                HouseholdMember__c = testContact.Id
            );
            insert testPersonDisability;
            
            // Create a test Assessment record
            RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'EA_ReasonableAccommodationAssessment' AND SObjectType = 'Assessment' LIMIT 1];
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
            insert testAssessment;
        }
    }
    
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
    
    @isTest static void testAppController (){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
            Case caseRec2 = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case where recordtypeId=:CaseAppRTId  LIMIT 1];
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
    @isTest private static void testQueryMethod(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            ERAPApplicationController.getObjectQuery('Case');
            test.stopTest();
        }
    }
    
    @isTest static void AccountDeleteTest() {
        
        Account acct = new Account(Name='Test Account');
        insert acct;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(acct, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void CaseDeleteTest() {
        
        Case csObj = new Case();
        csObj.Status = 'Draft';
        csObj.Application_Type__c ='Landlord';
        csObj.Origin = 'Web'; 
        insert csObj;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(csObj, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void ContactDeleteTest() {
        
        Contact con = new Contact(FirstName='Tenant',LastName='Contact', Contact_Type__c = 'Household', Birthdate = System.today(),
                                  SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',
                                  Relationship__c = 'Spouse',Race__c = 'White');
        insert con;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(con, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void PalliumListItemDeleteTest() {
        
        Pallium_List_Item__c PalliumObj = new Pallium_List_Item__c();
        PalliumObj.Approval_Status__c = 'Draft';
        PalliumObj.Request_Type__c = 'Add';
        insert PalliumObj;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(PalliumObj, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void PaymentMethodDeleteTest() {
        
        Payment_Method__c pay = new Payment_Method__c(Accounting_Key__c ='626262',Preferred_Method_of_Payment__c='ACH');
        insert pay;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(pay, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void UNDeleteTest() {
        
        Unit_Details__c und= new Unit_Details__c (City__c='Boston');
        und.state__c='MA';
        und.Street__c='test';
        und.ZipCode__c='50007';
        insert und;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(und, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    
    @isTest static void ERPTest() {
        
        ERAP_Provider__c erp= new ERAP_Provider__c (Name='Boston');
        insert erp;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(erp, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void INPTest() {
        
        Income__c inp= new Income__c (Amount__c= 100);
        insert inp;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(inp, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void DCPTest() {
        
        List<Case> cases = [SELECT Id From Case LIMIT 1];
        Case_Checklist_Item__c dcp= new Case_Checklist_Item__c (Checklist_Item_Name__c= 'Test Document',Case__c=cases[0].Id);
        insert dcp;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(dcp, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void payTest() {
        
        Payment__c pymt= new Payment__c (Actual_Amount__c= 100);
        insert pymt;
        
        Test.startTest();
        Database.DeleteResult result = Database.delete(pymt, false);
        Test.stopTest();
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    
    @isTest static void expenseDTest() {
        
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
        
        System.assert(!result.isSuccess());
        System.assert(result.getErrors().size() > 0);
        System.assertEquals('The record can not be deleted',
                            result.getErrors()[0].getMessage());
    }
    @IsTest
    static void test_invokeMethod(){
        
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
    
    @IsTest
    static void test_stGetUploadedDocs(){
        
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
    @IsTest
    static void test_stGetUploadedDocsAppeal(){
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
    
    @IsTest
    static void test_stGetUploadedLandlordDocs(){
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
    @IsTest
    static void test_updateDocumentTitle(){
        
        Boolean result = false;
        
        String strUpdateDocumentTitle = 'updateDocumentTitle';
        
        Map<String,Object> input = new Map<String,Object>();
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        
        Case CreateCase = new Case();
        options.put('caseId', CreateCase.Id);
        ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
        result = fileUploaderControllerInstance.invokeMethod(strUpdateDocumentTitle, input, output, options);
        //TODO: invokeMEthod() in  class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
        System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
    }
    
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
            system.assert(cs!=null);
            test.stopTest();
        }
    }
    
    @isTest
    public static void callIdMETest(){
        List<String> lstAuthCodeIdME = new List<String>();
        lstAuthCodeIdME.add('68a2be2d8ee94afda9f289d5fa92dfd6');
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('POST'));
        ERAPApplicationController.callIdME(lstAuthCodeIdME);
        Test.stopTest();
    }
    
    @isTest
    public static void getIdMEResponseTest(){
        Http http = new Http();
        String accessToken = '59356467b3c1425dacdeebdeacd4869e';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('GET'));
        ERAPApplicationController.getIdMEResponse(accessToken,http);
        Test.stopTest();
        
    }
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
            insert contact;
            
            string  caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
            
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
    
    @isTest
    public static void getRelatedContacts(){
        Test.startTest();
        Contact con = [Select Id from Contact limit 1];
        ERAPApplicationController.getRelatedContacts(con.Id);
        Test.stopTest();        
    }
    @isTest
    public static void getCustomLabelsValuesHomeBaseTest(){
        Map<String,Object> input = new Map<String,Object>();
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        
        Boolean outputBefore = output.isEmpty();
        Test.startTest();
        ERAPApplicationController.getCustomLabelsValuesHomeBase(input,output,options);
        Test.stopTest();
        
        Assert.areNotEqual(outputBefore, output.isEmpty());
    }
    
    @isTest
    public static void getCustomLabelsValuesNonHomeBaseTest(){
        Map<String,Object> input = new Map<String,Object>();
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        
        Boolean outputBefore = output.isEmpty();
        Test.startTest();
        ERAPApplicationController.getCustomLabelsValuesNonHomeBase(input,output,options);
        Test.stopTest();
        
        Assert.areNotEqual(outputBefore, output.isEmpty());
    }
    
    @isTest
    public static void getCustomLabelsValuesLandlord(){
        Map<String,Object> input = new Map<String,Object>();
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        
        Boolean outputBefore = output.isEmpty();
        Test.startTest();
        ERAPApplicationController.getCustomLabelsValuesLandlord(input,output,options);
        Test.stopTest();
        
        Assert.areNotEqual(outputBefore, output.isEmpty());
    } 
    
    @IsTest
    static void test_stgetUploadedRADocss(){
        
        Boolean result = false;
        
        String stGetUploadedDocsDates = 'getUploadedRADocs';
        
        Map<String,Object> input = new Map<String,Object>();
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        
        Case cs = DataFactoryTest.createCase();
        PersonDisability__c pd = new PersonDisability__c();
        pd.HouseholdMember__c = cs.Renters_Contact__c;
        pd.Case__c = cs.Id;
        insert pd;
        
        Id assessmentRecordTypeId = Schema.SObjectType.Assessment.getRecordTypeInfosByName().get('Reasonable Accommodation Request').getRecordTypeId();
        Assessment assesmentRec = new Assessment();
        assesmentRec.EA_PersonDisability__c = pd.id;
        assesmentRec.RecordTypeId = assessmentRecordTypeId;
        assesmentRec.Name = 'Test';
        assesmentRec.AssessmentStatus = 'New';
        insert assesmentRec;
        
        ContentVersion contVersion = new ContentVersion();
        contVersion.Title = 'RARequest Content';
        contVersion.PathOnClient = 'TEST';
        contVersion.Guest_Record_fileupload__c = '00000123-test';
        contVersion.Anonymous_fileupload__c = assesmentRec.Id +'-test';
        Blob body = Blob.valueOf('TEST BODY');
        contVersion.VersionData = body;
        contVersion.Origin = 'H';
        insert contVersion;
        
        
        List<ContentVersion> cnv = [SELECT ContentDocumentId from ContentVersion WHERE Id =: contVersion.Id LIMIT 50000];
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = cnv[0].ContentDocumentId;
        cdl.LinkedEntityId = assesmentRec.Id;
        cdl.ShareType = 'I';
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
        options.put('CaseId', cs.Id);
        ERAPApplicationController fileUploaderControllerInstance = new ERAPApplicationController();
        Test.startTest();
        result = fileUploaderControllerInstance.invokeMethod(stGetUploadedDocsDates, input, output, options);
        Test.stopTest();
        //TODO: invokeMEthod() in ERAPApplicationController class is supposed to return "true" value when it's processed successfully. if not, the Boolean value is meaningless.
        System.assertEquals(true, result, 'fileUploaderControllerInstance.invokeMethod() returns wrong value.');
        
    }
    @istest
    public static void test_taskCreationHelper(){
        Set<Id> caseIds = new Set<Id>();
        List<Case> cases = [Select Id,Status FROM Case WHERE Status = 'Draft' AND Step_1_Status__c ='Request for Additional Documents from Landlord' LIMIT 500];
        for(Case cs : cases){
            caseIds.add(cs.Id);
        }
        Test.startTest();
        ERAPApplicationController.taskCreationHelper(caseIds);
        Test.stopTest();
    }
    
    @isTest static void testRenterAppStatus(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            Id CaseAppId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('EA Family Shelter').getRecordTypeId();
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
            
            
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            
            
            test.stopTest();
        }
    }
    
    @isTest static void testRenterAppStatus1(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            Id CaseAppId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('EA Family Shelter').getRecordTypeId();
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
    @isTest
    static void testgetEATenantAppStatusHelper() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standardusr@testorg.com' LIMIT 1];
        System.debug('Test User Retrieved: ' + usr);
        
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
    
    @isTest static void testAppStatus(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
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
            
            
            
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            
            
            test.stopTest();
        }
    }  
    
    @isTest static void testAppStatus1(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            test.startTest();
            List<Case> caseRec = [Select Id, status, City__c, How_many_members_reside_in_the_unit__c, Total_household_annual_income__c from Case LIMIT 7];
            Id CaseAppRTId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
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
            appcntrl.invokeMethod('renterappstatus',  input, output,  options);
            test.stopTest();
        }
    }  
}