@isTest
public class ReferralTriggerHandlerTest {
    @isTest
    static void testIsExecutingFlag() {
        // By default, isExecuting should be false
        System.assertEquals(false, ReferralTriggerHandler.isExecuting, 'isExecuting should be false by default');

        // Set to true and check
        ReferralTriggerHandler.isExecuting = true;
        System.assertEquals(true, ReferralTriggerHandler.isExecuting, 'isExecuting should be true after setting');

        // Reset to false and check
        ReferralTriggerHandler.isExecuting = false;
        System.assertEquals(false, ReferralTriggerHandler.isExecuting, 'isExecuting should be false after resetting');
    }
}