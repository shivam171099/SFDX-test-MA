/**
 * @description Test class for RenterContactHoHUpdateBatch batch job.
 * @author      Mahesh
 * @date        2026-02-09
 */
@isTest
private class RenterContactHoHUpdateBatchTest {
    
    /**
     * @description Tests batch updates is_HoH__c to true for Contacts linked to Cases.
     */
    @isTest
    static void test_execute_validRecords_updatesHoH() {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 50; i++) {
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                is_HoH__c = false
            ));
        }
        insert contacts;
        
        Set<Id> testContactIds = new Map<Id, Contact>(contacts).keySet();
        
        List<Case> cases = new List<Case>();
        for (Contact con : contacts) {
            cases.add(new Case(
                Subject = 'Test Case for ' + con.LastName,
                Status = 'New',
                Renters_Contact__c = con.Id
            ));
        }
        insert cases;
        
        Test.startTest();
        RenterContactHoHUpdateBatch batch = new RenterContactHoHUpdateBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        List<Contact> contactsAfter = [SELECT Id, is_HoH__c FROM Contact WHERE Id IN :testContactIds AND is_HoH__c = true];
        System.assertEquals(50, contactsAfter.size(), 'All 50 contacts should have is_HoH__c = true after batch');
        
        List<Contact> contactsStillFalse = [SELECT Id FROM Contact WHERE Id IN :testContactIds AND is_HoH__c = false];
        System.assertEquals(0, contactsStillFalse.size(), 'No contacts should have is_HoH__c = false');
    }
    
    /**
     * @description Tests batch handles 200 records within governor limits.
     */
    @isTest
    static void test_execute_bulkRecords_handlesVolume() {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 200; i++) {
            contacts.add(new Contact(
                FirstName = 'Bulk',
                LastName = 'Contact ' + i,
                is_HoH__c = false
            ));
        }
        insert contacts;
        
        Set<Id> testContactIds = new Map<Id, Contact>(contacts).keySet();
        
        List<Case> cases = new List<Case>();
        for (Contact con : contacts) {
            cases.add(new Case(
                Subject = 'Bulk Case for ' + con.LastName,
                Status = 'New',
                Renters_Contact__c = con.Id
            ));
        }
        insert cases;
        
        Test.startTest();
        RenterContactHoHUpdateBatch batch = new RenterContactHoHUpdateBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        Integer totalContactsUpdated = [SELECT COUNT() FROM Contact WHERE Id IN :testContactIds AND is_HoH__c = true];
        System.assertEquals(200, totalContactsUpdated, 'All 200 contacts should be updated to is_HoH__c = true');
    }
    
    /**
     * @description Tests Contacts without Cases are not updated.
     */
    @isTest
    static void test_execute_noMatchingRecords_noUpdates() {
        List<Contact> contactsWithCases = new List<Contact>();
        for (Integer i = 0; i < 50; i++) {
            contactsWithCases.add(new Contact(
                FirstName = 'WithCase',
                LastName = 'Contact ' + i,
                is_HoH__c = false
            ));
        }
        insert contactsWithCases;
        
        Set<Id> contactsWithCasesIds = new Map<Id, Contact>(contactsWithCases).keySet();
        
        List<Case> cases = new List<Case>();
        for (Contact con : contactsWithCases) {
            cases.add(new Case(
                Subject = 'Case for ' + con.LastName,
                Status = 'New',
                Renters_Contact__c = con.Id
            ));
        }
        insert cases;
        
        List<Contact> contactsWithoutCases = new List<Contact>();
        for (Integer i = 0; i < 50; i++) {
            contactsWithoutCases.add(new Contact(
                FirstName = 'NoCaseContact',
                LastName = 'Test ' + i,
                is_HoH__c = false
            ));
        }
        insert contactsWithoutCases;
        
        Set<Id> contactsWithoutCasesIds = new Map<Id, Contact>(contactsWithoutCases).keySet();
        
        Test.startTest();
        RenterContactHoHUpdateBatch batch = new RenterContactHoHUpdateBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        List<Contact> contactsStillFalse = [
            SELECT Id, is_HoH__c 
            FROM Contact 
            WHERE Id IN :contactsWithoutCasesIds AND is_HoH__c = false
        ];
        System.assertEquals(50, contactsStillFalse.size(), 
            'Contacts without Cases should remain with is_HoH__c = false');
        
        List<Contact> contactsUpdated = [
            SELECT Id, is_HoH__c 
            FROM Contact 
            WHERE Id IN :contactsWithCasesIds AND is_HoH__c = true
        ];
        System.assertEquals(50, contactsUpdated.size(), 
            'Only contacts with Cases should be updated to is_HoH__c = true');
    }
    
    /**
     * @description Tests Contacts already marked as HoH are not reprocessed.
     */
    @isTest
    static void test_execute_alreadyHoH_notProcessed() {
        List<Contact> contactsToInsert = new List<Contact>();
        
        Contact alreadyHoHContact = new Contact(
            FirstName = 'Already',
            LastName = 'HoH Contact',
            is_HoH__c = true
        );
        contactsToInsert.add(alreadyHoHContact);
        
        Contact nonHoHContact = new Contact(
            FirstName = 'NotHoH',
            LastName = 'Contact',
            is_HoH__c = false
        );
        contactsToInsert.add(nonHoHContact);
        
        insert contactsToInsert;
        
        List<Case> casesToInsert = new List<Case>{
            new Case(
                Subject = 'Case for Already HoH',
                Status = 'New',
                Renters_Contact__c = alreadyHoHContact.Id
            ),
            new Case(
                Subject = 'Case for Non HoH',
                Status = 'New',
                Renters_Contact__c = nonHoHContact.Id
            )
        };
        insert casesToInsert;
        
        Test.startTest();
        RenterContactHoHUpdateBatch batch = new RenterContactHoHUpdateBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        Contact verifyAlreadyHoH = [
            SELECT Id, is_HoH__c 
            FROM Contact 
            WHERE Id = :alreadyHoHContact.Id
        ];
        System.assertEquals(true, verifyAlreadyHoH.is_HoH__c, 
            'Contact already marked as HoH should remain true');
        
        Contact verifyNonHoH = [
            SELECT Id, is_HoH__c 
            FROM Contact 
            WHERE Id = :nonHoHContact.Id
        ];
        System.assertEquals(true, verifyNonHoH.is_HoH__c, 
            'Contact not marked as HoH should be updated to true');
    }
}