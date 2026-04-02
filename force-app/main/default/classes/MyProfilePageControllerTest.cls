/**
 * An apex class that updates details of a portal user.
   Guest users are never able to access this page.
 */
@IsTest public with sharing class MyProfilePageControllerTest {
    @testSetup
    // Test Setup Method
    static void setupData() {
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standarduser@testorg.com',
                                 phone = '9988776655',
                                 mobilephone = '5544332211',
                                 fax = '98776657',
                                 street ='MA',
                                 city = 'LA',
                                 state = 'stt',	
                                 postalcode = '133011',
                                 country ='US',
                                 EmailEncodingKey='UTF-8',
                                 firstname = 'fName',
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 title = 'Case Manager',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName
                                 );
        insert testUser;
        
    }
    /*setup method to validate MyProfilePageController*/
    @IsTest static void testSave() {
        // Modify the test to query for a portal user that exists in your org
        List<User> existingPortalUsers = [SELECT id, profileId, userRoleId FROM User WHERE UserRoleId <> null AND UserType='CustomerSuccess'];

        if (existingPortalUsers.isEmpty()) {
            User currentUser = [select id, title, firstname, lastname, email, phone, mobilephone, fax, street, city, state, postalcode, country
                                FROM User WHERE id =: UserInfo.getUserId()];
            myProfilePageController controllerCall = new myProfilePageController();
            System.assertEquals(currentUser.Id, controllerCall.getUser().Id, 'Did not successfully load the current user');
            System.assert(controllerCall.getIsEdit() == false, 'isEdit should default to false');
            controllerCall.edit();
            System.assert(controllerCall.getIsEdit() == true, 'Expected controllerCall.getIsEdit() to be true');
            controllerCall.cancel();
            System.assert(controllerCall.getIsEdit() == false, 'Expected controllerCall.getIsEdit() to be false');
            
            System.assert(Page.ChangePassword.getUrl().equals(controllerCall.changePassword().getUrl()), 'Expected ChangePassword URLs to match');
            
            String randFax = Math.rint(Math.random() * 1000) + '5551234';
            controllerCall.getUser().Fax = randFax;
            controllerCall.save();
            System.assert(controllerCall.getIsEdit() == false, 'Expected controllerCall.getIsEdit() to be false');
            
            currentUser = [Select id, fax from User where id =: currentUser.Id];
            System.assert(currentUser.fax == randFax, 'Expected currentUser');
        } else {
            User existingPortalUser = existingPortalUsers[0];
            String randFax = Math.rint(Math.random() * 1000) + '5551234';

            System.runAs(existingPortalUser) {
                myProfilePageController controllerCall = new myProfilePageController();
                System.assertEquals(existingPortalUser.Id, controllerCall.getUser().Id, 'Did not successfully load the current user');
                System.assert(controllerCall.getIsEdit() == false, 'isEdit should default to false');
                controllerCall.edit();
                System.assert(controllerCall.getIsEdit() == true, 'isEdit should default to true');

                controllerCall.cancel();
                System.assert(controllerCall.getIsEdit() == false, 'isEdit should default to false');

                controllerCall.getUser().Fax = randFax;
                controllerCall.save();
                System.assert(controllerCall.getIsEdit() == false, 'isEdit should default to false');
            }

            // verify that the user was updated
            existingPortalUser = [Select id, fax from User where id =: existingPortalUser.Id];
            System.assert(existingPortalUser.fax == randFax, 'existingPortalUser.fax should match randFax.');
        }
    }
}