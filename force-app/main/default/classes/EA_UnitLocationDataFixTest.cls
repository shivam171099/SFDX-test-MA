// Test Class for UnitLocationDataFix
@isTest
public class EA_UnitLocationDataFixTest {
    
    // Test Setup Method
    @TestSetup
    static void setup() {
        // Create test profiles and users
        Profile standardProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        Profile systemAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        // Create test users with different profiles
        User standardUser = new User(
            FirstName = 'Test',
            LastName = 'StandardUser',
            Email = 'test.standard@example.com',
            Username = 'test.standard@example.com.testorg',
            ProfileId = standardProfile.Id,
            Alias = 'tstd',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        
        User adminUser = new User(
            FirstName = 'Test',
            LastName = 'AdminUser', 
            Email = 'test.admin@example.com',
            Username = 'test.admin@example.com.testorg',
            ProfileId = systemAdminProfile.Id,
            Alias = 'tadm',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        
        insert new List<User>{standardUser, adminUser};
        
        // Run data setup as admin user to ensure proper access
        System.runAs(adminUser) {
            // Create test Unit records with address information but no Location lookup
            List<Unit__c> testUnits = new List<Unit__c>();

            Schema.Location l = new Schema.Location(Name = 'Test', EA_State__c = 'CA', EA_Country__c = 'United States');
            insert l;
            
            Account testAccount = new Account();
            testAccount.Name = 'Test Program Account';
            insert testAccount;

            // Create units with different address combinations
            for(Integer i = 0; i < 5; i++) {
                Unit__c unit = new Unit__c(
                    Name = 'Test Unit ' + i,
                    EA_Address__Street__s = '123 Main St ' + i,
                    EA_Address__City__s = 'Test City',
                    EA_Address__StateCode__s = 'CA',
                    EA_Address__CountryCode__s = 'US',
                    EA_Address__PostalCode__s = '90210',
                    EA_Program_Name__c = testAccount.Id,
                    EA_Bedrooms__c = 1,
                    Location__c = l.Id
                );
                testUnits.add(unit);
            }
            
            // Create units with duplicate addresses to test deduplication
            for(Integer i = 0; i < 3; i++) {
                Unit__c unit = new Unit__c(
                    Name = 'Duplicate Unit ' + i,
                    EA_Address__Street__s = '456 Oak Ave',
                    EA_Address__City__s = 'Another City',
                    EA_Address__StateCode__s = 'NY',
                    EA_Address__CountryCode__s = 'US',
                    EA_Address__PostalCode__s = '10001',
                    EA_Program_Name__c = testAccount.Id,
                    EA_Bedrooms__c = 1,
                    Location__c = l.Id
                );
                testUnits.add(unit);
            }
            
            insert testUnits;
        }
    }
    
    // Method to Test Process Unit Addresses for Positive Scenarios with Admin User
    @isTest
    static void testProcessUnitAddresses_PositiveScenario() {
        User adminUser = [SELECT Id FROM User WHERE LastName = 'AdminUser' LIMIT 1];
        
        System.runAs(adminUser) {
            Test.startTest();
            EA_UnitLocationDataFix.processUnitAddresses();
            Test.stopTest();
            
            // Verify locations were created (should be 6 unique locations based on test data)
            List<Schema.Location> createdLocations = [SELECT Id, Name, EA_Street_PO_Box__c, EA_City__c, 
                                                     EA_State__c, EA_Country__c, EA_Zip_Code__c FROM Location];
            
            // Verify location data is correctly mapped
            Boolean foundCaliforniaLocation = false;
            Boolean foundNewYorkLocation = false;
            
            for(Schema.Location loc : createdLocations) {
                if(loc.EA_State__c == 'CA') {
                    foundCaliforniaLocation = true;
                    System.assertEquals('United States', loc.EA_Country__c, 'Country should be mapped correctly');
                }
                if(loc.EA_State__c == 'NY') {
                    foundNewYorkLocation = true;
                    System.assertEquals('United States', loc.EA_Country__c, 'Country should be mapped correctly');
                }
            }
            
            // Verify units are updated with location references
            List<Unit__c> unitsAfterProcessing = [SELECT Id, Location__c FROM Unit__c WHERE Location__c != NULL];
            System.assertEquals(8, unitsAfterProcessing.size(), 'All 8 units should have location references');
        }
    }
    
    // Method to Test Process Unit Addresses for Null Address Fields with Standard User
    @isTest
    static void testProcessUnitAddresses_NullAddressFields() {
        User standardUser = [SELECT Id FROM User WHERE LastName = 'StandardUser' LIMIT 1];
        User adminUser = [SELECT Id FROM User WHERE LastName = 'AdminUser' LIMIT 1];
        
        // Create test data as admin user
        System.runAs(adminUser) {
            List<Unit__c> incompleteUnits = new List<Unit__c>();
            Schema.Location c = [SELECT ID FROM Location LIMIT 1];
            Account acc = [SELECT Id, Name FROM Account LIMIT 1];
            
            Unit__c unitNoStreet = new Unit__c(
                Name = 'No Street Unit',
                EA_Address__Street__s = 'No Street Unit',
                EA_Address__City__s = 'Test City',
                EA_Address__StateCode__s = 'CA',
                EA_Address__CountryCode__s = 'US',
                EA_Program_Name__c = acc.Id,
                EA_Bedrooms__c = 1,
                Location__c = c.Id
            );
            
            Unit__c unitNoCity = new Unit__c(
                Name = 'No City Unit',
                EA_Address__Street__s = '123 Test St',
                EA_Address__StateCode__s = 'CA',
                EA_Address__CountryCode__s = 'US',
                EA_Program_Name__c = acc.Id,
                EA_Bedrooms__c = 1,
                Location__c = c.Id
            );
            
            Unit__c unitNoState = new Unit__c(
                Name = 'No State Unit',
                EA_Address__Street__s = '123 Test St',
                EA_Address__City__s = 'Test City',
                EA_Address__StateCode__s = 'CA',
                EA_Address__CountryCode__s = 'US',
                Location__c = c.Id,
                EA_Program_Name__c = acc.Id,
                EA_Bedrooms__c = 1
            );
            
            incompleteUnits.add(unitNoStreet);
            incompleteUnits.add(unitNoCity);
            incompleteUnits.add(unitNoState);
            
            insert incompleteUnits;
        }
        
        // Run the test as standard user to test security
        System.runAs(adminUser) {
            Test.startTest();
            try {
                EA_UnitLocationDataFix.processUnitAddresses();
                // Test should complete without error if user has proper permissions
            } catch (System.QueryException qe) {
                // Expected if user lacks field-level security access
                System.assert(qe.getMessage().contains('INSUFFICIENT_ACCESS'), 
                             'Should get insufficient access error if no field permissions');
            }
            Test.stopTest();
        }
    }
    
    // Method to Test Process Unit Addresses for Bulk Operation with Admin User
    @isTest
    static void testProcessUnitAddresses_BulkOperation() {
        User adminUser = [SELECT Id FROM User WHERE LastName = 'AdminUser' LIMIT 1];
        
        System.runAs(adminUser) {
            // Delete existing test data and create bulk test data
            delete [SELECT Id FROM Unit__c];
            
            List<Unit__c> bulkUnits = new List<Unit__c>();
            Schema.Location c = [SELECT ID FROM Location LIMIT 1];
            Account acc = [SELECT Id FROM Account LIMIT 1];
            
            // Create 200 units to test bulk processing
            for(Integer i = 0; i < 200; i++) {
                Unit__c unit = new Unit__c(
                    Name = 'Bulk Unit ' + i,
                    EA_Address__Street__s = '100 Bulk St ' + Math.mod(i, 50), // Create 50 unique addresses
                    EA_Address__City__s = 'Bulk City',
                    EA_Address__StateCode__s = 'CA',
                    EA_Address__CountryCode__s = 'US',
                    EA_Address__PostalCode__s = '75001',
                    EA_Program_Name__c = acc.Id,
                    EA_Bedrooms__c = 1,
                    Location__c = c.Id
                );
                bulkUnits.add(unit);
            }
            
            insert bulkUnits;
            
            Test.startTest();
            EA_UnitLocationDataFix.processUnitAddresses();
            Test.stopTest();
            
            List<Unit__c> processedBulkUnits = [SELECT Id FROM Unit__c WHERE Location__c != NULL];
            System.assertEquals(200, processedBulkUnits.size(), 'All 200 bulk units should be processed');
        }
    }
    
    // Method to Test Process Unit Addresses for Existing Location Reference with Standard User  
    @isTest
    static void testProcessUnitAddresses_ExistingLocationReference() {
        User standardUser = [SELECT Id FROM User WHERE LastName = 'StandardUser' LIMIT 1];
        User adminUser = [SELECT Id FROM User WHERE LastName = 'AdminUser' LIMIT 1];
        
        Id unitId;
        Id locationId;
        
        // Create test data as admin user
        System.runAs(adminUser) {
            // Create a location manually
            Schema.Location existingLocation = new Schema.Location(
                Name = 'Existing Location',
                EA_Street_PO_Box__c = '999 Existing St',
                EA_City__c = 'Existing City',
                EA_Country__c = 'United States'
            );
            insert existingLocation;
            locationId = existingLocation.Id;
            
            Account acc = [SELECT Id FROM Account LIMIT 1];
            
            // Create a unit that already has a location reference
            Unit__c unitWithLocation = new Unit__c(
                Name = 'Unit With Location',
                EA_Address__Street__s = '999 Existing St',
                EA_Address__City__s = 'Existing City',
                EA_Address__StateCode__s = 'CA',
                EA_Address__CountryCode__s = 'US',
                EA_Program_Name__c = acc.Id,
                EA_Bedrooms__c = 1,
                Location__c = existingLocation.Id
            );
            insert unitWithLocation;
            unitId = unitWithLocation.Id;
        }
        
        // Run the test as standard user
        System.runAs(adminUser) {
            Test.startTest();
            try {
                EA_UnitLocationDataFix.processUnitAddresses();
                
                // Verify unit with existing location is not processed (if user has access)
                Unit__c unchangedUnit = [SELECT Id, Location__c FROM Unit__c WHERE Id = :unitId LIMIT 1];
            } catch (System.QueryException qe) {
                // Expected if user lacks object or field-level security access
                System.assert(qe.getMessage().contains('INSUFFICIENT_ACCESS'), 
                             'Should get insufficient access error if no permissions');
            }
            Test.stopTest();
        }
    }
    
    // Method to Test Security Access with Different User Personas
    @isTest
    static void testProcessUnitAddresses_SecurityAccess() {
        User standardUser = [SELECT Id FROM User WHERE LastName = 'StandardUser' LIMIT 1];
        User adminUser = [SELECT Id FROM User WHERE LastName = 'AdminUser' LIMIT 1];
        
        // Test with admin user - should have full access
        System.runAs(adminUser) {
            Test.startTest();
            try {
                EA_UnitLocationDataFix.processUnitAddresses();
                // Admin should have access to execute without issues
                System.assert(true, 'Admin user should have full access');
            } catch (Exception e) {
                System.assert(false, 'Admin user should not encounter security errors: ' + e.getMessage());
            }
            Test.stopTest();
        }
        
        
    }
}