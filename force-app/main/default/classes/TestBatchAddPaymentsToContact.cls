@isTest
/*Test class for BatchAddPaymentsToContact*/
/*Updated method name : testAddPaymentsMethod, as part of ReviewNow violation fix - Method naming convention - 01/13/2026*/
private class TestBatchAddPaymentsToContact{
     /*setup data to validate BatchAddPaymentsToContact*/
    @testSetup static void setupData() {
        
        // Create a test user
        Profile profileDetials = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User uDetails = new User(
            Alias = 'testu',
            Email='testuser@example.com',
            EmailEncodingKey='UTF-8',
            LastName='Test',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId = profileDetials.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='testchangepass@example.com'
        );
        insert uDetails;
        
        System.runAs(uDetails) {
            String firstName = 'Test';
            String lastName = 'Test';
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
            
            Account account = new Account();
            account.Name = 'Utility'; 
            account.RecordTypeId=recordTypeId;
            insert account;    
            
            // Fix: Using unique SSN values to avoid DUPLICATES_DETECTED error from duplicate detection rules
            Contact landlordContact = new Contact();
            landlordContact.FirstName = firstName;
            landlordContact.LastName = lastName;
            landlordContact.SOA_Vendor_Code__c = '12345';
            landlordContact.Verification_Status__c = 'Verified by Worker';
            landlordContact.Birthdate=Date.today().addYears(-5);
            landlordContact.Contact_Type__c = 'Household';
            landlordContact.SSN__c = '111111111';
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
            CaseContact.SSN__c = '222222222';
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
            PaymentContact.SSN__c = '333333333';
            PaymentContact.Contact_Gender__c = 'Man (Boy, if child)';
            PaymentContact.Ethnicity__c = 'Hispanic/Latino';
            PaymentContact.Relationship__c = 'Spouse';
            PaymentContact.Race__c = 'White';
            PaymentContact.Do_Not_Have_SSN__c = false;
            insert PaymentContact;
           
            Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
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


    }
    @isTest
    /*Method to test AddPaymentsToContact*/
    public static void testAddPaymentsMethod() {
        
        User userInfo = [SELECT Id FROM User WHERE UserName='testchangepass@example.com' LIMIT 1];
        System.runAs(userInfo) {
            Exception unexpectedException; // Mahesh:ReviewNow Changes
            Test.startTest();
            try{
            BatchAddPaymentsToContact addPayments = new BatchAddPaymentsToContact();
            Id batchId = Database.executeBatch(addPayments,200);
            }catch(Exception e){
                unexpectedException = e;
            }
            Test.stopTest();
            
            // Mahesh:ReviewNow Chnages for assertion 
            Assert.areEqual(null, unexpectedException);
        }

    }
    
}