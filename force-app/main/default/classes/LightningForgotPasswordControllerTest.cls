@IsTest(SeeAllData = false)
/*Class to test lightningForgotPasswordController */
public with sharing class LightningForgotPasswordControllerTest {
    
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
    
   @IsTest
    /*Method to test  forgot password*/
    static void lightningForgotPassword() { //Updated Method names to comply with a naming convention.
         user usr = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
            // Running as specific user - Added as part of review now fix
            System.runAs(usr) {
        lightningForgotPasswordController.forgotPassword('test_User', 'vip.org', 'recaptchaResponse');
        lightningForgotPasswordController.forgotPassword('test_User1', 'vip.org', 'success');
         lightningForgotPasswordController.forgotPassword(NULL, NULL, NULL);
        lightningForgotPasswordController.setExperienceId('test');
        String result = lightningForgotPasswordController.setExperienceId('');  
        lightningForgotPasswordController.forgotPassword('test_User', 'vip.org', 'NULL');
        System.assert(result != null, 'Expected result to not be null.');
            }
    } 
}