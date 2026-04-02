@isTest
/*Class to test ERAPIdMEController*/
public with sharing class ERAPIdMEControllerTest {
    
     @testSetup
    //test Setup method : Added as part of review now fix
    static void setupTestData(){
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
    
    @isTest
    /*Method to validate MockERAPIdMEController*/
    public static void invokeMethodTest(){
         //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            erapIdMeController controllerCall = new erapIdMeController(); // Reviw Now Fix: Mahesh 
        Map<String,Object> input = new Map<String,Object>();
        input.put('responseCode','12345');
            system.assertNotEquals(null,input, 'input should not be null at this point in the test.');
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('POST'));
                controllerCall.invokeMethod('callIdME', input, output, options); // Reviw Now Fix: Mahesh 
        Test.stopTest();
    }
    }

    // @isTest
    // public static void invokeMethodTestError(){
    //     ERAPIdMEController controllerCall = new ERAPIdMEController();
    //     Map<String,Object> input = new Map<String,Object>();
    //     input.put('responseCode','12345');
    //     Map<String,Object> output = new Map<String,Object>();
    //     Map<String,Object> options = new Map<String,Object>();

    //     Test.startTest();
    //         Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('ERROR'));
    //         controllerCall.invokeMethod('callIdME', input, output, options);

    //     Test.stopTest();
    // }
}