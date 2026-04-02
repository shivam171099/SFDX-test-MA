@isTest 
/*Class to test CommonCallout*/
private class CommonCalloutTest{
    // Setup Method Added as part of review now fix: Mahesh
    @testSetup
    static void setupData() {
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
        
        System.debug('testUser  '+testUser.DigestFrequency);
        insert testUser;
    }
    /*Method to Validate PostCallout */
    static testMethod void testPostCallout() {
                user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Test.setMock(HttpCalloutMock.class, new CommonCalloutMock());  
        String strResp = CommonCallout.callout('Test','RAVE_API');
    }  
    }
}