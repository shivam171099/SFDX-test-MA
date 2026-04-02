/**
 * Class containing tests for SiteRegisterController
 */
@IsTest 
public with sharing class SiteRegisterControllerTest {
        // Test setup method to create common test data : Review Now Fix Mahesh
    @testSetup
    static void setupMethod() {
        // Insert User : Mahesh
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
      
        insert testUser;
        }
    /*Method to test Registration*/
    @IsTest
    static void testRegistration() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        siteRegisterController controllerCall = new siteRegisterController();
        controllerCall.username = 'test@force.com';
        controllerCall.email = 'test@force.com';
        controllerCall.communityNickname = 'test';
        // registerUser will always return null when the page isn't accessed as a guest user
        System.assert(controllerCall.registerUser() == null, 'Expected registerUser() to return null');    
        
        controllerCall.password = 'abcd1234';
        controllerCall.confirmPassword = 'abcd123';
        System.assert(controllerCall.registerUser() == null, 'Expected registerUser() to return null'); 
        }
    }
}