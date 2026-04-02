@isTest
/*Class to test ContactTriggerHandler*/
public with sharing class ContactTriggerHandlerTest {

    @TestSetup
    /*setup method to validate ContactTriggerHandler*/
    static void makeData(){        
        List<Contact> lstContact = new List<Contact>();
        Contact varContact = new Contact();
        varContact.FirstName = 'firstName';
        varContact.LastName = 'lastname';
        varContact.SOA_Vendor_Code__c = '12345';
        varContact.Email = 'firstName@123.com';
        varContact.MailingState = 'MA';
        varContact.MailingCity = 'Boston';
        varContact.MailingCountry = 'US';
        varContact.MailingPostalCode = '20106';
        varContact.MailingStreet = '200 Berkeley street';
        varContact.Birthdate=Date.today().addYears(-5);
        varContact.Contact_Type__c = 'Household';
        varContact.SSN__c = '132465798';
        varContact.Contact_Gender__c = 'Man (Boy, if child)';
        varContact.Ethnicity__c = 'Hispanic/Latino';
        varContact.Relationship__c = 'Spouse';
        varContact.Race__c = 'White';
        varContact.Do_Not_Have_SSN__c = false;

        lstContact.add(varContact);

        Contact varContactDefaultState = new Contact();
        varContactDefaultState.FirstName = 'firstNameDefaultState';
        varContactDefaultState.LastName = 'lastname';
        varContactDefaultState.SOA_Vendor_Code__c = '12345';
        varContactDefaultState.Email = 'firstName@123.com';
        varContactDefaultState.MailingState = null;
        varContactDefaultState.MailingCity = 'Boston';
        varContactDefaultState.MailingCountry = 'US';
        varContactDefaultState.MailingPostalCode = '20106';
        varContactDefaultState.MailingStreet = '200 Berkeley street';
        varContactDefaultState.Contact_Type__c = 'Household';
        varContactDefaultState.Birthdate=Date.today().addYears(-5);
        varContactDefaultState.Contact_Type__c = 'Household';
        varContactDefaultState.SSN__c = '132465798';
        varContactDefaultState.Contact_Gender__c = 'Man (Boy, if child)';
        varContactDefaultState.Ethnicity__c = 'Hispanic/Latino';
        varContactDefaultState.Relationship__c = 'Spouse';
        varContactDefaultState.Race__c = 'White';
        varContactDefaultState.Do_Not_Have_SSN__c = false;

        lstContact.add(varContactDefaultState);

        insert lstContact;
    }

    @isTest
    /*method to test populateOtherAddress*/
    public static void populateOtherAddressTest(){
        Contact varContact = [SELECT Id FROM Contact WHERE FirstName = 'firstName' LIMIT 1];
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
        Test.startTest();
            varContact.FirstName = 'firstName2';
            update varContact;
        Test.stopTest();

        Contact varContactToCheck = [SELECT Id,OtherState,OtherCity,OtherCountry,OtherPostalCode,OtherStreet FROM Contact WHERE LastName = 'lastname' LIMIT 1];
        Assert.areNotEqual(varContactToCheck.OtherState, null, 'OtherState changed.');
        Assert.areNotEqual(varContactToCheck.OtherCity, null, 'OtherCity changed.');
        Assert.areNotEqual(varContactToCheck.OtherCountry, null, 'OtherCountry changed.');
        Assert.areNotEqual(varContactToCheck.OtherPostalCode, null, 'OtherPostalCode changed.');
        Assert.areNotEqual(varContactToCheck.OtherStreet, null, 'OtherStreet changed.');
        }
    }
}