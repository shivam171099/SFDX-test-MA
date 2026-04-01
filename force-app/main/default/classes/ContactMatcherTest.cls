@isTest
public with sharing class ContactMatcherTest {
@IsTest
     private static void testMatchContact() {
        
        Account testAcc = new Account(Name = 'New Account');
        insert testAcc;
        Contact testCon = new Contact(AccountId = testAcc.Id, LastName = 'TESTLN',FirstName = 'TESTFN', IsPrimary__c =false);
        insert testCon;
        Contact currentCon = new Contact(AccountId = testAcc.Id, LastName = 'TESTLN', IsPrimary__c =false);
        insert currentCon;
        //Boolean isMatch;
        ContactMatcher conMatcher = new ContactMatcher();
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        input.put('FNameUpper', 'TESTFN');
        input.put('LNameUpper', 'TESTLN');
        input.put('accountId', testAcc.Id);
        input.put('isBusiness', 'false');
        input.put('currentConId', currentCon.Id);
        conMatcher.invokeMethod('matchContact',  input, output,  options);
        Boolean isMatch = (Boolean)output.get('isMatch');
        input.put('LNameUpper', 'Jena');
        conMatcher.invokeMethod('matchContact',  input, output,  options);
        isMatch = (Boolean)output.get('isMatch');
        input.put('isBusiness', 'true');
        input.put('LegalNameUpper', 'SMITH ASSOCIATION');
        conMatcher.invokeMethod('matchContact',  input, output,  options);
        isMatch = (Boolean)output.get('isMatch');
        input.put('FNameUpper', 'TESTFN');
        input.put('LNameUpper', 'TESTLN');
        input.put('MNameUpper', 'TESTLN');
        input.put('accountId', testAcc.Id);
        input.put('isBusiness', 'false');
        input.put('currentConId', currentCon.Id);
        conMatcher.invokeMethod('matchContact',  input, output,  options);
        isMatch = (Boolean)output.get('isMatch');
        input.put('FNameUpper', 'TESTFN');
        input.put('LNameUpper', 'TESTLN');
        input.put('MNameUpper', 'TESTLN');
        input.put('sufUpper', 'Suf');
        input.put('accountId', testAcc.Id);
        input.put('isBusiness', 'false');
        input.put('currentConId', currentCon.Id);
        conMatcher.invokeMethod('matchContact',  input, output,  options);
        isMatch = (Boolean)output.get('isMatch');
      
    }
    @IsTest
    public static void testMatchContactWithException() {
        
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        ContactMatcher matcher = new ContactMatcher();
        Test.startTest();
        Boolean result = matcher.invokeMethod('matchContact', input, output, options);
        Test.stopTest();
        System.assertEquals(true, result);
    }
}