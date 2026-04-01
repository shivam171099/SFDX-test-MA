@IsTest(SeeAllData = false)
public with sharing class LightningForgotPasswordControllerTest {
   @IsTest
    static void LightningForgotPassword() {
       LightningForgotPasswordController passcntrl = new LightningForgotPasswordController();
        LightningForgotPasswordController.forgotPassword('test_User', 'vip.org', 'recaptchaResponse');
         LightningForgotPasswordController.forgotPassword(NULL, NULL, NULL);
        LightningForgotPasswordController.setExperienceId('test');
        LightningForgotPasswordController.setExperienceId('');  
        LightningForgotPasswordController.forgotPassword('test_User', 'vip.org', 'NULL');
        
    } 
}