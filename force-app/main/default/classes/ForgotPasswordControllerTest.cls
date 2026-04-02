/**
 * An apex page controller that exposes the site forgot password functionality
 */
@IsTest 
public with sharing class ForgotPasswordControllerTest {
    
    //test Setup method : Added as part of review now fix and removed seeAllData = true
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
    /*Method to validate ForgotPasswordController*/
  	 @IsTest public static void testForgotPasswordController() {
        user usr = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(usr) {
    	// Instantiate a new controller with all parameters in the page
    	forgotPasswordController forgotPsdController = new forgotPasswordController(); //Updated Variable Name with Camel Case naming convention
        User testUser = [SELECT Username,LastName,Email,communityNickname FROM User WHERE LastName = 'Testing' AND Email='standarduser@testorg.com'];
    	forgotPsdController.username = testUser.Username;     	
    
    	System.assertEquals(forgotPsdController.forgotPassword(),null, 'Expected forgotPassword() to return null, but it did not.'); 
        }
    }
}