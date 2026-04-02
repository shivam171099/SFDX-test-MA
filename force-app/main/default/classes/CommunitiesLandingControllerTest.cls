/**
 * An apex page controller that takes the user to the right start page based on credentials or lack thereof
 */
@IsTest public with sharing class CommunitiesLandingControllerTest {
    
    //test Setup method : Added as part of review now fix
    @testSetup static void setupTestData(){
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
    
    /*Method to test forwardToStartPage*/
    @IsTest public static void testCommunitiesLandingController() {
         //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            // Instantiate a new controller with all parameters in the page
            CommunitiesLandingController communityLanding = new CommunitiesLandingController();// used lower camel case naming convention as part of Review Now changes
            PageReference pageRef = communityLanding.forwardToStartPage();
            //PageRef is either null or an empty object in test context
            if(pageRef?.getUrl() != null){
                String url = pageRef?.getUrl();
                if(url != null){
                    System.assertEquals(true, String.isEmpty(url), 'URL should be empty.');
                    //show up in perforce
                }
            }
        }
    }
}