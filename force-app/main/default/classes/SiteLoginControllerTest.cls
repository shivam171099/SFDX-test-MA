/**
    * An apex page controller that exposes the site login functionality
    */
    @IsTest global with sharing class SiteLoginControllerTest {
        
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
        /*Method to validate SiteLoginController*/
        @IsTest global static void testSiteLoginController () {
            // Instantiate a new controller with all parameters in the page
            user usr = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
            // Running as specific user - Added as part of review now fix
            System.runAs(usr) {
                test.startTest();
                siteLoginController siteLoginCont = new siteLoginController (); //Updated Variable Name with Camel Case naming convention
                User testUser = [SELECT Username,LastName,Email,communityNickname FROM User WHERE LastName = 'Testing' AND Email='standarduser@testorg.com'];
                siteLoginCont.username = testUser.Username;
                siteLoginCont.password = '123456'; 
                System.assertEquals(siteLoginCont.login(),null, 'Expected siteLoginCont.login() to return null.');     
                test.stopTest(); 
            }	
        }    
    }