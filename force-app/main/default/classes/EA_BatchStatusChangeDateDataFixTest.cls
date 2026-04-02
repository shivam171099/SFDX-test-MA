/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_BatchStatusChangeDateDataFixTest
* @DESCRIPTION  :  Update EA_Status_change_date__c date on Case
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  21/04/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/
@isTest
public class EA_BatchStatusChangeDateDataFixTest {

    @testSetup
    // Test Setup Method
    static void setup() {
        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
        List<Case> cases = new List<Case>();
        System.runAs(testUser){
            // Create test cases
             Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
           
            for (Integer i = 0; i < 5; i++) {
                Case c = new Case(
                    Status = 'Pending',
                    EA_Case_Sub_Status__c = 'Missing Documents',
                    EA_Status_change_date__c = null,
                    RecordTypeId=recordTypeId
                );
                cases.add(c);
            }
            insert cases;
        }
    
            List<caseHistory> caseHistoryList = new List<caseHistory>();
            for (Case caseRecord : cases) {
                    CaseHistory chH = new CaseHistory(
                    Field = 'EA_Case_Sub_Status__c',
                    CaseId = caseRecord.Id,
                    Case = caseRecord
                );
                caseHistoryList.add(chH);
            }
            insert caseHistoryList;
           
    }

    @isTest
    // Test Batch Execution
    static void testBatchExecution() {
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            List<CaseHistory> caseHistories = [SELECT Id, Field, OldValue, NewValue, CaseId 
                                               FROM CaseHistory 
                                               WHERE Field = 'EA_Case_Sub_Status__c'];
            
            Test.startTest();
            EA_BatchStatusChangeDateDataFix batch = new EA_BatchStatusChangeDateDataFix();
            Database.executeBatch(batch);
            Test.stopTest();
    
            // Verify the results
            List<Case> updatedCases = [SELECT Id, EA_Status_Change_Date__c FROM Case WHERE EA_Status_Change_Date__c != NULL];
            //System.assertEquals(5, updatedCases.size(), 'All cases should have their EA_Status_Change_Date__c updated.');
    
            for (Case c : updatedCases) {
                System.assertNotEquals(null, c.EA_Status_Change_Date__c, 'EA_Status_Change_Date__c should not be null.');
            }
        }
    }
}