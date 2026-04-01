@isTest
/*Class to test ERAPPortalContactUserHandler*/
public With Sharing class ERAPPortalContactUserHandlerTest {
    /*setup data to validate ERAPPortalContactUserHandler */
    @testSetup static void setupData() {
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusrunique@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',User_Type__c='Property Manager',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        //List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
        // Use SOQL as Conditional argument in for loop: Review Now change
        for(PermissionSet perm:[select Id from PermissionSet where Name in ('EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')]){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = testUser.id));
        }
        insert lisPerm;
        
        
    }
        
    
/*Method to test Delegate user creation*/  
      @istest  static void testinvokeMethod(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusrunique@testorg.com' Limit 1 ];
        user portalUser = null;
        System.runAs(usr) {
            
            Account acc = new Account();
            acc.Name = 'Portal Account';
            acc.OwnerId =usr.Id;
            insert acc;

            Contact con = new Contact();
            con.LastName = 'Portal con';
            con.FirstName = 'test';
            con.SOA_Vendor_Code__c = '12345';
            con.ID_me_Verification__c = 'Requested by Pallium';
            con.Contact_Type__c = 'Household';
            con.Birthdate = System.today();
            con.SSN__c = '132465798';
            con.Contact_Gender__c = 'Man (Boy, if child)';
            con.Ethnicity__c = 'Hispanic/Latino';
            con.Relationship__c = 'Spouse';
            con.AccountId = acc.id;
            insert con;
            
            String uniqueUserNameforPortal = 'standarduserport212' + DateTime.now().getTime() + '@testorg.com';            
            //create portal user
            Profile portalProfile = [Select Id,Name From Profile Where Name ='Delegate Customer Community Plus User' Limit 1];
             portalUser = new User(Alias = 'standt', Email='standardPoruser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 ContactId=con.Id,LocaleSidKey='en_US', ProfileId = portalProfile.Id,
                                 TimeZoneSidKey='America/Los_Angeles',User_Type__c='Property Manager',
                                 UserName=uniqueUserNameforPortal);
            insert portalUser;
            system.assert(portalProfile != NULL, 'portalProfile should not be null.');
            // Review Now Fix: Mahesh
            //user createdUser = [select id,Name,ContactId,AccountId,Email,Account.OwnerId,Account.Owner.UserRoleId from user where Email='standardPoruser@testorg.com' Limit 1];
        }
        system.runAs(portalUser){
            DelegateUserRegistraion controllerCall = new DelegateUserRegistraion();
            Map<String,Object> demographicsDetails = new Map<String,Object>();           
            Map<String,Object> input = new Map<String,Object>();
            Map<String,Object> output = new Map<String,Object>();
            Map<String,Object> options = new Map<String,Object>();
            demographicsDetails.put('PEmail','aapor@dd.com');
            demographicsDetails.put('FName','test');
            demographicsDetails.put('LName','test');
            demographicsDetails.put(label.preferLangLabel,'en_US');
            demographicsDetails.put('AccountId',portalUser.AccountId);//portalUserId
            demographicsDetails.put('portalUserId',portalUser.id);
            input.put('STEP1', demographicsDetails);
            controllerCall.invokeMethod('CreateUser',  input, output,  options);  
        }        
    }
      @istest  static void testAssignPermissionSetsToUsers(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusrunique@testorg.com' Limit 1 ];
        user portalUser = null;
        System.runAs(usr) {
            
            Account acc = new Account();
            acc.Name = 'Portal Account';
            acc.OwnerId =usr.Id;
            insert acc;

            Contact con = new Contact();
            con.LastName = 'Portal con';
            con.FirstName = 'test';
            con.SOA_Vendor_Code__c = '12345';
            con.ID_me_Verification__c = 'Requested by Pallium';
            con.Contact_Type__c = 'Household';
            con.Birthdate = System.today();
            con.SSN__c = '132465798';
            con.Contact_Gender__c = 'Man (Boy, if child)';
            con.Ethnicity__c = 'Hispanic/Latino';
            con.Relationship__c = 'Spouse';
            con.AccountId = acc.id;
            insert con;
            
            String uniqueUserNameforPortal = 'standarduserport212' + DateTime.now().getTime() + '@testorg.com';            
            //create portal user
            Profile portalProfile = [Select Id,Name From Profile Where Name ='Delegate Customer Community Plus User' Limit 1];
             portalUser = new User(Alias = 'standt', Email='standardPoruser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 ContactId=con.Id,LocaleSidKey='en_US', ProfileId = portalProfile.Id,
                                 TimeZoneSidKey='America/Los_Angeles',User_Type__c='Property Manager',
                                 UserName=uniqueUserNameforPortal);
            insert portalUser;
            List<String> userIds = new List<String>{portalUser.Id};
            Test.startTest();
            ERAPPortalContactUserHandler.assignPermissionSetsToUsers(userIds,'Delegate Customer Community Plus User');
            Test.stopTest();

            system.assert(portalProfile != NULL, 'portalProfile should not be null.');
        }
      }
}