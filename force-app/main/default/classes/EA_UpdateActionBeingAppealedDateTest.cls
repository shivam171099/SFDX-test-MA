/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_UpdateActionBeingAppealedDateTest
* @DESCRIPTION  :  Update EA_Appeal_Action_Being_Appealed_Date__c date on Shelter Cases
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  16/05/2025
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
**/
@isTest
public class EA_UpdateActionBeingAppealedDateTest {
    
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
        
        System.runAs(testUser) {
            // Create test data for Case records
            List<Case> cases = new List<Case>();
            
            cases.add(new Case(
                Status = 'Application Denied',
                EA_Case_Sub_Status__c = null,
                EA_Appeal_Action_Being_Appealed_Date__c = null,
                RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId()
            ));
            
            cases.add(new Case(
                Status = 'Family Placed',
                EA_Case_Sub_Status__c = 'Denied',
                EA_Appeal_Action_Being_Appealed_Date__c = null,
                RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId()
            ));
            
            insert cases;
        }
    }
    
    @isTest
    // Batch Excution Method
    static void testBatchExecution() {
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Start the test
            Test.startTest();
            
            // Instantiate the batch class
            EA_UpdateActionBeingAppealedDateBatch batch = new EA_UpdateActionBeingAppealedDateBatch();
            
            // Execute the batch
            Database.executeBatch(batch);
            
            // End the test
            Test.stopTest();
            // Verify the results
            List<Case> updatedCases = [SELECT Id, EA_Appeal_Action_Being_Appealed_Date__c FROM Case WHERE EA_Appeal_Action_Being_Appealed_Date__c != null];
            
            System.assertEquals(2, updatedCases.size(), 'Two cases should have been updated.');
            
            for (Case c : updatedCases) {
                System.assertNotEquals(null, c.EA_Appeal_Action_Being_Appealed_Date__c, 'EA_Appeal_Action_Being_Appealed_Date__c should not be null.');
            }
        }
    }
    
}