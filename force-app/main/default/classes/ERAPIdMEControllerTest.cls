@isTest
public with sharing class ERAPIdMEControllerTest {
    
    @isTest
    public static void invokeMethodTest(){
        ERAPIdMEController controller = new ERAPIdMEController();
        Map<String,Object> input = new Map<String,Object>();
        input.put('responseCode','12345');
        system.assertNotEquals(null,input);
        Map<String,Object> output = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('POST'));
            controller.invokeMethod('callIdME', input, output, options);
        Test.stopTest();
    }

    // @isTest
    // public static void invokeMethodTestError(){
    //     ERAPIdMEController controller = new ERAPIdMEController();
    //     Map<String,Object> input = new Map<String,Object>();
    //     input.put('responseCode','12345');
    //     Map<String,Object> output = new Map<String,Object>();
    //     Map<String,Object> options = new Map<String,Object>();

    //     Test.startTest();
    //         Test.setMock(HttpCalloutMock.class, new MockERAPIdMEController('ERROR'));
    //         controller.invokeMethod('callIdME', input, output, options);

    //     Test.stopTest();
    // }
}