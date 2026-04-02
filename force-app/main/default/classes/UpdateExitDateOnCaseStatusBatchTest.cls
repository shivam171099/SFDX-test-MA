/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  UpdateExitDateOnCaseStatusBatchTest
* @DESCRIPTION  :  Update Shelter Exit Date on Case Status record
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  19/11/2025(DD/MM/YYYY)
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/

@isTest
public class UpdateExitDateOnCaseStatusBatchTest {
    //test setup method
     @testSetup
    static void setup() {
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' WITH SECURITY_ENFORCED LIMIT 1];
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
  
        
        //Create test Case
        Case testCase = new Case();
        testCase.status= 'Submitted';
        testCase.RecordTypeId=caseRecTypeFamShelter;
        testCase.LOS_Extension_Status__c = 'Hardship waiver approved';
        testCase.LOS_Cohort__c = Date.Today().addDays(-90);
        testCase.Hardship_Approval_Before_0410__c = false;
        testCase.Hardship_Waiver_Approval_Number__c = 1;
        insert testCase;

        //Create test Case Recs
        Case testCaseShelter = new Case();
        testCaseShelter.RecordTypeId=caseRecTypeFamShelter;  
        testCaseShelter.LOS_Cohort__c = Date.Today().addDays(-100);
        testCaseShelter.LOS_Extension_Status__c = 'Hardship waiver approved';
        testCaseShelter.Hardship_Approval_Before_0410__c = false;
        testCaseShelter.Hardship_Waiver_Approval_Number__c = 1;
        insert testCaseShelter;
        
         //Create test Case Recs
        Case testCaseShelter1 = new Case();
        testCaseShelter1.RecordTypeId=caseRecTypeFamShelter; 
        testCaseShelter1.LOS_Cohort__c = Date.Today().addDays(-120);
        testCaseShelter1.LOS_Extension_Status__c = 'Hardship waiver approved';
        testCaseShelter1.Hardship_Approval_Before_0410__c = true;
        testCaseShelter1.Hardship_Waiver_Approval_Number__c = 1;
        insert testCaseShelter1;
        
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE (Id = : testCase.Id OR Id =:testCaseShelter.Id OR Id =:testCaseShelter1.Id) WITH SECURITY_ENFORCED LIMIT 3];
        //Create Case Status Rec
        CaseStatus__c testCaseStatus = new CaseStatus__c();
        testCaseStatus.Field_1043__c = caseList[0].CaseNumber;
        insert testCaseStatus;
        
        CaseStatus__c testCaseStatusShelter = new CaseStatus__c();
        testCaseStatusShelter.Field_1043__c = caseList[1].CaseNumber;
        insert testCaseStatusShelter;
        
        CaseStatus__c testCaseStatusShelter1 = new CaseStatus__c();
        testCaseStatusShelter1.Field_1043__c = caseList[2].CaseNumber;
        insert testCaseStatusShelter1;

    }

    //test method for UpdateExitDateOnCaseStatusBatchDataFix
    @isTest
    static void testBatchExecution() {
        User testUser = [SELECT Id,UserRoleId,Email FROM User WHERE Email='standarduser@testorg.com' WITH SECURITY_ENFORCED LIMIT 1 ];
        System.runAs(testUser) {
            Test.startTest();
                UpdateExitDateOnCaseStatusBatchDataFix batch = new UpdateExitDateOnCaseStatusBatchDataFix();
                Database.executeBatch(batch);
            Test.stopTest();
            List<CaseStatus__c> caseStatusList = [SELECT Id,Field_1131__c,Field_1043__c FROM CaseStatus__c WHERE Field_0406__c <> NULL WITH SECURITY_ENFORCED LIMIT 1];
            System.assertEquals(0, caseStatusList.size());
            
        }

    }

}