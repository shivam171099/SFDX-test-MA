@isTest
private class TestBatchAddPaymentsToContact{
    @testSetup static void setupData() {
        
        String firstName = 'Test';
        String lastName = 'Test';
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Standard Account').getRecordTypeId();
        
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

        Contact CaseContact = new Contact();
        CaseContact.FirstName = 'Case';
        CaseContact.LastName = 'Test';
        CaseContact.Birthdate=Date.today().addYears(-5);
        CaseContact.Contact_Type__c = 'Household';
        CaseContact.SSN__c = '132465798';
        CaseContact.Contact_Gender__c = 'Man (Boy, if child)';
        CaseContact.Ethnicity__c = 'Hispanic/Latino';
        CaseContact.Relationship__c = 'Spouse';
        CaseContact.Race__c = 'White';
        CaseContact.Do_Not_Have_SSN__c = false;
        insert CaseContact;
        
        Contact PaymentContact = new Contact();
        PaymentContact.FirstName = 'Payment';
        PaymentContact.LastName = 'Test';
        PaymentContact.Birthdate=Date.today().addYears(-5);
        PaymentContact.Contact_Type__c = 'Household';
        PaymentContact.SSN__c = '132465798';
        PaymentContact.Contact_Gender__c = 'Man (Boy, if child)';
        PaymentContact.Ethnicity__c = 'Hispanic/Latino';
        PaymentContact.Relationship__c = 'Spouse';
        PaymentContact.Race__c = 'White';
        PaymentContact.Do_Not_Have_SSN__c = false;
        insert PaymentContact;
       
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
        Case cs = new Case();
        cs.Renters_Contact__c = CaseContact.Id;
        cs.Landlord_Contact__c = landlordContact.Id;
        cs.status= 'App Timeout';
        cs.Application_Type__c='Tenant';
        cs.RecordTypeId=caseTypeId;
        cs.Living_situation__c = 'Moving: I need to leave where I am currently staying (i.e., homeless, couch surfing, or living in unsafe conditions).';
        cs.Date_Submitted__c = null;
       
        insert cs;
        
        Payment__c pay = new Payment__c();
        pay.Tenant__c = PaymentContact.Id;
        pay.Case__c = cs.Id;
        pay.Paid_to_Type__c='Landlord';
        pay.Actual_Amount__c=100;
        pay.Payment_Reason__c = 'STP';
        pay.Case__c=cs.id;
        pay.Status__c ='Submitted for Payment';
        insert pay;
        


    }
    @isTest
    public static void TestAddPaymentsMethod() {
        Test.startTest();
        BatchAddPaymentsToContact addPayments = new BatchAddPaymentsToContact();
        Id batchId = Database.executeBatch(addPayments,200);
    	Test.stopTest();

    }
    
}