/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  partialPaymentsControllerTest
* @DESCRIPTION  :  Test Class for partialPaymentsController
* @AUTHOR       :  
* @DATE         :  
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
Mahesh Shindge                3/2/2025                    Added Comments to fix review now violations 
Ashwini                       07/15/2025                  Updated Class names to comply with a naming convention.
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@isTest
public With Sharing class PartialPaymentsControllerTest {
    // set test user in setup method
    @testSetup static void setupData() {
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        
        
    }
    // Query data to validate no expense
    @istest
    static void noExpenseTest(){  
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            //used getRecordTypeInfosByDeveloperName() - ReviewNow: Sunitha
            Id utilsRecTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Utility').getRecordTypeId();
            Case appreviewCase = new Case(Status = 'Funding Decision');
            insert appreviewCase;         
            PageReference pageRef = Page.partialPayments;
            Test.setCurrentPage(pageRef);
            List<Expense_Detail__c> insertExp = new List<Expense_Detail__c>();
            pageRef.getParameters().put('id',appreviewCase.id);     
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(insertExp);
            stdSetController.setSelected(insertExp);
            partialPaymentsController objTest = new PartialPaymentsController(stdSetController);
            Test.startTest();
            objTest.genrateExpense();    
            Test.stopTest();
        }       
    }
    // correct expense wrong test
    @isTest
    static void correctExpenseWrongStatusTest(){ 
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
             //used getRecordTypeInfosByDeveloperName() - ReviewNow: Sunitha
            Id utilsRecTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Utility').getRecordTypeId();
            Case draftreviewCase = new Case(Status = 'Draft');
            insert draftreviewCase;
            Contact newcon = new Contact(Case__c = draftreviewCase.id, FirstName='Tenant',LastName='Contact', Birthdate=Date.today().addYears(-15), Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
            insert newcon;        
            List<Expense_Detail__c> insertExpDetails = new List<Expense_Detail__c>();
            Expense_Detail__c correctExpense = new Expense_Detail__c(recordTypeId = utilsRecTypeId,Case__c = draftreviewCase.Id, Amount_Due__c = 123,Verification_Status__c = 'Moved to Another Case');
            insertExpDetails.add(correctExpense);
            insert insertExpDetails;       
            
            Test.startTest();
            PageReference pageRef = Page.partialPayments;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('id',draftreviewCase.id);       
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(insertExpDetails);       
            partialPaymentsController objTest = new PartialPaymentsController(stdSetController);
            stdSetController.setSelected(insertExpDetails);
            objTest.genrateExpense();  
            Test.stopTest();    
        } 
    }
    // check diff case 
    @isTest
    static void diffCaseTest(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
             //used getRecordTypeInfosByDeveloperName() - ReviewNow: Sunitha
            Id utilsRecTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Utility').getRecordTypeId();
            Case appreviewCase1 = new Case(Status = 'Funding Decision');
            insert appreviewCase1;
            Case appreviewCase2 = new Case(Status = 'Funding Decision');
            insert appreviewCase2;
            Contact newcon = new Contact(FirstName='Tenant',LastName='Contact', Birthdate=Date.today().addYears(-15), Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false,Case__c = appreviewCase1.id);
            insert newcon;        
            List<Expense_Detail__c> insertExpDetails = new List<Expense_Detail__c>();
            Expense_Detail__c correctExpense = new Expense_Detail__c(recordTypeId = utilsRecTypeId,Case__c = appreviewCase1.Id, Amount_Due__c = 123,Verification_Status__c = 'Not Verified');
            Expense_Detail__c correctExpense2 = new Expense_Detail__c(recordTypeId = utilsRecTypeId,Case__c = appreviewCase2.Id, Amount_Due__c = 123,Verification_Status__c = 'Not Verified');
            insertExpDetails.add(correctExpense);
            insertExpDetails.add(correctExpense2);
            insert insertExpDetails;       
            
            Test.startTest();
            PageReference pageRef = Page.partialPayments;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('id',appreviewCase1.id);        
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(insertExpDetails);       
            partialPaymentsController objTest = new PartialPaymentsController(stdSetController);
            stdSetController.setSelected(insertExpDetails);
            objTest.genrateExpense();  
            Test.stopTest();
        }
    }
    
    // check case status
    @isTest
    static void caseStatustest(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
             //used getRecordTypeInfosByDeveloperName() - ReviewNow: Sunitha
            Id utilsRecTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Utility').getRecordTypeId();
            Case draftreviewCase = new Case(Status = 'Draft');
            insert draftreviewCase;
            Contact newcon = new Contact(FirstName='Tenant',LastName='Contact', Birthdate=Date.today().addYears(-15), Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false,Case__c = draftreviewCase.id);
            insert newcon;        
            List<Expense_Detail__c> insertExpDetails = new List<Expense_Detail__c>();
            Expense_Detail__c wrongExpense = new Expense_Detail__c(recordTypeId = utilsRecTypeId,Case__c = draftreviewCase.Id, Amount_Due__c = 123,Verification_Status__c = 'Not Verified');
            insertExpDetails.add(wrongExpense);
            insert insertExpDetails;       
            system.assert(draftreviewCase != NULL, 'draftreviewCase should not be null.');
            Test.startTest();
            PageReference pageRef = Page.partialPayments;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('id',draftreviewCase.id);       
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(insertExpDetails);       
            partialPaymentsController objTest = new PartialPaymentsController(stdSetController);
            stdSetController.setSelected(insertExpDetails);
            objTest.genrateExpense();  
            Test.stopTest();
        }
        
    }
     // check corrected status
    @isTest 
    static void correctStatusTest(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            //used getRecordTypeInfosByDeveloperName() - ReviewNow: Sunitha
            Id utilsRecTypeId = Schema.SObjectType.Expense_Detail__c.getRecordTypeInfosByDeveloperName().get('Utility').getRecordTypeId();
            Case draftreviewCase = new Case(Status = 'Funding Decision');
            insert draftreviewCase;
            Contact newcon = new Contact(FirstName='Tenant',LastName='Contact', Contact_Type__c = 'Household', Birthdate = System.today(),
            SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',
            Relationship__c = 'Spouse',Case__c = draftreviewCase.id);
            insert newcon;        
            List<Expense_Detail__c> insertExpDetails = new List<Expense_Detail__c>();
            Expense_Detail__c correctExpense = new Expense_Detail__c(recordTypeId = utilsRecTypeId,Case__c = draftreviewCase.Id, Amount_Due__c = 123,Verification_Status__c = 'Not Verified');
            insertExpDetails.add(correctExpense);
            insert insertExpDetails;       
             system.assert(draftreviewCase != NULL, 'draftreviewCase should not be null.');
            Test.startTest();
            PageReference pageRef = Page.partialPayments;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('id',draftreviewCase.id);       
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(insertExpDetails);       
            partialPaymentsController objTest = new PartialPaymentsController(stdSetController);
            stdSetController.setSelected(insertExpDetails);
            objTest.genrateExpense();  
            Test.stopTest();
        }
        
    }      
}