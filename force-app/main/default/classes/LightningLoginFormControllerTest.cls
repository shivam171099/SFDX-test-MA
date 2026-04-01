@IsTest(SeeAllData = false)
public with sharing class LightningLoginFormControllerTest {
    
    @IsTest
    static void LightningLoginFormControllerInstantiation() {
        LightningLoginFormController controller = new LightningLoginFormController();
        System.assertNotEquals(controller, null);
    }
    
    @IsTest
    static void LightningLoginFormControllergetForgotPasswordUrl() {
        LightningLoginFormController.getForgotPasswordUrl();
        
    }
    
    @IsTest
    static void LightningLoginFormControllergetsetExperienceId() {
        LightningLoginFormController.setExperienceId('testsite');
        
    }
    @IsTest
    static void LightningLoginFormControllerlogin() {
        LightningLoginFormController.login('test@gmail.com', '12345', '', 'google');
        
    }
    @IsTest
    static void testIsUsernamePasswordEnabled() {
        System.assertEquals(true, LightningLoginFormController.getIsUsernamePasswordEnabled());
    }
    
    @IsTest
    static void testIsSelfRegistrationEnabled() {
        System.assertEquals(false, LightningLoginFormController.getIsSelfRegistrationEnabled());
    }
    
    @IsTest
    static void testGetSelfRegistrationURL() {
        System.assertEquals(null, LightningLoginFormController.getSelfRegistrationUrl());
    }
    
    @IsTest
    static void testAuthConfig() {
        Auth.AuthConfiguration authConfig = LightningLoginFormController.getAuthConfig();
        System.assertNotEquals(null, authConfig);
    }
    @isTest
    private static void testRegisterMethod(){
        test.startTest();
        LightningLoginFormController.register('test', 'user223', 'test', 'test432@yopmail.com', 'test432@yopmail.com', 'Property Manager', 'Business', 'English', 'BrookView',null,'');
        LightningLoginFormController.register('test', 'user223', 'test', 'test432@yopmail.com', 'test432@yopmail.com', 'EA Shelter Provider/EA Diversion Worker', NULL, 'English', 'BrookView',null,'');
        ERAPLoginController.createUserforERAP(NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL,NULL);
        ERAPLoginController.createUserforERAP(NULL, 'test', NULL, 'Tenant', NULL, NULL, NULL,NULL,NULL);
        ERAPLoginController.inputValidation('test','test','test@test.com','test1@test.com','org');
        ERAPLoginController.inputValidation('test','test','test@test.com','test@test.com','org');
        LightningLoginFormController.getEmailDomains();
        ERAPLoginController.ValiddateEmailDomain('test@brookviewhouse.org','brookviewhouse');
        test.stopTest();
    }
    @isTest
    private static void testInputValidation(){
        test.startTest();
        LightningLoginFormController.register('test', 'user223', 'test', 'test42@yopmail.com', 'test4325@yopmail.com', 'Property Manager', 'Business', 'English', 'BrookView',null,'');
        LightningLoginFormController.login('testuser@test.com', 'testSalesforce12', 'dummyURL', 'NULL');
        LightningLoginFormController.login(NULL, NULL, NULL, NULL);
        LightningLoginFormController.getPickListValueDynamically('Case','Status');
        LightningLoginFormController.register(NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL,NULL);
        LightningLoginFormController.inputValidation(NULL, NULL, NULL, NULL);
        test.stopTest();
    }
}