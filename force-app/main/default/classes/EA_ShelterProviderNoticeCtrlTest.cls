@isTest(seeAllData = false)
public class EA_ShelterProviderNoticeCtrlTest {

    @testSetup
    static void setup() {
        // Create a test system administrator user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(
            Alias = 'standt', 
            Email = 'standarduser2222@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id, 
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUserName
        );
        insert u;
        List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Staff','EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
        for(PermissionSet perm:psg){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = u.id));
        }
        insert lisPerm;
         System.runAs(u) {
            // Create a test Case with a specific RecordType
            Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();//Fixed by Satyam on 02/04/2025 as a part of review now rule:getRecordTypeInfosByDeveloperName() should be used instead of getRecordTypeInfosByName().
            
            
            Case testCase = new Case(
                Status = 'Submitted',
                RecordTypeId = recordTypeId
            );
            insert testCase;
            
            
            // Create test Contacts
            List<Contact> contactList = new List<Contact>{
                new Contact(
                    LastName = 'Doe',
                    Case__c = testCase.Id,
                    Contact_Type__c = 'Household',
                    Birthdate = Date.newInstance(1990, 1, 1),
                    SSN__c = '1234567890',
                    Contact_Gender__c = 'Woman (Girl, if child)',
                    EA_RelationshipToHeadOfHousehold__c = 'Other Family Member'
                )
                    };
                        insert contactList;
            
             testCase.Renters_Contact__c = contactList[0].Id;
             testCase.ContactId = contactList[0].Id;
             update testCase;

             // Create a test Assessment record
            Assessment testAssessment1 = new Assessment(
                Name = 'Test Assessment1',
                AssessmentStatus = 'In Progress',
                EA_ChildAssessmentCaseNumber__c = testCase.Id,
                EA_ChildAssessmentContactNumber__c = contactList[0].Id,
                EA_AccommodationPending__c = 'Yes',
                EA_AccommodationPendingExplanation__c = 'Testing',
                EA_RequestedAccommodation__c ='I need a unit with special features;I need to be in a shelter where I do not share space with families.;I need to live near a certain area or location due to a disability.;I take medication that must be kept cold.;Other accommodation'
            );
            insert testAssessment1;
        }
    }
    
    @isTest
    public static void testNotice() {
        Case c = [Select Id From Case Limit 1];
        Boolean val;
        Test.startTest();
            EA_ShelterProviderNoticeCtrl ctrl = new EA_ShelterProviderNoticeCtrl();
            ctrl.caseId = c.Id;
            
            val = ctrl.getHasContent();
        Test.stopTest();
        System.assertNotEquals(false, val);
    }
    
}