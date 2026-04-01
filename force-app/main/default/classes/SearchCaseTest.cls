@isTest
private class SearchCaseTest {
    @isTest
    static void testcaseSearchGuest() {
        CaseStatus__c cs = DataFactoryTest.createCaseStatus();
        SearchCase.caseSearchGuest('00001234','Test','success');
       }
    
     @isTest
    static void testcaseSearchGuest1() {
        SearchCase.caseSearchGuest('00001235','Test123','success');
       }
    
    @isTest
    static void testcaseSearchGuest2() {
         CaseStatus__c cs = DataFactoryTest.createCaseStatus1();
        SearchCase.caseSearchGuest('000005239','Test0523','success');
    }
}