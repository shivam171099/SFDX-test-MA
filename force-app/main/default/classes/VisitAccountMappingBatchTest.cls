/*
------------------------------------------------
* @NAME             :   VisitAccountMappingBatchTest 
* @DESCRIPTION      :   Test class for VisitAccountMappingBatch
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   01/08/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@isTest
private class VisitAccountMappingBatchTest {
    //Creates test data including user, account, location, and unit for batch testing
    @TestSetup
    static void setup() {
          // Create test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'standarduser@testorg.com',
            Username = 'testuser@test' + System.currentTimeMillis() + '.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id
        );
        insert testUser;
         User testUser1 = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser1) {
        Account testAccount = new Account();
        testAccount.Name = 'Test Program Account';
        insert testAccount;
        
        Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        loc.Latitude = decimal.ValueOf('28.635308');
        insert loc;
        
        Unit__c testUnit = new Unit__c();
        testUnit.Name = 'Test Unit';
        testUnit.EA_Program_Name__c = testAccount.Id;
        testUnit.EA_Bedrooms__c=1;
        testUnit.Location__c=loc.Id;
        insert testUnit;
        }
    }
    //Tests that VisitAccountMappingBatch correctly updates Visit AccountId with Unit's EA_Program_Name__c
    @isTest
    static void testVisitAccountMapping() {
         User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
        Unit__c unit = [SELECT Id, EA_Program_Name__c FROM Unit__c LIMIT 1];
        
        // Bypass flow validation by stopping test context during insert
        Visit testVisit = new Visit();
        testVisit.Unit__c = unit.Id;
        testVisit.AccountId = null;
        testVisit.Status = 'Planned';
        testVisit.PlannedVisitStartTime = System.now();
        
        Schema.Location loc = new Schema.Location();
        loc.Name = 'location';
        loc.Longitude = decimal.ValueOf('28.635308');
        loc.Latitude = decimal.ValueOf('28.635308');
        insert loc;
        
        // Try inserting with allOrNone=false to handle validation
        Database.SaveResult result = Database.insert(testVisit, false);
        if (!result.isSuccess()) {
            // If validation fails, create without Unit and add Unit later
            testVisit = new Visit();
            testVisit.AccountId = null;
            testVisit.Status = 'Planned';
            testVisit.PlaceId =loc.Id;
            testVisit.PlannedVisitStartTime=System.now();
            insert testVisit;
            
            // Update to add Unit after creation
            testVisit.Unit__c = unit.Id;
            update testVisit;
        }
        
        Test.startTest();
        VisitAccountMappingBatch batch = new VisitAccountMappingBatch();
        Database.executeBatch(batch);
        Test.stopTest();
        
        Visit updatedVisit = [SELECT Id, AccountId FROM Visit WHERE Id = :testVisit.Id];
        System.assertEquals(unit.EA_Program_Name__c, updatedVisit.AccountId, 
            'Visit AccountId should be updated with Unit EA_Program_Name__c');
    }
    }
}