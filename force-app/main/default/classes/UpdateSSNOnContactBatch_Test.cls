/*
------------------------------------------------
* @NAME             :   UpdateSSNOnContactBatch_Test 
* @DESCRIPTION      :   Test class for UpdateSSNOnContactBatch
* @AUTHOR           :   
* @DATE             :   
* - - - - - - - - - - ---------------------------
*/
@IsTest
private class UpdateSSNOnContactBatch_Test {
    /**
     * @description Test setup method that creates a System Administrator test user 
     * with Admin role for running test methods in proper user context
     */
    // Updated as part of Review Now rule: ApexDoc comments should be present at Class and method level
    @testSetup
    static void setupTestData() {  
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
    }
    /**
     * @description Tests the UpdateSSNOnContactBatch_DataFix batch execution by creating 
     * test contacts with EA_SSN__c values and verifying that SSN__c field is updated to match EA_SSN__c
     */
    // Updated as part of Review Now rule: ApexDoc comments should be present at Class and method level
    @IsTest static void testBatchExecution() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(adminUser) 
        {
            // Create test contacts
            List<Contact> contacts = new List<Contact>();
            for (Integer i = 0; i < 10; i++) {
                contacts.add(new Contact(
                    LastName = 'Test' + i,
                    EA_SSN__c = 'SSN' + i,
                    SSN__c = ''
                ));
            }
            insert contacts;
            
            // Run the batch
            Test.startTest();
            UpdateSSNOnContactBatch_DataFix batch = new UpdateSSNOnContactBatch_DataFix();
            Database.executeBatch(batch, 200);
            Test.stopTest();
            
            // Verify the contacts are updated
            List<Contact> updatedContacts = [SELECT Id, EA_SSN__c, SSN__c FROM Contact WHERE Id IN :contacts];
            for (Contact con : updatedContacts) {
                System.assertEquals(con.EA_SSN__c, con.SSN__c, 'SSN__c should match EA_SSN__c');
            }
        }
    }
}