/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_UpdateSignatureDateBatchTest
* @DESCRIPTION  :  Test Class for EA_UpdateSignatureDateBatch
* @AUTHOR       :  Mahesh Shindge
* @DATE         :  01/20/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
@isTest
public class EA_UpdateSignatureDateBatchTest {
    /*SetUp method to validate EA_UpdateAppealReceivedDate*/
    @testSetup
    static void setup() {
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        System.runAs(testUser) {
             Id caseRecTypeId1 = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            Case newCase = new Case();
            newCase.Languages__c = 'ht';
            newCase.RecordTypeId=caseRecTypeId1;
            insert newCase;
            RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'EA_Appeal' AND SObjectType = 'Case' LIMIT 1];
            List<Case> caseList = new List<Case>();
            for(Integer i=0;i<3;i++){
                caseList.add(new Case(RecordTypeId=rt.Id,Status='Submitted',parentid =newCase.id,EA_Whatareyouappealing__c  = 'Reasonable Accommodation Appeal'));
            }
            insert caseList;
            for(Case c: caseList){
                c.Status = 'Submitted'; 
            }
            update caseList;
        }
    }
    @isTest
    // test batch class
    static void testBatch() {
        Exception unexpectedException; 
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            Test.startTest();
            try{
                EA_UpdateSignatureDateBatch batch = new EA_UpdateSignatureDateBatch();
                Database.executeBatch(batch);
            }catch(Exception e){
                unexpectedException = e;
            }
            Test.stopTest();
        }
        Assert.areEqual(null, unexpectedException);
    }
}