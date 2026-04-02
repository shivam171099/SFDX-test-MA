/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  UpdateRTNameOnCaseStatusBatchDataFixTest
* @DESCRIPTION  :  Update Record Type Name on Case Status record
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  01/08/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

@isTest
public class UpdateRTNameOnCaseStatusBatchDataFixTest {
    //test setup method
     @testSetup
    static void setup() {
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator'WITH SECURITY_ENFORCED LIMIT 1];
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

        Id caseRecTypeFamShelter = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
        Id caseRecTypeRaft = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('RAFT_Application').getRecordTypeId();
        Id caseRecTypeHomeBase = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('HomeBASE_Application').getRecordTypeId();
        
        //Create test Case
        Case testCase = new Case();
        testCase.status= 'Submitted';
        testCase.RecordTypeId=caseRecTypeFamShelter;
        insert testCase;

        //Create test Case Recs
        Case testCaseRaft = new Case();
        testCaseRaft.RecordTypeId=caseRecTypeRaft;  
        insert testCaseRaft;
        
         //Create test Case Recs
        Case testCaseHomeBase = new Case();
        testCaseHomeBase.RecordTypeId=caseRecTypeHomeBase;  
        insert testCaseHomeBase;
        
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE (Id = : testCase.Id OR Id =:testCaseRaft.Id OR Id =:testCaseHomeBase.Id) WITH SECURITY_ENFORCED LIMIT 3];
        //Create Case Status Rec
        CaseStatus__c testCaseStatus = new CaseStatus__c();
        testCaseStatus.Field_1043__c = caseList[0].CaseNumber;
        insert testCaseStatus;
        
        CaseStatus__c testCaseStatusRaft = new CaseStatus__c();
        testCaseStatusRaft.Field_1043__c = caseList[1].CaseNumber;
        insert testCaseStatusRaft;
        
        CaseStatus__c testCaseStatusHomeBase = new CaseStatus__c();
        testCaseStatusHomeBase.Field_1043__c = caseList[2].CaseNumber;
        insert testCaseStatusHomeBase;

    }

    //test method for UpdateRTNameOnCaseStatusBatchDataFix
    @isTest
    static void testBatchExecution() {
        User testUser = [SELECT Id,UserRoleId,Email FROM User WHERE Email='standarduser@testorg.com' WITH SECURITY_ENFORCED LIMIT 1 ];
        System.runAs(testUser) {
            Test.startTest();
                UpdateRTNameOnCaseStatusBatchDataFix batch = new UpdateRTNameOnCaseStatusBatchDataFix();
                Database.executeBatch(batch);
            Test.stopTest();
            List<CaseStatus__c> caseStatusList = [SELECT Id,Field_1131__c,Field_1043__c FROM CaseStatus__c WHERE Field_1131__c <> NULL WITH SECURITY_ENFORCED LIMIT 3];
            System.assertEquals(3, caseStatusList.size());
            
        }

    }

}