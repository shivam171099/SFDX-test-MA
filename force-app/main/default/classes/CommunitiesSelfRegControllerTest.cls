/**
 * An apex page controller that supports self registration of users in communities that allow self registration
 */
@IsTest 
public with sharing class CommunitiesSelfRegControllerTest {
    
    /*test setup method for CommunitiesSelfRegController*/
    @testSetup 
    static void setupData() {
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(
            Alias = 'standt', 
            Email='standarduser@testorg.com',
            EmailEncodingKey='UTF-8', 
            LastName='Testing', 
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US', 
            ProfileId = prof.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserRoleId = userrole.Id,
            UserName=uniqueUserName
        );
        insert testUser;
    }
    
    /**
     * Test constructor without expid parameter
     */
    @IsTest 
    static void testConstructorWithoutExpId() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            // Create page context without expid parameter
            PageReference pageRef = new PageReference('/apex/CommunitiesSelfReg');
            Test.setCurrentPage(pageRef);
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            
            Test.stopTest();
            
            System.assertNotEquals(null, controller, 'Controller should be instantiated successfully');
        }
    }
    
    /**
     * Test property setters with null values to cover setter logic
     */
    @IsTest 
    static void testPropertySettersWithNullValues() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            
            // Test setting null values to cover setter logic
            controller.password = null;
            controller.confirmPassword = null;
            controller.communityNickname = null;
            
            Test.stopTest();
            
            System.assertEquals(null, controller.password, 'Password should remain null');
            System.assertEquals(null, controller.confirmPassword, 'Confirm password should remain null');
            System.assertEquals(null, controller.communityNickname, 'Community nickname should remain null');
        }
    }
    
    /**
     * Test property setters with whitespace values to cover trim logic
     */
    @IsTest 
    static void testPropertySettersWithWhitespace() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            
            // Test setting values with whitespace to cover trim logic
            controller.password = '  password123  ';
            controller.confirmPassword = '  password123  ';
            controller.communityNickname = '  testnickname  ';
            
            Test.stopTest();
            
            System.assertEquals('password123', controller.password, 'Password should be trimmed');
            System.assertEquals('password123', controller.confirmPassword, 'Confirm password should be trimmed');
            System.assertEquals('testnickname', controller.communityNickname, 'Community nickname should be trimmed');
        }
    }
    
    /**
     * Test registerUser with mismatched passwords to cover password validation
     */
    @IsTest 
    static void testRegisterUserWithMismatchedPasswords() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            controller.password = 'password123';
            controller.confirmPassword = 'differentpassword';
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            System.assertEquals(null, result, 'Should return null for mismatched passwords');
            
            // Verify error message was added
            List<ApexPages.Message> messages = ApexPages.getMessages();
            System.assert(messages.size() > 0, 'Error message should be added for mismatched passwords');
            
            Boolean foundPasswordError = false;
            for (ApexPages.Message msg : messages) {
                if (msg.getSeverity() == ApexPages.Severity.ERROR) {
                    foundPasswordError = true;
                    break;
                }
            }
            System.assert(foundPasswordError, 'Should have error message for password mismatch');
        }
    }
    
    /**
     * Test registerUser with matching passwords to cover user creation attempt
     */
    @IsTest 
    static void testRegisterUserWithMatchingPasswords() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            controller.password = 'password123';
            controller.confirmPassword = 'password123';
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            // This will trigger the Site.createExternalUser call and exception handling
            System.assertEquals(null, result, 'Should return null when Site.createExternalUser fails');
        }
    }
    
    /**
     * Test registerUser with null password to cover null password logic
     */
    @IsTest 
    static void testRegisterUserWithNullPassword() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            controller.password = null;
            controller.confirmPassword = null;
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            // This will trigger the Site.createExternalUser call with null password
            System.assertEquals(null, result, 'Should return null when Site.createExternalUser fails');
        }
    }
    
    /**
     * Test registerUser with empty password to cover empty password logic
     */
    @IsTest 
    static void testRegisterUserWithEmptyPassword() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            controller.password = '';
            controller.confirmPassword = '';
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            // This will trigger the Site.createExternalUser call with empty password
            System.assertEquals(null, result, 'Should return null when Site.createExternalUser fails');
        }
    }
    
    /**
     * Test registerUser with single character password to cover password length logic
     */
    @IsTest 
    static void testRegisterUserWithSingleCharPassword() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            controller.password = 'a';
            controller.confirmPassword = 'a';
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            // This will trigger the Site.createExternalUser call and should cover the password length check
            System.assertEquals(null, result, 'Should return null when Site.createExternalUser fails');
        }
    }
    
    /**
     * Test all property getters and setters for complete coverage
     */
    @IsTest 
    static void testAllPropertyGettersAndSetters() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            
            // Test firstName
            controller.firstName = 'TestFirstName';
            System.assertEquals('TestFirstName', controller.firstName, 'First name should be set correctly');
            
            // Test lastName
            controller.lastName = 'TestLastName';
            System.assertEquals('TestLastName', controller.lastName, 'Last name should be set correctly');
            
            // Test email
            controller.email = 'test@example.com';
            System.assertEquals('test@example.com', controller.email, 'Email should be set correctly');
            
            Test.stopTest();
        }
    }
    
    /**
     * Test password validation edge cases to ensure complete coverage
     */
    @IsTest 
    static void testPasswordValidationEdgeCases() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            
            // Test case 1: Both passwords null (should pass validation)
            controller.password = null;
            controller.confirmPassword = null;
            PageReference result1 = controller.registerUser();
            System.assertEquals(null, result1, 'Should handle null passwords correctly');
            
            // Test case 2: One password null, other not (should fail validation)
            controller.password = 'password123';
            controller.confirmPassword = null;
            PageReference result2 = controller.registerUser();
            System.assertEquals(null, result2, 'Should return null for mismatched null password');
            
            // Test case 3: Empty strings (should pass validation)
            controller.password = '';
            controller.confirmPassword = '';
            PageReference result3 = controller.registerUser();
            System.assertEquals(null, result3, 'Should handle empty passwords correctly');
            
            // Test case 4: One empty, one not (should fail validation)
            controller.password = 'password123';
            controller.confirmPassword = '';
            PageReference result4 = controller.registerUser();
            System.assertEquals(null, result4, 'Should return null for mismatched empty password');
            
            Test.stopTest();
        }
    }
    
    /**
     * Test registerUser with startURL parameter to cover startURL logic
     */
    @IsTest 
    static void testRegisterUserWithStartURL() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            // Set up page with startURL parameter
            PageReference pageRef = new PageReference('/apex/CommunitiesSelfReg');
            pageRef.getParameters().put('startURL', '/apex/TestPage');
            Test.setCurrentPage(pageRef);
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            controller.firstName = 'Test';
            controller.lastName = 'User';
            controller.email = 'testuser@example.com';
            controller.communityNickname = 'testuser';
            controller.password = 'password123';
            controller.confirmPassword = 'password123';
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            // This should trigger the Site.createExternalUser call and cover startURL parameter usage
            System.assertEquals(null, result, 'Should return null when Site.createExternalUser fails');
        }
    }
    
    /**
     * Test comprehensive scenario with all fields populated to maximize coverage
     */
    @IsTest 
    static void testComprehensiveRegistrationScenario() {
        User testUser = [SELECT Id FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController controller = new CommunitiesSelfRegController();
            
            // Set all properties to cover all setter logic
            controller.firstName = 'John';
            controller.lastName = 'Doe';
            controller.email = 'john.doe@example.com';
            controller.communityNickname = 'johndoe';
            controller.password = 'SecurePassword123!';
            controller.confirmPassword = 'SecurePassword123!';
            
            // Verify all properties are set correctly
            System.assertEquals('John', controller.firstName, 'First name should be set');
            System.assertEquals('Doe', controller.lastName, 'Last name should be set');
            System.assertEquals('john.doe@example.com', controller.email, 'Email should be set');
            System.assertEquals('johndoe', controller.communityNickname, 'Community nickname should be set');
            System.assertEquals('SecurePassword123!', controller.password, 'Password should be set');
            System.assertEquals('SecurePassword123!', controller.confirmPassword, 'Confirm password should be set');
            
            PageReference result = controller.registerUser();
            
            Test.stopTest();
            
            // This will trigger all the user creation logic and exception handling
            System.assertEquals(null, result, 'Should return null when Site.createExternalUser fails');
        }
    }
    
    
    /**
     * Original test method - preserved for backward compatibility
     */
    @IsTest 
    static void testCommunitiesSelfRegController() {
        User testUser = [SELECT Id, Name, Email, UserRoleId FROM User WHERE Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            CommunitiesSelfRegController communitiesRegController = new CommunitiesSelfRegController();
            communitiesRegController.firstName = 'FirstName';
            communitiesRegController.lastName = 'LastName';
            communitiesRegController.email = 'test@force.com';
            communitiesRegController.communityNickname = 'test';
            
            // registerUser will always return null when the page isn't accessed as a guest user
            System.assertEquals(null, communitiesRegController.registerUser(), 'Expected registerUser() to return null, but it did not.');    
            
            communitiesRegController.password = 'abcd1234';
            communitiesRegController.confirmPassword = 'abcd123';
            System.assertEquals(null, communitiesRegController.registerUser(), 'Expected registerUser() to return null, but it did not.'); 
            
            Test.stopTest();
        }
    }
}