/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  MicrobatchSelfRegControllerTest 
* @DESCRIPTION  :  This class is to test MicrobatchSelfRegController
* @AUTHOR       :  System Admin
* @DATE         :  10/12/2022
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
*/
@IsTest
public with sharing class MicrobatchSelfRegControllerTest {
    
    //test Setup method : Added as part of review now fix
    @testSetup
    static void setupTestData() {        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8',FirstName ='User', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
    }
    /*Method to test MicrobatchSelfRegController*/
    @IsTest public static void testMicrobatchSelfRegController() {
        user usr = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(usr) {
            microbatchSelfRegController controllerCall = new microbatchSelfRegController();
            User testUser = [SELECT FirstName,LastName,Email,communityNickname FROM User WHERE FirstName = 'User' AND LastName = 'Testing' AND Email='standarduser@testorg.com'];
            controllerCall.firstName = testUser.FirstName;
            controllerCall.lastName = testUser.LastName;
            controllerCall.email = testUser.Email;
            controllerCall.communityNickname = testUser.CommunityNickname;
            
            // registerUser will always return null when the page isn't accessed as a guest user
            System.assert(controllerCall.registerUser() == null, 'registerUser() should return null.');
        }
    }
}