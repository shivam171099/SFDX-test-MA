/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_FetchUserDetailsTest
* @DESCRIPTION  :  Test Class for EA_FetchUserDetails
* @AUTHOR       :  Muskan Samal
* @DATE         :  01/08/2025
------------------------------------------------------------------------------------------------------------------------------
*/
@IsTest
public class EA_FetchUserDetailsTest {
    
    @testSetup
    static void setupTestData() {
        // Create a test user
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert testUser;
    }
    
    @IsTest
    static void testGetUserDetails() {
        User testUser = [SELECT Id, Profile.Name FROM User WHERE Alias = 'standt' LIMIT 1];
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'UserId' => testUser.Id
        };
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        
        EA_FetchUserDetails fetchUserDetails = new EA_FetchUserDetails();
        
        // Invoke the method
        Boolean result = fetchUserDetails.invokeMethod('getUserDetails', inputMap, outMap, options);
        
        // Assert Statement
        System.assert(result, 'Expected the method to return true');
        System.assert(outMap.containsKey('UserProfile'), 'Expected UserProfile key in outMap');
        System.assertEquals(testUser.Profile.Name, outMap.get('UserProfile'), 'Expected UserProfile to match the test user\'s profile');
    }
    
    @IsTest
    static void testGetUserDetailsWithInvalidUserId() {
        // Prepare input map with an invalid user ID
        Map<String, Object> inputMap = new Map<String, Object>{
            'UserId' => 'invalidId'
        };
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        
        EA_FetchUserDetails fetchUserDetails = new EA_FetchUserDetails();
        
        // Invoke the method
        Boolean result = fetchUserDetails.invokeMethod('getUserDetails', inputMap, outMap, options);
        
        // Assert Statement
        System.assert(!result, 'Expected the method to return false for invalid UserId');
        System.assert(!outMap.containsKey('UserProfile'), 'Expected UserProfile key not to exist in outMap for invalid UserId');
    }

    @IsTest
    static void testGetUserDetailsWithMissingUserId() {
        // Prepare input map without UserId
        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        
        EA_FetchUserDetails fetchUserDetails = new EA_FetchUserDetails();
        
        // Invoke the method
        Boolean result = fetchUserDetails.invokeMethod('getUserDetails', inputMap, outMap, options);
        
        // Assert Statement
        System.assert(!result, 'Expected the method to return false for missing UserId');
        System.assert(!outMap.containsKey('UserProfile'), 'Expected UserProfile key not to exist in outMap for missing UserId');
    }
}