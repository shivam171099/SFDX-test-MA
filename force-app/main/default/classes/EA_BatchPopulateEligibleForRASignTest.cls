/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchPopulateEligibleForRASignTest 
* @DESCRIPTION  :  This class updates EA_Eligible_For_RA_Sign__c to true if any household member has reasonable accommodation request.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/24/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Ashwini                    14/07/2025                   Used lower camel case naming convention as part of Review Now changes
--------------
/* This class updates EA_Eligible_For_RA_Sign__c to true if any household member has reasonable accommodation request.     
*/
@isTest
public class EA_BatchPopulateEligibleForRASignTest {
    
    @testSetup
    // Setup Method
    static void setup() {
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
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
        
        String firstName = 'Test';
        String lastName = 'Test';
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
        
        //Create test account
        Account account = new Account();
        account.Name = 'Utility'; 
        account.RecordTypeId=recordTypeId;
        insert account;    

        //Create test contact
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
        contact.Is_HOH__c = false;
        insert contact;
           
        //Create test contact
        Contact newContact1 = new Contact();
        newContact1.FirstName = firstName;
        newContact1.LastName = lastName;
        newContact1.SOA_Vendor_Code__c = '12345';
        newContact1.Birthdate=Date.today().addYears(-5);
        newContact1.Contact_Type__c = 'Household';
        newContact1.SSN__c = '132465798';
        newContact1.Contact_Gender__c = 'Man (Boy, if child)';
        newContact1.Ethnicity__c = 'Hispanic/Latino';
        newContact1.Relationship__c = 'Spouse';
        newContact1.Is_HOH__c = true;
         
        insert newContact1;
       
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
        
         //Create test Case
        Case cs2 = new Case();
        cs2.Renters_Contact__c = contact.Id;
        cs2.status= 'Termination Issued';
        cs2.EA_ReasonforTermination__c='Other reason and policy citation:';
        cs2.RecordTypeId=caseTypeId;
        insert cs2;
           
         //Create test Case Recs
        Case cs4 = new Case();
        cs4.Renters_Contact__c = newContact1.Id;
        cs4.status= 'Family Placed';
        cs4.EA_Case_Sub_Status__c = 'Presumptive';
        cs4.RecordTypeId=caseTypeId;  
        insert cs4;
        
        //Create test contact
        Contact newContact2 = new Contact();
        newContact2.FirstName = firstName;
        newContact2.LastName = lastName;
        newContact2.SOA_Vendor_Code__c = '12345';
        newContact2.Birthdate=Date.today().addYears(-5);
        newContact2.Contact_Type__c = 'Household';
        newContact2.SSN__c = '132465798';
        newContact2.Contact_Gender__c = 'Man (Boy, if child)';
        newContact2.Ethnicity__c = 'Hispanic/Latino';
        newContact2.Relationship__c = 'Spouse';
        newContact2.Is_HOH__c = false;
        newContact2.Case__c = cs4.Id;
         
        insert newContact2;
        
        //Create test contact
        Contact newContact3 = new Contact();
        newContact3.FirstName = firstName;
        newContact3.LastName = lastName;
        newContact3.SOA_Vendor_Code__c = '12345';
        newContact3.Birthdate=Date.today().addYears(-5);
        newContact3.Contact_Type__c = 'Household';
        newContact3.SSN__c = '132465798';
        newContact3.Contact_Gender__c = 'Man (Boy, if child)';
        newContact3.Ethnicity__c = 'Hispanic/Latino';
        newContact3.Relationship__c = 'Spouse';
        newContact3.Is_HOH__c = true;
         
        insert newContact3;
        
         //Create test Case Recs
        Case cs3 = new Case();
        cs3.Renters_Contact__c = newContact1.Id;
        cs3.status= 'Family Placed';
        cs3.EA_Case_Sub_Status__c = 'Presumptive';
        cs3.RecordTypeId=caseTypeId;  
        insert cs3;
        
        // Create test data for EA_Case_Contact_Junction__c
        List<EA_Case_Contact_Junction__c> caseConJunctions = new List<EA_Case_Contact_Junction__c>();
            EA_Case_Contact_Junction__c caseConJunction = new EA_Case_Contact_Junction__c(
                EA_Contact__c = newContact1.id,
                EA_Case__c = cs4.id, 
                EA_Eligible_For_RA_Sign__c = false
            );
        insert caseConJunction;
        
       List<EA_Case_Contact_Junction__c> caseConJunctions1 = new List<EA_Case_Contact_Junction__c>();
       EA_Case_Contact_Junction__c caseConJunction1 = new EA_Case_Contact_Junction__c(
                EA_Contact__c = contact.id, 
                EA_Case__c = cs2.id,
                EA_Eligible_For_RA_Sign__c = false
            );
        insert caseConJunction1;
        
       List<EA_Case_Contact_Junction__c> caseConJunctions2 = new List<EA_Case_Contact_Junction__c>();
       EA_Case_Contact_Junction__c caseConJunction2 = new EA_Case_Contact_Junction__c(
                EA_Contact__c = newContact3.id,
                EA_Case__c = cs3.id,
                EA_Eligible_For_RA_Sign__c = false
            );
        insert caseConJunction2;

        
        // Create test data for PersonDisability__c
            PersonDisability__c personDisability1 = new PersonDisability__c(
                HouseholdMember__c = contact.id,
                Case__c = cs2.id
            );
        insert personDisability1;
        
        // Create test data for PersonDisability__c

            PersonDisability__c personDisability2 = new PersonDisability__c(
                HouseholdMember__c = newContact2.id,
                Case__c = cs4.id
            );
        insert personDisability2;
        
         // Create test data for PersonDisability__c
            PersonDisability__c personDisability3 = new PersonDisability__c(
                HouseholdMember__c = newContact3.id,
                Case__c = cs3.id
            );
        insert personDisability3;
    }
    
    @isTest
    // Run Test Batch
    static void testBatch() {
        	user usr = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(usr) {
        // Start the test
        Test.startTest();
        // Execute the batch
        EA_BatchPopulateEligibleForRASign batch = new EA_BatchPopulateEligibleForRASign();
        Database.executeBatch(batch);
        // End the test
        Test.stopTest();
        
        // Verify the results
        List<EA_Case_Contact_Junction__c> updatedJunctions = [SELECT Id, EA_Eligible_For_RA_Sign__c FROM EA_Case_Contact_Junction__c WHERE EA_Eligible_For_RA_Sign__c = true];
        System.assert(updatedJunctions.size() > 0, 'Some junction records should be updated');
        
        for (EA_Case_Contact_Junction__c junction : updatedJunctions) {
            System.assertEquals(true, junction.EA_Eligible_For_RA_Sign__c, 'The EA_Eligible_For_RA_Sign__c field should be true');
        }
        }
    }
}