/**
 * An apex page controller that exposes the site login functionality
 */
@IsTest 
global with sharing class CommunitiesLoginControllerTest {
   
    //test Setup method : Added as part of review now fix: Mahesh
    @testSetup
    static void setupTestData(){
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
    
    @IsTest
    /*Method to test CommunitiesLoginController */
    global static void testCommunitiesLoginController () {
              user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
     	communitiesLoginController communitiesLoginCont = new communitiesLoginController(); //Updated Variable Name with Camel Case naming convention
     	System.assertEquals(null, communitiesLoginCont.forwardToAuthPage(), 'Expected forwardToAuthPage() to return null.');       
    }
    }
    
}