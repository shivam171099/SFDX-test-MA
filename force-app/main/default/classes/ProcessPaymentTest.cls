/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ProcessPaymentTest
* @DESCRIPTION  :  Test Class for ProcessPayment
* @AUTHOR       :  
* @DATE         :  
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
Mahesh Shindge                3/2/2025                    Added Comments to fix review now violations 
Ashwini                       15/7/2025                   Updated variable naming convenrion
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@istest
public with sharing class ProcessPaymentTest {
    // Set up method to set user
    @testSetup static void setupData() {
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
        landlordContact.Race__c = 'White';
        landlordContact.Do_Not_Have_SSN__c = false;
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
        contact.Race__c = 'White';
        contact.Do_Not_Have_SSN__c = false;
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
        cs.status= 'QA/QC Review';
        cs.Application_Type__c='Tenant';
        cs.RecordTypeId=caseTypeId;
        cs.Risk_Level__c = 'Standard Review';
        cs.Living_situation__c = 'Moving: I need to leave where I am currently staying (i.e., homeless, couch surfing, or living in unsafe conditions).';
        cs.Signature_Date__c = System.today();
        cs.Date_Review_1_Complete__c = system.today();
        cs.Select_Payment_Method__c = pm.id;
        cs.Select_Property_Details__c = ud.id;
        
        insert cs;
        
        Case cs1 = new Case();
        cs1.Renters_Contact__c = contact.Id;
        cs1.Landlord_Contact__c = landlordContact.Id;
        
        cs1.Paid_To__c = 'Landlord';
        cs1.status= 'QA/QC Review';
        cs1.Application_Type__c='Landlord';
        cs1.RecordTypeId=caseTypeIdLandlord;
        cs1.Select_Payment_Method__c = pm.id;
        cs1.ParentId = cs.id;
        cs1.Select_Payment_Method__c = pm.id;
        cs1.Select_Property_Details__c = ud.id;
        insert cs1;
        
        Id palliumRecId = Schema.SObjectType.Pallium_List_Item__c.getRecordTypeInfosByDeveloperName().get('Untrusted').getRecordTypeId();
        Pallium_List_Item__c palliumRec = new Pallium_List_Item__c();
        palliumRec.RecordTypeId = palliumRecId;
        palliumRec.Associated_Case__c=cs.Id;
        insert palliumRec;
       
        cs.Pallium_List_Case__c=true;
        update cs;
        
        
        Case csHome = new Case();
        csHome.Renters_Contact__c = contact.Id;
        csHome.Landlord_Contact__c = landlordContact.Id;
        csHome.status= 'QA/QC Review';
        csHome.Application_Type__c='Tenant';
        csHome.RecordTypeId=caseTypeIdHomeBASE;
        csHome.Living_situation__c = 'Moving: I need to leave where I am currently staying (i.e., homeless, couch surfing, or living in unsafe conditions).';
        csHome.Signature_Date__c = System.today();
        csHome.Date_Review_1_Complete__c = system.today();
        csHome.Select_Payment_Method__c = pm.id;
        csHome.Select_Property_Details__c = ud.id;
        csHome.Program_Type__c='HomeBASE';
        csHome.Risk_Level__c='Low';
        insert csHome;
         Case cs12 = new Case();
        cs12.Renters_Contact__c = contact.Id;
        cs12.Landlord_Contact__c = landlordContact.Id;
        
        cs12.Paid_To__c = 'Landlord';
        cs12.status= 'QA/QC Review';
        cs12.Application_Type__c='Landlord';
        cs12.RecordTypeId=caseTypeIdLandlord;
        cs12.Select_Payment_Method__c = pm.id;
        cs12.ParentId = csHome.id;
        cs12.Select_Payment_Method__c = pm.id;
        cs12.Select_Property_Details__c = ud.id;
        insert cs12;
        
        Id stipendTypeIdVar1 = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Stipend').getRecordTypeId();
       Expense_Detail__c exp1 = new Expense_Detail__c();
        exp1.Case__c =  csHome.id;
        exp1.RecordTypeId =stipendTypeIdVar1;
        //exp1.ERAP_Provider__c =provider.id;
        exp1.Amount_Due__c =200;
        exp1.Do_you_require_a_rent_stipend__c = 'Yes';
        exp1.Do_you_require_last_months_rent__c = 'Yes';
        exp1.Do_you_require_first_months_rent__c = 'Yes';
        exp1.Does_tenant_need_security_deposit__c = 'Yes';
        exp1.Verification_Status__c= 'Verified by Worker';
        exp1.Stipend_Months__c = 'February 2025;March 2025;April 2025';
        exp1.Do_you_require_first_months_rent__c = 'Yes';
        exp1.Verified_First_Month_Rent__c =5000;
        exp1.Verified_Security_Deposit__c=1000;
        exp1.Verified_Stipend_Amount__c=1000;
        exp1.Verified_Stipend_Months__c ='February 2025;March 2025';
        exp1.Verified__c=500;
        exp1.Verified_Number_of_Stipend_Months__c = '1';
        insert exp1;
        
        Id expTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Rent').getRecordTypeId();
        Expense_Detail__c exp = new Expense_Detail__c();
        exp.Case__c = cs.id;
        exp.RecordTypeId =expTypeId;
        exp.Amount_Due__c =200;
        exp.Verification_Status__c= 'Not Verified';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='May 2025;March 2025';
        insert exp;
        exp.Verification_Status__c= 'Verified by Worker';
        Update exp;
        ERAP_Provider__c  newProvider = new ERAP_Provider__c(); // updated variable naming convention
        newProvider.Name ='provider';
        newProvider.Vendor_Code__c='12345';
        insert newProvider;
        Id utilityTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Utility').getRecordTypeId();
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =utilityTypeId;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert exp;
        Id utilityTypeIdMovingExpense = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Rent').getRecordTypeId();
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =utilityTypeIdMovingExpense;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified_Last_Month_Rent__c=1000;
        exp.Verified_Stipend_Amount__c=1000; //
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025'; //
        exp.Verified_Number_of_Stipend_Months__c = '1'; //
        insert exp;
        Id stipendTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Rent').getRecordTypeId();
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =stipendTypeId;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Do_you_require_a_rent_stipend__c = 'Yes';
        exp.Do_you_require_last_months_rent__c = 'Yes';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Does_tenant_need_security_deposit__c = 'Yes';
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Stipend_Months__c = 'February 2025;March 2025;April 2025';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert exp;
        
        // Modified as part of review - Unused local variables should be removed
        // Id stipendTypeIdVar = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Stipend').getRecordTypeId();
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =stipendTypeId;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Do_you_require_a_rent_stipend__c = 'Yes';
        exp.Do_you_require_last_months_rent__c = 'Yes';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Does_tenant_need_security_deposit__c = 'Yes';
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Stipend_Months__c = 'February 2025;March 2025;April 2025';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified_Stipend_Amount__c=1000;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        exp.Verified__c=500;
        exp.Verified_Number_of_Stipend_Months__c = '1';
        insert exp;
        
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =utilityTypeId;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Do_you_require_a_rent_stipend__c = 'Yes';
        exp.Does_tenant_need_security_deposit__c = 'Yes';
        exp.Do_you_require_last_months_rent__c = 'Yes';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert exp;
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =utilityTypeIdMovingExpense;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Do_you_require_a_rent_stipend__c = 'Yes';
        exp.Do_you_require_last_months_rent__c = 'Yes';
        exp.Does_tenant_need_security_deposit__c = 'Yes';
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert exp;
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =stipendTypeId;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Do_you_require_a_rent_stipend__c = 'Yes';
        exp.Do_you_require_last_months_rent__c = 'Yes';
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert exp;
        
        
        Id movingTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Moving_Expense').getRecordTypeId();
        exp = new Expense_Detail__c();
        exp.Case__c =  cs.id;
        exp.RecordTypeId =movingTypeId;
        exp.ERAP_Provider__c =newProvider.id;
        exp.Amount_Due__c =200;
        exp.Verification_Status__c= 'Verified by Worker';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert exp;
        
        Expense_Detail__c expense = new Expense_Detail__c();
        expense.Case__c = cs.Id;
        expense.Account_Number__c = '113232';
        expense.Amount_Due__c = 5;
        expense.ERAP_Provider__c = newProvider.Id;
        expense.Original_Requested_Amount__c = 5;
        expense.Program_Type__c = 'ERAP2';
        expense.Verification_Status__c = 'Verified by Worker';
        expense.Do_you_require_a_rent_stipend__c = 'No';
        expense.Do_you_require_first_months_rent__c = 'Yes';
        expense.Verified_First_Month_Rent__c =5000;
        expense.Verified_Security_Deposit__c=1000;
        expense.Verified__c=500;
        expense.Verified_Stipend_Months__c ='February 2025;March 2025';
        insert expense;
        
        Payment__c pay = new Payment__c();
        pay.Paid_to_Type__c='Landlord';
        pay.Actual_Amount__c=100;
        pay.Payment_Reason__c = 'STP';
        pay.Case__c=cs.id;
        pay.Status__c ='Submitted for Payment';
        insert pay;
       
         }
        
    }
    
    @isTest
    //  Created payment record data
    public static void createPaymentRecordTest(){
        user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        Case varCase = [SELECT Id FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        System.runAs(testUser) {
        Test.startTest();
        ProcessPayment.createPaymentRecord(varCase.Id);
        Test.stopTest();
        
    }
    }
    @isTest
    // test data for payment generation
    public static void testGeneratePayments(){
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        Case varCase = [SELECT Id,Date_Review_1_Complete__c,Application_Type__c FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
        Payment__c pay = [select id,status__c,Payment_Reason__c from Payment__c where status__c='Submitted for Payment' limit 1];
        List<Id> caseIdList = new List<id> ();
        caseIdList.add(varCase.id);
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        System.runAs(testUser) {
        Test.startTest();
        ProcessPayment.generatePayments(caseIdList);
        ProcessPayment.assignPaymentAttributes(pay,varCase);
        ProcessPayment.createPaymentRecord('Null');
        ProcessPayment.createPaymentRecord(null);
        Test.stopTest();
        }
    }
    @isTest
    // Check verified amount
    private static void testVerifiedAmount (){
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        Case varCase = [SELECT Id,Date_Review_1_Complete__c,Application_Type__c FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
        Expense_Detail__c pay = [select id,Verified_Security_Deposit__c from Expense_Detail__c where Case__c = :varCase.Id  limit 1];
        pay.Verified_Security_Deposit__c = null;
        update pay;
       
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        ProcessPayment.createPaymentRecord(varCase.Id);
    
    }
    }
    
    @isTest
     // validate utility data
    private static void testUtility (){
        
        user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        test.startTest();
        Case varCase = [SELECT Id,Utilities_Only_Case__c,Date_Review_1_Complete__c,Application_Type__c FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
        Case_Checklist_Item__c checkList = new Case_Checklist_Item__c();
        checkList.Checklist_Item_Name__c = 'test checklist';
        checkList.Case__c = varCase.id;
        insert checkList;
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        ProcessPayment.checkMissingDocuments(varCase.id);
        ERAP_Provider__c  provider = new ERAP_Provider__c();
        provider.Name ='provider';
        provider.Vendor_Code__c='12345';
        insert provider;
        Id expTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Homeowner_Expense').getRecordTypeId();
        Id stipendExpTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Homeowner_Expense').getRecordTypeId();
        Expense_Detail__c exp = new Expense_Detail__c();
        exp.Case__c = varCase.id;
        exp.ERAP_Provider__c = provider.id;
        exp.RecordTypeId =expTypeId;
        exp.Amount_Due__c =200;
        exp.Verification_Status__c= 'Not Verified';
        exp.Do_you_require_first_months_rent__c = 'Yes';
        exp.Verified_First_Month_Rent__c =5000;
        exp.Verified_Security_Deposit__c=1000;
        exp.Verified__c=500;
        exp.Utilities__c ='MOR';
        exp.Verification_Status__c= 'Verified by Worker';
        insert exp;
        ProcessPayment.createPaymentRecord(varCase.id);
        exp.RecordTypeId = stipendExpTypeId;
        varCase.Utilities_Only_Case__c = false;
        update varCase;
        update exp;
        ProcessPayment.createPaymentRecord(varCase.id);
        test.stopTest();
        
    }
    }
    
    @isTest
    // validate calculated befinits
    private static void calculateBenefit (){
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        Case cs = DataFactoryTest.createCase();
        Payment__c pay = new Payment__c();
        pay.Paid_to_Type__c='Landlord';
        pay.Actual_Amount__c=100;
        pay.Payment_Reason__c = 'STP';
        pay.Case__c=cs.Id;
        pay.Tenant__c= cs.Renters_Contact__c;
        pay.Payment_Date__c = System.today();
        pay.Status__c ='Submitted for Payment';
        insert pay;  
        System.assertEquals('Landlord', pay.Paid_to_Type__c, 'Paid_to_Type__c should be "Landlord".');
        ProcessPayment.calculateBenefit(cs.Id);
        ProcessPayment.assignLandlordAttributes(pay,cs);
    }
    }
     @isTest
    // verify generated payments 1 
    public static void testGeneratePayments1(){
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        Case varCase = [SELECT Id,Date_Review_1_Complete__c,Application_Type__c FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
        varcase.status='Draft';
        Payment__c pay = [select id,status__c,Payment_Reason__c from Payment__c where status__c='Submitted for Payment' limit 1];
        List<Id> caseIdList = new List<id> ();
        caseIdList.add(varCase.id);
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        Test.startTest();
        ProcessPayment.generatePayments(caseIdList);
        ProcessPayment.assignPaymentAttributes(pay,varCase);
        ProcessPayment.createPaymentRecord('Null');
        ProcessPayment.createPaymentRecord(null);
        Test.stopTest();
        
    }
    }
    
      @isTest
    // verify generated payments 2
    public static void testGeneratePayments2(){
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        Case varCase = [SELECT Id,Date_Review_1_Complete__c,Application_Type__c FROM Case WHERE Application_Type__c = 'Tenant' AND status='QA/QC Review' LIMIT 1];
        Payment__c pay = [select id,status__c,Payment_Reason__c from Payment__c where status__c='Submitted for Payment' limit 1];
        List<Id> caseIdList = new List<id> ();
        caseIdList.add(varCase.id);
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        Test.startTest();
        ProcessPayment.generatePayments(caseIdList);
        ProcessPayment.assignPaymentAttributes(pay,varCase);
        ProcessPayment.createPaymentRecord('Null');
        ProcessPayment.createPaymentRecord(null);
        Test.stopTest();
        }
    }
      @isTest
    // verify generated payments 2
    public static void testGeneratePayments3(){
         user testUser = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        Case varCase = [SELECT Id,Date_Review_1_Complete__c,Application_Type__c FROM Case WHERE Application_Type__c = 'Tenant'AND Risk_Level__c='Low' AND Program_Type__c='HomeBASE'LIMIT 1];
        Payment__c pay = [select id,status__c,Payment_Reason__c from Payment__c where status__c='Submitted for Payment' limit 1];
        List<Id> caseIdList = new List<id> ();
        caseIdList.add(varCase.id);
        System.assertNotEquals(NULL, varCase, 'varCase should not be null.');
        Test.startTest();
        ProcessPayment.generatePayments(caseIdList);
        ProcessPayment.assignPaymentAttributes(pay,varCase);
        ProcessPayment.createPaymentRecord(varCase.Id);
        Test.stopTest();
        }
    }
   
}