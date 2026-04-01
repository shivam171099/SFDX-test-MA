@isTest
public with sharing class EA_CreatePersonAcctBatchTest {
    
    @TestSetup
    static void makeData(){
        
        List<Contact> lstContact = new List<Contact>();

        Contact varContact = new Contact(FirstName = 'first', Lastname = 'last', Contact_Duplicate_Type__c = Label.MatchMaster, Contact_Match_Type__c = Label.MatchExact);
        insert varContact;
        
        Contact varContact2 = new Contact(FirstName = 'first2', Lastname = 'last2', Contact_Duplicate_Type__c = Label.MatchDuplicate, Contact_Match_Type__c = Label.MatchExact, Master_Contact__c = varContact.Id);
        insert varContact2;

        //lstContact.add(varContact);
        //lstContact.add(varContact2);
        //insert lstContact;

    }

    @isTest
    public static void callBatchTest(){

        Test.startTest();
            Id batchJobId = Database.executeBatch(new EA_CreatePersonAcctBatch(), 200);
        Test.stopTest();
        
        Contact varContact = [SELECT Id, Person_Account__c FROM Contact LIMIT 1];
        Account newPersonAccount = [SELECT Id, Master_Contact__pc FROM Account LIMIT 1];

        Assert.areEqual(varContact.Person_Account__c, newPersonAccount.Id, 'Contact update correct');
        Assert.areEqual(newPersonAccount.Master_Contact__pc, varContact.Id, 'Person Account insert correct');
    }
}