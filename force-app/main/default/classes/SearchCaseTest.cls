@isTest
/*Class to test SearchCase */
private class SearchCaseTest {
    
    //test Setup method : Added as part of review now fix
    @testSetup static void setupTestData(){
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        System.RunAs(testUser){
             CaseStatus__c cs = DataFactoryTest.createCaseStatus();
             CaseStatus__c cs1 = DataFactoryTest.createCaseStatus1();
        }
    }
    
    @isTest
    /*Method to test createCaseStatus*/
    static void testcaseSearchGuest() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        	SearchCase.caseSearchGuest('00001234','Test','success');
        }
     }
    
     @isTest
    /*Method to test caseSearchGuest scenario 1*/
    static void testcaseSearchGuest1() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        	SearchCase.caseSearchGuest('00001235','Test123','success');
    	}
    }
    
    @isTest
    /*Method to test caseSearchGuest scenario 2*/
    static void testcaseSearchGuest2() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        	SearchCase.caseSearchGuest('000005239','Test0523','success');
    	}
    }
}