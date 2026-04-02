/**
 * An apex page controller that exposes the change password functionality
 */
@IsTest 
public with sharing class ChangePasswordControllerTest {
    
    @testSetup
    // Setup method added as part of review now fix: Mahesh
    static void setupTestData() {
        // Create a test user
        Profile profileDetials = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User uDetails = new User(
            Alias = 'testu',
            Email='testuser@example.com',
            EmailEncodingKey='UTF-8',
            LastName='Test',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId = profileDetials.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='testchangepass@example.com'
        );
        insert uDetails;
    }
    /* Method to test ChangePasswordController*/
   	@IsTest
    public static void testChangePasswordController() {
        User userInfo = [SELECT Id FROM User WHERE UserName='testchangepass@example.com' LIMIT 1];
        System.runAs(userInfo) {
            // Instantiate a new controller with all parameters in the page
            changePasswordController controllerCall = new changePasswordController();
            controllerCall.oldPassword = '123456';
            controllerCall.newPassword = 'qwerty1'; 
            controllerCall.verifyNewPassword = 'qwerty1';                
            System.assertEquals(controllerCall.changePassword(),null, 'Expected changePassword() to return null');
        }
    }    
}