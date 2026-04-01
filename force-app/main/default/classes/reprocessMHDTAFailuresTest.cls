@isTest
public class reprocessMHDTAFailuresTest {
    
    static testMethod void testMethod1()
    {
        List<Contact> conList = new List<Contact>();
        List<Case> caseList = new List<Case>();
        
        Contact con1 = new Contact(FirstName='Cristian',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.newInstance(2015, 06, 14),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
        insert con1;
        
        // create a  record to attach it to a ContentVersion record
        Case cs1 = new Case();   
        cs1.Renters_Contact__c = con1.Id;
        cs1.Origin = 'Web';
        cs1.Paid_To__c = 'Landlord';
        cs1.status= 'Draft';
        cs1.city__c = 'Acton';
        caseList.add(cs1);        
        
        
        // create a  record to attach it to a ContentVersion record
        Case cs2 = new Case();   
        cs2.Renters_Contact__c = con1.Id;
        cs2.Origin = 'Web';
        cs2.Paid_To__c = 'Landlord';
        cs2.status= 'Draft';
        cs2.city__c = 'Acton';
        caseList.add(cs2);
        
        // create a  record to attach it to a ContentVersion record
        Case cs3 = new Case();   
        cs3.Renters_Contact__c = con1.Id;
        cs3.Origin = 'Web';
        cs3.Paid_To__c = 'Landlord';
        cs3.status= 'Draft';
        cs3.city__c = 'Acton';
        caseList.add(cs3);
        
        insert(caseList);
        
        Contact con2 = new Contact(Case__c = cs2.Id,Relationship__c ='Spouse', FirstName='Cristian2',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.today().addYears(-15),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',Race__c = 'White',Do_Not_Have_SSN__c = false);        
        Contact con3 = new Contact(Case__c = cs3.Id,FirstName='Cristian3',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.today().addYears(-15),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
        Contact con4 = new Contact(Case__c = cs3.Id,Relationship__c ='Spouse',FirstName='Cristian4',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.today().addYears(-15),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',Race__c = 'White',Do_Not_Have_SSN__c = false);
        
        conList.add(con2);
        conList.add(con3);
        conList.add(con4);
        insert conList;
        
        Test.startTest();
        reprocessMHDTAFailures obj = new reprocessMHDTAFailures('Renters_Contact__c != null');
        DataBase.executeBatch(obj);        
        Test.stopTest();
    }
}