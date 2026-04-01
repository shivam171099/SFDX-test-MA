@isTest
/*Class to test ContactMatcher*/
public with sharing class ContactMatcherTest {
    
    //test Setup method : Added as part of review now fix
    @testSetup static void setupTestData(){
        
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com'
        );
        insert testUser;
        
        System.RunAs(testUser){
            // Create an Account
            Account testAcc = new Account(Name = 'New Account');
            insert testAcc;
            
            //Create Contacts
            Contact testCon = new Contact(AccountId = testAcc.Id, LastName = 'TESTLN',FirstName = 'TESTFN', IsPrimary__c =false);
            insert testCon;
            
            Contact currentCon = new Contact(AccountId = testAcc.Id, LastName = 'TESTLN', IsPrimary__c =false);
            insert currentCon;
        }
    }
    
    @IsTest
    /*Method to validate ContactMatcher*/
     private static void testMatchContact() {
       
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Account testAcc = [SELECT Id FROM Account LIMIT 1];
            Contact currentCon = [SELECT Id FROM Contact WHERE LastName = 'TESTLN' LIMIT 1];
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
    }
    @IsTest
    /*Method to test MatchContactWithException*/
    public static void testMatchContactWithException() {
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Map<String, Object> input = new Map<String, Object>();
            Map<String, Object> output = new Map<String, Object>();
            Map<String, Object> options = new Map<String, Object>();
            ContactMatcher matcher = new ContactMatcher();
            Test.startTest();
            Boolean result = matcher.invokeMethod('matchContact', input, output, options);
            Test.stopTest();
            System.assertEquals(true, result,'Result should be true.');
        }
    }
}