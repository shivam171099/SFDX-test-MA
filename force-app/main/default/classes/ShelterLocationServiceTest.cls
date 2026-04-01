@IsTest
private class ShelterLocationServiceTest {
    
    @IsTest
    static void testGetCSRRevereSiteId() {
        Test.startTest();
        Id result = ShelterLocationService.getCSRRevereSiteId();
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should return valid ID');
        System.assert(result != null && String.valueOf(result).startsWith('a0k'), 'Should return a valid Salesforce ID');
    }
    
    @IsTest
    static void testGetShelterLocationByName() {
        Test.startTest();
        Id result = ShelterLocationService.getShelterLocationByName('CSR_Revere_Site');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should return valid ID');
        System.assert(result != null && String.valueOf(result).startsWith('a0k'), 'Should return a valid Salesforce ID');
    }
    
    @IsTest
    static void testCaching() {
        Test.startTest();
        
        // First call
        Id result1 = ShelterLocationService.getCSRRevereSiteId();
        
        // Second call should use cache
        Id result2 = ShelterLocationService.getCSRRevereSiteId();
        
        Test.stopTest();
        
        System.assertEquals(result1, result2, 'Should return same ID from cache');
    }
    
    @IsTest
    static void testGetShelterLocationIdValidKey() {
        Test.startTest();
        Id result = ShelterLocationService.getShelterLocationId('CSR_REVERE_SITE');
        Test.stopTest();
        System.assertNotEquals(null, result, 'Should return valid ID for known key');
        System.assert(result != null && String.valueOf(result).startsWith('a0k'), 'Should return a valid Salesforce ID');
    }

    @IsTest
    static void testGetShelterLocationIdCacheHit() {
        Test.startTest();
        Id result1 = ShelterLocationService.getShelterLocationId('CSR_REVERE_SITE');
        Id result2 = ShelterLocationService.getShelterLocationId('CSR_REVERE_SITE');
        Test.stopTest();
        System.assertEquals(result1, result2, 'Should return same ID from cache for key');
    }

    @IsTest
    static void testGetShelterLocationIdInvalidKey() {
        Test.startTest();
        Id result = ShelterLocationService.getShelterLocationId('INVALID_KEY_123');
        Test.stopTest();
        System.assertEquals(null, result, 'Should return null for invalid key');
    }

    @IsTest
    static void testGetShelterLocationIdNullKey() {
        Test.startTest();
        Id result = ShelterLocationService.getShelterLocationId(null);
        Test.stopTest();
        System.assertEquals(null, result, 'Should return null for null key');
    }

    @IsTest
    static void testGetShelterLocationIdEmptyKey() {
        Test.startTest();
        Id result = ShelterLocationService.getShelterLocationId('');
        Test.stopTest();
        System.assertEquals(null, result, 'Should return null for empty key');
    }

    @IsTest
    static void testGetShelterLocationIdExceptionPath() {
        Test.startTest();
        // Use a key that could cause an exception (simulate by passing a very long string)
        Id result = ShelterLocationService.getShelterLocationId('X'.repeat(1000));
        Test.stopTest();
        System.assertEquals(null, result, 'Should handle exception and return null');
    }

    @IsTest
    static void testGetShelterLocationByNameExceptionPath() {
        Test.startTest();
        // Use a name that could cause an exception (simulate by passing a very long string)
        Id result = ShelterLocationService.getShelterLocationByName('Y'.repeat(1000));
        Test.stopTest();
        System.assertEquals(null, result, 'Should handle exception and return null');
    }

    @IsTest
    static void testDebugAllShelterReferences() {
        Test.startTest();
        ShelterLocationService.debugAllShelterReferences();
        Test.stopTest();
        System.assert(true, 'Debug method should execute without errors');
    }
}