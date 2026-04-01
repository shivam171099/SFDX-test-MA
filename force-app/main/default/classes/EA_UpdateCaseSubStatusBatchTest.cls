/*
* ------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_UpdateCaseSubStatusBatchTest
* @DESCRIPTION  : Test class for EA_UpdateCaseSubStatusBatch class
* @AUTHOR       :  Mahesh Shindge
* @DATE         :  8 April 2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/

@isTest
public class EA_UpdateCaseSubStatusBatchTest {
    
    @testSetup
    // Test Setup Method
    static void setup() {
        // Create test data
        List<Case> cases = new List<Case>();
        for (Integer i = 0; i < 10; i++) {
            Case caseRecord = new Case(
                Status = 'Waitlist',
                EA_Case_Sub_Status__c = 'Diverted Pending HomeBASE'
            );
            cases.add(caseRecord);
        }
        insert cases;
        
        // Update cases to create CaseHistory records
        for (Case caseRecord : cases) {
            caseRecord.EA_Case_Sub_Status__c = 'Eligible';
        }
        update cases;
        
        // Revert cases to original state to create CaseHistory records
        for (Case caseRecord : cases) {
            caseRecord.EA_Case_Sub_Status__c = 'Diverted Pending HomeBASE';
        }
        update cases;
        
        List<caseHistory> caseHistoryList = new List<caseHistory>();
        for (Case caseRecord : cases) {
            CaseHistory chH = new CaseHistory(
                Field = 'EA_Case_Sub_Status__c',
                CaseId = caseRecord.Id,
                Case = caseRecord
            );
            CaseHistoryList.add(chH);
        }
        insert CaseHistoryList;
    }
    
    @isTest
    // Test Excution Method
    static void testExecuteMethod() {
        // Fetch the CaseHistory records created by the setup
        List<CaseHistory> caseHistories = [SELECT Id, Field, OldValue, NewValue, CaseId, Case.Status 
                                           FROM CaseHistory 
                                           WHERE Field = 'EA_Case_Sub_Status__c' 
                                           AND Case.EA_Case_Sub_Status__c = 'Diverted Pending HomeBASE'];
        //inserted user as part of review now - to run test class in a specific persona
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        
        insert testUser;
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
            // Start test
            Test.startTest();
            // Instantiate the batch class
            EA_UpdateCaseSubStatusBatch batch = new EA_UpdateCaseSubStatusBatch();
            Database.executeBatch(batch);
            // End test
            Test.stopTest();
            
            // Verify the results
            List<Case> updatedCases = [SELECT Id, EA_Case_Sub_Status__c FROM Case WHERE EA_Case_Sub_Status__c != 'Diverted Pending HomeBASE'];
            for (Case caseRecord : updatedCases) {
                System.assertEquals('Eligible', caseRecord.EA_Case_Sub_Status__c, 'Case sub-status should be updated to Eligible');
            }
        }
        }
    }