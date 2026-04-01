@isTest
/*Class to test IPGiactController*/
public class IPGiactControllerTest {
    // Test Setup Method Added as part of review now fix: Mahesh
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
        
        
        insert testUser;
    }
    @isTest
    /*Method to test callCheckRedColorAlertMessage*/
    public static void callCheckRedColorAlertMessageTest(){
         user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> argumentsList = new List<Object>();
        argumentsList.add('108');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',argumentsList);

        Map<String, Object> output = new Map<String, Object>();

        Map<String, Object> args = new Map<String, Object>();
        args.put('input', input);
        args.put('output', output);

        IPGiactController ipController = new IPGiactController();

        Test.startTest();
            objReturned = ipController.call(action, args);
            Assert.areEqual(true, objReturned);
        Test.stopTest();
        }
    }

    @isTest
    /*Method to test callCheckGreenColorAlertMessage*/
    public static void callCheckGreenColorAlertMessageTest(){
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> argumentsList = new List<Object>();
        argumentsList.add('101');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',argumentsList);

        Map<String, Object> output = new Map<String, Object>();

        Map<String, Object> args = new Map<String, Object>();
        args.put('input', input);
        args.put('output', output);

        IPGiactController ipController = new IPGiactController();

        Test.startTest();
            objReturned = ipController.call(action, args);
            Assert.areEqual(true, objReturned);
        Test.stopTest();
        }
    }

    @isTest
     /*Method to test callCheckYellowColorAlertMessage*/
    public static void callCheckYellowColorAlertMessageTest(){
        
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> argumentsList = new List<Object>();
        argumentsList.add('102');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',argumentsList);

        Map<String, Object> output = new Map<String, Object>();

        Map<String, Object> args = new Map<String, Object>();
        args.put('input', input);
        args.put('output', output);

        IPGiactController ipController = new IPGiactController();

        Test.startTest();
            objReturned = ipController.call(action, args);
            Assert.areEqual(true, objReturned);
        Test.stopTest();
        }
    }

    @isTest
    /*Method to test callCheckNoColorAlertMessage*/
    public static void callCheckNoColorAlertMessageTest(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> argumentsList = new List<Object>();
        argumentsList.add('999999');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',argumentsList);

        Map<String, Object> output = new Map<String, Object>();

        Map<String, Object> args = new Map<String, Object>();
        args.put('input', input);
        args.put('output', output);

        IPGiactController ipController = new IPGiactController();

        Test.startTest();
            objReturned = ipController.call(action, args);
            Assert.areEqual(true, objReturned);
        Test.stopTest();
        }
    }
}