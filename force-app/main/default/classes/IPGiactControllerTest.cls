@isTest
public class IPGiactControllerTest {
    
    @isTest
    public static void callCheckRedColorAlertMessageTest(){
        
        
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> arguments = new List<Object>();
        arguments.add('108');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',arguments);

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

    @isTest
    public static void callCheckGreenColorAlertMessageTest(){
        
        
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> arguments = new List<Object>();
        arguments.add('101');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',arguments);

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

    @isTest
    public static void callCheckYellowColorAlertMessageTest(){
        
        
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> arguments = new List<Object>();
        arguments.add('102');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',arguments);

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

    @isTest
    public static void callCheckNoColorAlertMessageTest(){
        
        
        Object objReturned;
        String action = 'checkColorAlertMessage';

        List<Object> arguments = new List<Object>();
        arguments.add('999999');
        
        Map<String, Object> input = new Map<String, Object>();
        input.put('arguments',arguments);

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