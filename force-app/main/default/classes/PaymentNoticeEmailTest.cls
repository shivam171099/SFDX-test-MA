@isTest
// This class is used to test email notification for payments
public With Sharing class PaymentNoticeEmailTest {
    // This is a test setup method used to load moke data.
 @testSetup static void setupData() {
        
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
       
        insert csHome;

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
     
        ERAP_Provider__c  newProvider = new ERAP_Provider__c(); //updated naming convention as part of Review Now Changes.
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
        
        //Id stipendTypeIdVar = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Stipend').getRecordTypeId();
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
    // This method is used to test Paid Payments for Tenant
    @isTest
    public static void paidPaymentsTest(){ //Updated Method names to comply with a naming convention.
      	UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        //system.debug('portalRole is ' + portalRole);
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            UserRoleId = portalRole.Id,
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert testUser;        
        System.runAs(testUser) 
        {
            Case varCase = [SELECT Id FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
            PaymentNoticeEmail testNotice = new PaymentNoticeEmail();
            testNotice.caseId = varCase.Id;
            testNotice.caseLang = 'en_US';
            system.AssertEquals('en_US',testNotice.caseLang, 'testNotice.caseLang should be "en_US".');
            Test.startTest();
                testNotice.getPaidPayments();
            Test.stopTest();
        }
    }
    // This method is used to test Payments for Tenant
    @isTest
    public static void paymentsTest(){ //Updated Method names to comply with a naming convention.
      	UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        //system.debug('portalRole is ' + portalRole);
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            UserRoleId = portalRole.Id,
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert testUser;        
        System.runAs(testUser) 
        {
            Case varCase = [SELECT Id FROM Case WHERE Application_Type__c = 'Tenant' LIMIT 1];
            PaymentNoticeEmail testNotice = new PaymentNoticeEmail();
            testNotice.caseId = varCase.Id;
            testNotice.caseLang = 'en_US';
            system.AssertEquals('en_US',testNotice.caseLang, 'testNotice.caseLang should be "en_US".');
            Test.startTest();
                testNotice.getpayments();
            Test.stopTest();
        }
    }
}