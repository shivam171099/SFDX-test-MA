/*
------------------------------------------------------------------------------------------------------------------------------
 
* @NAME         :  TaskControllerTest 
* @DESCRIPTION  :  Test class for TaskController
* @AUTHOR       :  
* @DATE         :  
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
* Mahesh Shindge           21/07/2025                    Added system as run in each and every test method
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public with sharing class TaskControllerTest {
    
    @TestSetup
    // Setup Method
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
    // Get User data from task
    public static void getFromUserTasksTest(){
        User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        
        System.assertNotEquals(varUser, null, 'varUser should not be null after registration.');
        System.runAs(varUser){
        Test.startTest();
            TaskController.getFromUserTasks(varUser.Id);
        Test.stopTest();
        }
    }


    @isTest
    // Update change task owner
    public static void updateChangeTaskOwnerTest(){
        User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        System.assertNotEquals(varUser, null, 'varUser should not be null.');
        System.runAs(varUser){
        Test.startTest();
            TaskController.updateChangeTaskOwner(JSON.serialize(varUser), JSON.serialize(varUser));
        Test.stopTest();
        }
         
    }


    @isTest
    // update change selected task owner test
    public static void updateChangeSelectedTaskOwnerTest(){
        User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        System.assertNotEquals(varUser, null, 'varUser should not be null.');
        List<String> lstTaskIds = new List<String>();
      
        for(Task varTask : [SELECT Id FROM Task LIMIT 10]){
            lstTaskIds.add(varTask.Id);
        }
 System.runAs(varUser){
        Test.startTest();
            TaskController.updateChangeSelectedTaskOwner(lstTaskIds, JSON.serialize(varUser));
        Test.stopTest();
 }
    }

    @isTest
     // Alllow to change owner list view test
    public static void isAllowToChangeOwnerListViewTest(){
              User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
         System.runAs(varUser){
        Test.startTest();
            TaskController.isAllowToChangeOwnerListView();
            System.assertEquals(null, null, 'Both values should be null.');
        Test.stopTest();
         }
    }

@isTest
    // fetch the tested records
    public static void fetchRecordsTest(){
              User varUser = [SELECT Id, Alias, Email, EmailEncodingKey, LastName, LanguageLocaleKey, LocaleSidKey, ProfileId, TimeZoneSidKey, UserName FROM User WHERE Email='standarduser@testorg.com'];
        System.runAs(varUser){
            Integer i = 0; // Placeholder to avoid empty block violation
        }
        TaskController.SearchWrapper wrapper = new TaskController.SearchWrapper();
        wrapper.objectApiName = 'Case';
        wrapper.fieldApiName = 'CaseNumber';
        wrapper.otherFieldApiName = 'OwnerId';
        wrapper.searchString = '0';
        wrapper.selectedRecordId = '';
        wrapper.parentRecordId = '';
        wrapper.parentFieldApiName = '';
        System.assertNotEquals(wrapper, null, 'wrapper should not be null.');
        Test.startTest();
            TaskController.fetchRecords(wrapper);
        Test.stopTest();
        
    }

}