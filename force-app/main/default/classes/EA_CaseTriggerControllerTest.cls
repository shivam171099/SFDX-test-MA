/*
------------------------------------------------------------------------------------------------------------------------------
 
* @NAME         :  EA_CaseTriggerControllerTest 
* @DESCRIPTION  :  Test class for EA_CaseTriggerController
* @AUTHOR       :  Ashwini
* @DATE         :  04/09/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class EA_CaseTriggerControllerTest {
    @testSetup static void methodName() { 
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
        for(PermissionSet perm:psg){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = testUser.id));
        }
        insert lisPerm;
        System.runAs(testUser) {
            Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('EA Family Shelter').getRecordTypeId();
            Case oldCase = new Case();
            oldCase.RecordTypeId = caseRecordTypeId;
            oldCase.EA_ShelterAddress__City__s = 'Sandwich';
            oldCase.EA_ShelterAddress__Street__s= '123 Massachusetts 130';
            oldCase.EA_ShelterAddress__PostalCode__s='02563';
            oldCase.EA_Select_MA_City_with_2_Strongest_Ties__c ='Hatfield';
            oldCase.EA_Select_MA_City_with_Strongest_Ties__c='Cummuquid';
            oldCase.Status = 'Waitlist';
            
            insert oldCase;
            
            Case newCase = new Case();
            newCase.RecordTypeId = caseRecordTypeId;
            newCase.EA_ShelterAddress__City__s = 'Boston';
            newCase.EA_ShelterAddress__Street__s= '12 Summer Street';
            newCase.EA_ShelterAddress__PostalCode__s='02129';
            newCase.EA_Select_MA_City_with_2_Strongest_Ties__c ='Cummuquid';
            newCase.EA_Select_MA_City_with_Strongest_Ties__c='Hatfield';
            newCase.Status = 'Waitlist';
            
            insert newCase;
            
            Case caseWithNoShelterAdd = new Case();
            caseWithNoShelterAdd.RecordTypeId = caseRecordTypeId;
            caseWithNoShelterAdd.EA_ShelterAddress__City__s = null;
            caseWithNoShelterAdd.EA_ShelterAddress__Street__s= null;
            caseWithNoShelterAdd.EA_ShelterAddress__PostalCode__s=null;
            caseWithNoShelterAdd.EA_Select_MA_City_with_2_Strongest_Ties__c ='Cummuquid';
            caseWithNoShelterAdd.EA_Select_MA_City_with_Strongest_Ties__c='Hatfield';
            caseWithNoShelterAdd.Status = 'Waitlist';
            
            insert caseWithNoShelterAdd;
            
            
            
        }
        
    }
    
    @isTest static void testGetLatitudeAndLongitude() {
        
       // Map<Id,Case> oldCase =new Map<Id,Case>([Select Id,EA_ShelterAddressField__c,EA_Select_MA_City_with_Strongest_Ties__c,EA_Select_MA_City_with_2_Strongest_Ties__c FROM Case WHERE RecordType.Name = 'EA Family Shelter']);
        List<Case> newCase = [Select Id,Status,EA_ShelterAddressField__c,EA_ShelterAddress__City__s,EA_ShelterAddress__StateCode__s,EA_Select_MA_City_with_Strongest_Ties__c,EA_Select_MA_City_with_2_Strongest_Ties__c FROM Case LIMIT 1];
        Map<Id,Case> oldCase = new Map<Id,Case>([Select Id,Status,EA_ShelterAddressField__c,EA_ShelterAddress__City__s,EA_ShelterAddress__StateCode__s,EA_Select_MA_City_with_Strongest_Ties__c,EA_Select_MA_City_with_2_Strongest_Ties__c FROM Case LIMIT 1]);
        for (Case cs : newCase) {
            cs.EA_ShelterAddress__City__s = 'Boston';
            cs.EA_ShelterAddress__Street__s= '12 Summer Street';
            cs.EA_ShelterAddress__PostalCode__s='02129';
            cs.EA_Select_MA_City_with_2_Strongest_Ties__c ='Cummuquid';
            cs.EA_Select_MA_City_with_Strongest_Ties__c='Hatfield';
        }
        test.startTest();
        EA_CaseTriggerController.getLatitudeAndLongitude(oldCase,newCase);
        test.stopTest();
        Case updatedCase = [SELECT Id, EA_ShelterAddress__Latitude__s, EA_ShelterAddress__Longitude__s FROM Case WHERE Id = :newCase[0].Id];
        System.assertEquals(null, updatedCase.EA_ShelterAddress__Latitude__s);
        System.assertEquals(null, updatedCase.EA_ShelterAddress__Longitude__s);
       
    }
    
    @isTest static void testUpdateLatitudeAndLongitude(){
        List<Case> newCases = [Select Id,Status,EA_ShelterAddressField__c,EA_ShelterAddress__City__s,EA_ShelterAddress__StateCode__s,EA_Select_MA_City_with_Strongest_Ties__c,EA_Select_MA_City_with_2_Strongest_Ties__c FROM Case WHERE Status = 'Waitlist' LIMIT 1];
        set<Id> caseIds = new set<Id>();
        for(Case cs : newCases){
            caseIds.add(cs.Id);
        }
        test.startTest();
        String secondaryCommunity = newCases[0].EA_Select_MA_City_with_2_Strongest_Ties__c;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        EA_CaseTriggerController.updateLatitudeAndLongitude(caseIds);
        test.stopTest();
        Case updatedCase = [SELECT Id, EA_ShelterAddress__Latitude__s, EA_ShelterAddress__Longitude__s FROM Case WHERE Id = :newCases[0].Id];
        //System.assertNotEquals(null, updatedCase.EA_ShelterAddress__Latitude__s);
        //System.assertNotEquals(null, updatedCase.EA_ShelterAddress__Longitude__s);
        
    }
    
     @isTest static void testWithNoAddress(){
        List<Case> oldCases = [SELECT Id, EA_ShelterAddressField__c, EA_ShelterAddress__City__s, EA_ShelterAddress__Street__s, EA_ShelterAddress__StateCode__s, EA_Select_MA_City_with_Strongest_Ties__c, EA_Select_MA_City_with_2_Strongest_Ties__c FROM Case LIMIT 1];
        Map<Id, Case> caseOldMap = new Map<Id, Case>(oldCases);
        
        // Modify the new cases to simulate changes
        List<Case> newCases = new List<Case>();
        for (Case cs : oldCases) {
            Case newCase = new Case();
            newCase.Id = cs.Id;
            newCase.EA_ShelterAddress__Street__s = null;
            newCase.EA_ShelterAddress__City__s = null;  // Simulate null city
            newCase.EA_ShelterAddress__StateCode__s = null;
            newCases.add(newCase);
        }
   
        
        Test.startTest();
        EA_CaseTriggerController.getLatitudeAndLongitude(caseOldMap, newCases);
        Test.stopTest();
        Case updatedCase = [SELECT Id, EA_ShelterAddress__Latitude__s, EA_ShelterAddress__Longitude__s FROM Case WHERE Id = :newCases[0].Id];
        System.assertEquals(null, updatedCase.EA_ShelterAddress__Latitude__s);
        System.assertEquals(null, updatedCase.EA_ShelterAddress__Longitude__s);
    }
    public class MockHttpResponseGenerator implements HttpCalloutMock{
        public HTTPResponse respond(HTTPRequest req){
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"candidates":[{"formatted_address":"Hatfield, MA, USA","geometry":{"location":{"lat":42.3732554,"lng":-72.5963431},"viewport":{"northeast":{"lat":42.4231759,"lng":-72.5748248},"southwest":{"lat":42.349433,"lng":-72.671912}}},"name":"Hatfield"}],"status":"OK"}');
            return res;
        }
        
    }
    
}