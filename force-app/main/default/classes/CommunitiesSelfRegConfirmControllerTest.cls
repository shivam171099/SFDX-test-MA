/**
 * An apex page controller that takes the user to the right start page based on credentials or lack thereof
 */
@IsTest 
public with sharing class CommunitiesSelfRegConfirmControllerTest {
        @testSetup
    //test Setup method : Added as part of review now fix: Mahesh
    static void setupTestData(){
        // Create an Account
        Account accToInsert = new Account(Name = 'Test Account');
        insert accToInsert;

        // Create a User (Community User)
        Profile profileInfo = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User uDetails = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser@example.com.' + System.currentTimeMillis(),
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = profileInfo.Id,
            LanguageLocaleKey = 'en_US'
        );
        insert uDetails;
    
    }
    /*Method to test CommunitiesSelfRegConfirmController*/
    @IsTest
    public static void testCommunitiesSelfRegConfirmController() {
              user usr = [select id,UserRoleId,Email from user where Email='testuser@example.com' Limit 1 ];
        System.runAs(usr) {
        // Instantiate a new controller with all parameters in the page
        communitiesSelfRegConfirmController communitiesRegController = new communitiesSelfRegConfirmController(); //Updated Variable Name with Camel Case naming convention
      }   
    }
}