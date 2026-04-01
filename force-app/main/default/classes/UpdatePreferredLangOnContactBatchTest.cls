@isTest
/*Class to test updatePreferredLangOnContactBatch*/
private class UpdatePreferredLangOnContactBatchTest {
	@testSetup
     /*setup data to validate updatePreferredLangOnContactBatch*/
    static void setup() {
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        

        
        
    }
    @isTest 
     /*Method to test Update Preferred_Language__c Batch*/
    private static void testUpdatePrefLangBatch(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
                         Account acc = new Account();
            acc.Name = 'Portal Account';
            acc.OwnerId =usr.Id;
            insert acc;

            Contact con = new Contact();
            con.FirstName = 'test';
            con.LastName = 'test';
            con.SOA_Vendor_Code__c = '12345';
            con.ID_me_Verification__c = 'Requested by Pallium';
            con.Birthdate=Date.today().addYears(-5);
            con.Contact_Type__c = 'Household';
            con.SSN__c = '132465798';
            con.Contact_Gender__c = 'Man (Boy, if child)';
            con.Ethnicity__c = 'Hispanic/Latino';
            con.Relationship__c = 'Spouse';
			con.Race__c = 'White';
			con.Do_Not_Have_SSN__c = false;
            con.AccountId = acc.id;
            insert con;
            
            String uniqueUserNameforPortal = 'standarduserport212' + DateTime.now().getTime() + '@testorg.com';            
            //create portal user
            Profile portalProfile = [Select Id,Name From Profile Where Name ='Delegate Customer Community Plus User' Limit 1];
            user portalUser = new User(Alias = 'standt', Email='standardPoruser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 ContactId=con.Id,LocaleSidKey='en_US', ProfileId = portalProfile.Id,
                                 TimeZoneSidKey='America/Los_Angeles',User_Type__c='Landlord/Owner',
                                 UserName=uniqueUserNameforPortal);
            insert portalUser;
            system.assert(portalProfile != NULL);
            user usrrec = [select id,UserRoleId,Email from user where Contact.Preferred_Language__c=null Limit 1 ];
            UpdatePreferredLanguageOnContactBatch batch = new UpdatePreferredLanguageOnContactBatch();
			Database.executeBatch(batch);
            system.assert(usr != NULL);
        }
    }
}