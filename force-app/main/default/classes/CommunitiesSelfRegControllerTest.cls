/**
 * An apex page controller that supports self registration of users in communities that allow self registration
 */
@IsTest public with sharing class CommunitiesSelfRegControllerTest {
   /*test setup method for CommunitiesSelfRegController*/
    @testSetup static void setupData() {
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
    // Community Site login Controller Method
    public static void testCommunitiesSelfRegController() {
        
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            communitiesSelfRegController communitiesRegController = new communitiesSelfRegController();// Updated Variable Name with Camel Case naming convention
            communitiesRegController.firstName = 'FirstName';
            communitiesRegController.lastName = 'LastName';
            communitiesRegController.email = 'test@force.com';
            communitiesRegController.communityNickname = 'test';
            
            // registerUser will always return null when the page isn't accessed as a guest user
            System.assert(communitiesRegController.registerUser() == null, 'Expected registerUser() to return null, but it did not.');    
            
            communitiesRegController.password = 'abcd1234';
            communitiesRegController.confirmPassword = 'abcd123';
            System.assert(communitiesRegController.registerUser() == null, 'Expected registerUser() to return null, but it did not.'); 
        }
    }    
}