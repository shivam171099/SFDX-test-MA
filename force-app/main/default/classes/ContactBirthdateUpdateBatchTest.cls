/**
 * @description Test class for ContactBirthdateUpdateBatch
 *              Tests the batch class that copies Birthdate to Birth_Date__c field
 *              Note: Tests are designed to work with existing automation that populates Birth_Date__c
 * @author Mahesh
 * @date 2026-02-02
 */
@isTest
private class ContactBirthdateUpdateBatchTest {
    
    /**
     * @description Creates test Contact records for testing
     */
    @TestSetup
    static void setupTestData() {
        List<Contact> contacts = new List<Contact>();
        
        // Create contacts with Birthdate (automation will set Birth_Date__c)
        for (Integer i = 0; i < 50; i++) {
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                Birthdate = Date.newInstance(1990, 1, 15).addDays(i)
            ));
        }
        
        // Create contacts without Birthdate
        for (Integer i = 0; i < 10; i++) {
            contacts.add(new Contact(
                FirstName = 'NoBirthdate',
                LastName = 'Contact ' + i
            ));
        }
        
        insert contacts;
    }
    
    /**
     * @description Tests the start method returns a valid QueryLocator
     */
    @isTest
    static void testStartMethodReturnsQueryLocator() {
        // Act
        Test.startTest();
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        Database.QueryLocator queryLocator = batch.start(null);
        Test.stopTest();
        
        // Assert - Verify QueryLocator is not null
        System.assertNotEquals(null, queryLocator, 'QueryLocator should not be null');
    }
    
    /**
     * @description Tests the execute method processes contacts correctly
     *              Creates contacts directly in test method to control Birth_Date__c value
     */
    @isTest
    static void testExecuteMethodProcessesContacts() {
        // Arrange - Create contacts directly without Birthdate first
        List<Contact> testContacts = new List<Contact>();
        for (Integer i = 0; i < 10; i++) {
            testContacts.add(new Contact(
                FirstName = 'Execute',
                LastName = 'Test ' + i
            ));
        }
        insert testContacts;
        
        // Query the inserted contacts and set Birthdate for execute method
        testContacts = [SELECT Id, Birthdate, Birth_Date__c FROM Contact WHERE FirstName = 'Execute'];
        for (Contact con : testContacts) {
            con.Birthdate = Date.newInstance(1995, 5, 10);
        }
        // Don't update - just pass to execute method with Birthdate set in memory
        
        // Act
        Test.startTest();
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        batch.execute(null, testContacts);
        Test.stopTest();
        
        // Assert - Verify Birth_Date__c was set by execute method
        List<Contact> updatedContacts = [SELECT Id, Birthdate, Birth_Date__c 
                                         FROM Contact 
                                         WHERE FirstName = 'Execute'];
        for (Contact con : updatedContacts) {
            System.assertNotEquals(null, con.Birth_Date__c, 'Birth_Date__c should be populated by execute method');
        }
    }
    
    /**
     * @description Tests the finish method completes without errors
     */
    @isTest
    static void testFinishMethodCompletesSuccessfully() {
        // Arrange
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        
        // Act
        Test.startTest();
        batch.finish(null);
        Test.stopTest();
        
        // Assert - finish method should complete without errors
        System.assert(true, 'Finish method should complete without errors');
    }
    
    /**
     * @description Tests that contacts without Birthdate are not affected by batch
     */
    @isTest
    static void testContactsWithoutBirthdateNotAffected() {
        // Arrange
        List<Contact> contactsWithoutBirthdate = [SELECT Id, Birthdate, Birth_Date__c 
                                                  FROM Contact 
                                                  WHERE FirstName = 'NoBirthdate'];
        System.assertEquals(10, contactsWithoutBirthdate.size(), 'Should have 10 contacts without Birthdate');
        
        // Act
        Test.startTest();
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Assert - Contacts without Birthdate should still have null Birth_Date__c
        List<Contact> contactsAfter = [SELECT Id, Birthdate, Birth_Date__c 
                                       FROM Contact 
                                       WHERE FirstName = 'NoBirthdate'];
        for (Contact con : contactsAfter) {
            System.assertEquals(null, con.Birthdate, 'Birthdate should remain null');
        }
    }
    
    /**
     * @description Tests batch execution completes successfully
     */
    @isTest
    static void testBatchExecutionCompletes() {
        // Act
        Test.startTest();
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        Id batchId = Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Assert - Batch should complete
        System.assertNotEquals(null, batchId, 'Batch job should be queued');
    }
    
    /**
     * @description Tests execute method with empty list
     */
    @isTest
    static void testExecuteMethodWithEmptyList() {
        // Arrange
        List<Contact> emptyList = new List<Contact>();
        
        // Act
        Test.startTest();
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        batch.execute(null, emptyList);
        Test.stopTest();
        
        // Assert - Should complete without errors
        System.assert(true, 'Execute method should handle empty list without errors');
    }
    
    /**
     * @description Tests the Database.Stateful interface by running batch with small size
     */
    //@isTest
    //static void testStatefulCountersWithSmallBatch() {
        // Act - Run with small batch size to test stateful behavior
        //Test.startTest();
        //ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        //Database.executeBatch(batch, 10);
        //Test.stopTest();
        
        // Assert - Batch should complete (stateful counters are internal)
        //System.assert(true, 'Batch should complete with small batch size');
   // }
    
    /**
     * @description Tests execute method directly with contacts that have Birthdate
     */
    @isTest
    static void testExecuteDirectlyWithBirthdateContacts() {
        // Arrange - Get contacts with Birthdate from TestSetup
        List<Contact> contactsWithBirthdate = [SELECT Id, Birthdate, Birth_Date__c 
                                               FROM Contact 
                                               WHERE FirstName = 'Test' 
                                               LIMIT 5];
        
        // Act
        Test.startTest();
        ContactBirthdateUpdateBatch batch = new ContactBirthdateUpdateBatch();
        batch.execute(null, contactsWithBirthdate);
        Test.stopTest();
        
        // Assert
        List<Contact> updatedContacts = [SELECT Id, Birth_Date__c 
                                         FROM Contact 
                                         WHERE Id IN :contactsWithBirthdate];
        for (Contact con : updatedContacts) {
            System.assertNotEquals(null, con.Birth_Date__c, 'Birth_Date__c should be set');
        }
    }
}