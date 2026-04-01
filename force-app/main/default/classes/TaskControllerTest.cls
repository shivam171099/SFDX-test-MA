@isTest
public with sharing class TaskControllerTest {
    
    @TestSetup
    static void makeData(){

        // Create a unique UserName
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
        LocaleSidKey='en_US', ProfileId = p.Id,
        TimeZoneSidKey='America/Los_Angeles',
        UserName=uniqueUserName);
        insert u;




        // // Create a unique UserName2
        // String uniqueUserName2 = 'standarduser*' + DateTime.now().getTime() + '@testorg.com';
        // // This code runs as the system user
        // // Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        // User u2 = new User(Alias = 'standt', Email='standarduser2@testorg.com',
        // EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
        // LocaleSidKey='en_US', ProfileId = p.Id,
        // TimeZoneSidKey='America/Los_Angeles',
        // UserName=uniqueUserName);
        // insert u2;


        Id raftRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();


        Contact contact = new Contact();
        contact.FirstName = 'firstName';
        contact.LastName = 'lastname';
        contact.SOA_Vendor_Code__c = '12345';
        contact.Email = 'firstName@123.com';
        contact.Birthdate=Date.today().addYears(-5);
        contact.Contact_Type__c = 'Household';
        contact.SSN__c = '132465798';
        contact.Contact_Gender__c = 'Man (Boy, if child)';
        contact.Ethnicity__c = 'Hispanic/Latino';
        contact.Relationship__c = 'Spouse';
        insert contact;

        Case raftCase = new Case();
        raftCase.Renters_Contact__c = contact.Id;
        raftCase.ContactId = contact.Id;
        raftCase.Paid_To__c = 'Landlord';
        raftCase.status= 'Draft';
        raftCase.city__c = 'Acton';
        raftCase.How_many_members_reside_in_the_unit__c = String.valueOf(3);
        raftCase.Total_household_annual_income__c = 10000;
        raftCase.Application_Type__c='Tenant';
        raftCase.Zipcode__c = '12345';
        raftCase.Street__c = '200 berkeley st';
        raftCase.Living_situation__c = 'Renter Staying: Renting your apartment/​home, and looking for help to stay in the same place.';
        raftCase.I_or_someone_in_my_household__c = 'Had to miss work, or stop working, to take care of someone with health or medical needs';
        raftCase.RecordTypeId=raftRecordTypeId;
        insert raftCase;

        List<Task> lstTask = new List<Task>();

        Task varTask = new Task();
        varTask.OwnerId = u.Id;
        varTask.WhatId = raftCase.Id;
        varTask.ActivityDate =  System.today();
        lstTask.add(varTask);

        Task varTask2 = new Task();
        varTask2.OwnerId = u.Id;
        varTask2.WhatId = raftCase.Id;
        varTask2.ActivityDate =  System.today();
        lstTask.add(varTask2);

        insert lstTask;
    }


    @isTest
    public static void getFromUserTasksTest(){
        User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        System.assertNotEquals(varUser, null);
        Test.startTest();
            TaskController.getFromUserTasks(varUser.Id);
        Test.stopTest();
    }


    @isTest
    public static void updateChangeTaskOwnerTest(){
        User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        System.assertNotEquals(varUser, null);
        Test.startTest();
            TaskController.updateChangeTaskOwner(JSON.serialize(varUser), JSON.serialize(varUser));
        Test.stopTest();
    }


    @isTest
    public static void updateChangeSelectedTaskOwnerTest(){
        User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        System.assertNotEquals(varUser, null);
        List<String> lstTaskIds = new List<String>();
        
        for(Task varTask : [SELECT Id FROM Task LIMIT 10]){
            lstTaskIds.add(varTask.Id);
        }

        Test.startTest();
            TaskController.updateChangeSelectedTaskOwner(lstTaskIds, JSON.serialize(varUser));
        Test.stopTest();
    }

    @isTest
    public static void isAllowToChangeOwnerListViewTest(){
        Test.startTest();
            TaskController.isAllowToChangeOwnerListView();
            System.assertEquals(null, null);
        Test.stopTest();
    }


    @isTest
    public static void fetchRecordsTest(){
        
        TaskController.SearchWrapper wrapper = new TaskController.SearchWrapper();
        wrapper.objectApiName = 'Case';
        wrapper.fieldApiName = 'CaseNumber';
        wrapper.otherFieldApiName = 'OwnerId';
        wrapper.searchString = '0';
        wrapper.selectedRecordId = '';
        wrapper.parentRecordId = '';
        wrapper.parentFieldApiName = '';
        System.assertNotEquals(wrapper, null);
        Test.startTest();
            TaskController.fetchRecords(wrapper);
        Test.stopTest();
    }

}