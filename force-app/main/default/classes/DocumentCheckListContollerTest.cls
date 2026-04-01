/*
------------------------------------------------------------------------------------------------------------------------------
 
* @NAME         :   DocumentCheckListContollerTest
* @DESCRIPTION  :   Test Class for DocumentCheckListContoller
* @AUTHOR       :   Muskan Samal
* @DATE         :   10/09/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class DocumentCheckListContollerTest {
    @testSetup 
    /*setup data to validate DocumentCheckListContoller*/
    static void setupData() {
        //User adminProfile = [Select Id From User Where Profile.Name  = 'System Administrator' Limit 1 ];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        //List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Staff','EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
       // added as part of review now- sunitha
        for(PermissionSet perm:[select Id from PermissionSet where Name in ('EA_Staff','EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')]){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = testUser.id));
        }
        insert lisPerm;
        System.runAs(testUser) {
            
            
            Id caseRecTypeId1 = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            Case newCase = new Case();
            newCase.Languages__c = 'ht';
            newCase.RecordTypeId=caseRecTypeId1;
            insert newCase;
            List<Case_Checklist_Item__c> checkLis1 = new List<Case_Checklist_Item__c>();
            for(Verification_Checklist__mdt item:[SELECT Id,Checklist_Item__c,Record_Type__c,Sequence__c FROM Verification_Checklist__mdt Where Record_Type__c ='EA Family Shelter']){
                Case_Checklist_Item__c checkList1 = new Case_Checklist_Item__c();
                checkList1.Checklist_Item_Name__c = String.ValueOf(item.Checklist_Item__c);
                checkList1.Case__c = newCase.id;
                checkList1.Status__c = 'Rejected/Missing';
                checkList1.EA_Sequence_Number__c = Integer.ValueOf(item.Sequence__c);
                checkLis1.add(checkList1);
            }
            insert checkLis1;
            
            Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Appeal').getRecordTypeId();
            Case cs = new Case();
            cs.Paid_To__c = 'Landlord';
            cs.status= 'Draft';
            cs.Application_Type__c='Tenant';
            cs.RecordTypeId=caseTypeId;
            cs.ParentId = newCase.id;
            cs.EA_Whatareyouappealing__c  = 'Reasonable Accommodation Appeal';
            insert cs;
            List<Case_Checklist_Item__c> checkLis = new List<Case_Checklist_Item__c>();
            for(integer i=0;i<5;i++){
                Case_Checklist_Item__c checkList = new Case_Checklist_Item__c();
                checkList.Checklist_Item_Name__c = 'test checklist'+i;
                checkList.Case__c = cs.id;
                checkLis.add(checkList);
            }     
            insert checkLis;
            Case newCase1 = new Case();
            newCase1.Languages__c = 'es';
            newCase1.RecordTypeId=caseRecTypeId1;
            insert newCase1;
            List<Case_Checklist_Item__c> checkLis2 = new List<Case_Checklist_Item__c>();
            for(Verification_Checklist__mdt item:[SELECT Id,Checklist_Item__c,Record_Type__c,Sequence__c FROM Verification_Checklist__mdt Where Record_Type__c ='EA Family Shelter']){
                Case_Checklist_Item__c checkList2 = new Case_Checklist_Item__c();
                checkList2.Checklist_Item_Name__c = String.ValueOf(item.Checklist_Item__c);
                checkList2.Case__c = newCase.id;
                checkList2.Status__c = 'Rejected/Missing';
                checkList2.EA_Sequence_Number__c = Integer.ValueOf(item.Sequence__c);
                checkLis2.add(checkList2);
            }
            insert checkLis2;
            
            Id caseRecTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('EA_Family_Shelter').getRecordTypeId();
            // Create test cases for different languages
            
            List<Case> casesToInsert = new List<Case>{
                new Case(RecordTypeId = caseRecTypeId, Languages__c = 'ht'),
                    new Case(RecordTypeId = caseRecTypeId, Languages__c = 'es'),
                    new Case(RecordTypeId = caseRecTypeId, Languages__c = 'pt_PT'),
                    new Case(RecordTypeId = caseRecTypeId, Languages__c = 'pt_BR')
                    };
                        insert casesToInsert;
            
            // Create checklist items for each test case
            List<Case_Checklist_Item__c> checklistItems = new List<Case_Checklist_Item__c>();
            for (Case c : casesToInsert) {
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Identity (State Issued driver’s license, birth certificates, passport, etc. )',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 1,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Familial Relationship (Birth certificates, custody paperwork, estimated due date letter, etc)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 2,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Guardianship and/or custody (Child protection agency document or court records)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 3,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Pregnancy (letter, email, or record from a medical provider showing the pregnancy due date)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 4,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Earned Income (paystubs indicating gross income received in the 30 days prior to the date on this notice, statement from employer on company letterhead indicating gross income received in the 30 days prior to the date on this notice)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 5,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Unearned Income (Benefit award letter, payment document or check copy, statement from payment agency, pension award letters (Retirement, Survivors, RSDI), SSI, unemployment Benefits, Worker’s Compensation, Veterans Benefits, support/alimony)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 6,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Reason Not Employed with last work date (Proof of income loss in past 90 days (Layoff notice, dismissal letter, unemployment registration or claim status) or Proof of inability to work due to physical / mental condition (Doctor’s letter))',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 7,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Most current Bank statement (Current bank statement from a bank or financial institution for all checking, savings, Certificate of Deposits or IRA’s)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 8,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Vehicle (Vehicle registration, vehicle title, written estimate of the vehicle’s fair market value from a licensed dealer)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 9,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Other Assets and Financial Holdings (Documents showing the value of the assets. (Pension, Keogh, 401k, other pension funds, property, real estate)))',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 10,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Immigration Status (U.S. issued passport, green card, documentation that U.S. is aware of the person’s presence and not trying to make them leave)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 11,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Social Security Number (Copy of Social Security Card or show proof that you have applied for a Social Security Number)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 12,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of MA Residency (MassHealth registration, voter or school registration, and/or any Massachusetts ID, etc. )',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 13,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Address History (Complete address history for the past 3 years indicating where the family lived, rented, stayed, or slept. Must include address, dates, primary tenant’s name, phone number, & relationship to applicant & reason no longer staying there.)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 14,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Condemnation (Documents from Code Enforcement indicating the apartment has been condemned, or other accepted document)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 15,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Eviction (All eviction documents including the Notice to Quit, summons to court, all judgments, all agreements, all motions, execution and 48 hour notice. Condemnation – Documents from Code Enforcement indicating the apartment has been condemned)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 16,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Proof of Unauthorized Guests (Letter from the primary tenant containing the name, address, phone number and why you are unable to stay with them and a Notice to Quit issued to the primary tenant for unauthorized guests.)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 17,
                    Status__c = 'Rejected/Missing'
                ));
                
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Domestic Violence (Medical documentation of injuries; Reports from licensed therapist, counselor, domestic violence professional, or clergy; Police or Court reports; restraining order; attorney letter; or entering a domestic violence victims’ shelter)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 18,
                    Status__c = 'Rejected/Missing'
                ));
                checklistItems.add(new Case_Checklist_Item__c(
                    Checklist_Item_Name__c = 'Other (HC to define during application processing)',
                    Case__c = c.Id,
                    EA_Sequence_Number__c = 19,
                    Status__c = 'Rejected/Missing'
                ));
                
            }
            insert checklistItems;
            
            // Create test cases with different languages for testing getTranslateMissingIdDocChecklist method
            Case caseEnglish = new Case(
                RecordTypeId = caseRecTypeId,
                Status = 'Submitted',
                Languages__c = 'en_US' // English language
            );
            
            Case caseSpanish = new Case(
                RecordTypeId = caseRecTypeId,
                Status = 'Submitted',
                Languages__c = 'es' // Spanish language
            );
            
            Case caseHaitian = new Case(
                RecordTypeId = caseRecTypeId,
                Status = 'Submitted',
                Languages__c = 'ht' // Haitian language
            );
            
            insert new List<Case>{caseEnglish, caseSpanish, caseHaitian};
                
                // Create test Checklist Items for each Case
                List<Case_Checklist_Item__c> checklistItem = new List<Case_Checklist_Item__c>();
            checklistItem.add(new Case_Checklist_Item__c(
                Case__c = caseEnglish.Id,
                Status__c = 'Rejected/Missing',
                Checklist_Item_Name__c = 'Proof of Identity (State Issued driver’s license, birth certificates, passport, etc. )',
                EA_Sequence_Number__c = 1
            ));
            checklistItem.add(new Case_Checklist_Item__c(
                Case__c = caseSpanish.Id,
                Status__c = 'Rejected/Missing',
                Checklist_Item_Name__c = 'Proof of Identity (State Issued driver’s license, birth certificates, passport, etc. )',
                EA_Sequence_Number__c = 1
            ));
            checklistItem.add(new Case_Checklist_Item__c(
                Case__c = caseHaitian.Id,
                Status__c = 'Rejected/Missing',
                Checklist_Item_Name__c = 'Proof of Familial Relationship (Birth certificates, custody paperwork, estimated due date letter, etc)',
                EA_Sequence_Number__c = 2
            ));
            insert checklistItem;
            
        }
    }
    @isTest
    /*Method to test DocumentCheckList*/
    static void testDocumentCheckList(){
        user usr = [select id,UserRoleId,Email from User where Email='standardusr@testorg.com' Limit 1 ];
        
        System.runAs(usr) {
            test.startTest();
            case cs = [select id,status from case where EA_Whatareyouappealing__c  = 'Reasonable Accommodation Appeal' limit 1];
            List<Case_Checklist_Item__c> caseChecklist =  [select id,Checklist_Item_Name__c,case__c from Case_Checklist_Item__c LIMIT 4];
            documentCheckListContoller doc= new documentCheckListContoller();
            doc.caseId = cs.id;
            caseChecklist = doc.DocumentCheckList;
            system.assertEquals('Draft', cs.Status, 'Expected case status to be Draft but was');
            Test.stopTest();
        }
    }
    
    //Test Method for DocCheckListForMissingID
        @isTest
    static void testDocCheckListForMissingID() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standardusr@testorg.com' LIMIT 1];
        
        System.runAs(usr) {
            Test.startTest();
            Case cs = [SELECT Id, Status FROM Case where EA_Whatareyouappealing__c  = 'Reasonable Accommodation Appeal' LIMIT 1];
            documentCheckListContoller doc = new documentCheckListContoller();
            doc.caseId = cs.Id;
            List<String> caseChecklist = doc.DocCheckListForMissingID;
            System.assertNotEquals(null, caseChecklist, 'Expected caseChecklist to be not null, but it was null.');
            for (String item : caseChecklist) {
                System.assert(item.contains('Proof of Familial Relationship') || item.contains('Proof of Identity'), 'Item must contain either "Proof of Familial Relationship" or "Proof of Identity" ');
            }
            Test.stopTest();
        }
    }
    
    @isTest
    /*method to test GetTranslateMissingIdDocChecklist*/
    static void testGetTranslateMissingIdDocChecklist() {
        // Retrieve the test user
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standardusr@testorg.com' LIMIT 1];
        
        System.runAs(usr) {
            // Start test context
            Test.startTest();

            // Retrieve all test cases
            List<Case> testCases = [SELECT Id, Languages__c FROM Case];
            System.assert(!testCases.isEmpty(), 'Test cases should have been created.');
            
            // Retrieve test Checklist Items
            List<Case_Checklist_Item__c> testChecklistItems = [SELECT Id, Checklist_Item_Name__c, Case__r.Languages__c FROM Case_Checklist_Item__c];
            System.assert(!testChecklistItems.isEmpty(), 'Test checklist items should have been created.');
            
            // Create an instance of the controller and test for each language
            for (Case testCase : testCases) {
                documentCheckListContoller controllerCall = new documentCheckListContoller();
                controllerCall.caseId = testCase.Id;
                
                // Invoke the method
                List<String> translatedChecklist = controllerCall.getTranslateMissingIdDocChecklist();
            }
            
            Test.stopTest();
        }
    }
    
    @isTest
    /*Method to test RejectedDocumentChecklist*/
    static void testRejectedDocumentChecklist() {
        User usr = [SELECT Id, UserRoleId, Email FROM User WHERE Email = 'standardusr@testorg.com' LIMIT 1];
        System.runAs(usr) {
            Test.startTest();
            
            // Test for Haitian Creole (ht)
            Case caseHt = [SELECT Id FROM Case WHERE Languages__c = 'ht' LIMIT 1];
            documentCheckListContoller handlerHt = new documentCheckListContoller();
            handlerHt.caseId = caseHt.Id;
            List<String> translatedCheckListHt = handlerHt.RejectedDocumentChecklist;
            System.assert(translatedCheckListHt.contains('1. Prèv Idantite pou Lisans chofè, sètifika nesans, dosye tribinal, paspò, oswa lòt dokiman nou aksepte.'), 'Expected translated checklist to contain the required Haitian Creole text.');
            System.assert(translatedCheckListHt.contains('2. Prèv Relasyon pou Sètifika nesans ki montre non(yo) paran(yo), sètifika maryaj, papye divòs, papye adopsyon, oswa lòt dokiman yo aksepte.'), 'Expected translated checklist to contain the required Haitian Creole text.');
            System.assert(translatedCheckListHt.contains('3. Prèv Responsablite legal ak/oswa gad pou Dokiman ajans pwoteksyon timoun oswa dosye tribinal, oswa lòt dokiman nou aksepte'), 'Expected translated checklist to contain the required Haitian Creole text.');
            System.assert(translatedCheckListHt.contains('4. Prèv gwosès pou Deklarasyon doktè/enfimyè ou siyen ki verifye gwosès la ak dat akouchman an.'), 'Expected translated checklist to contain the required Haitian Creole text.');
            
            // Test for Spanish (es)
            Case caseEs = [SELECT Id FROM Case WHERE Languages__c = 'es' LIMIT 1];
            documentCheckListContoller handlerEs = new documentCheckListContoller();
            handlerEs.caseId = caseEs.Id;
            List<String> translatedCheckListEs = handlerEs.RejectedDocumentChecklist;
            
            
            // Test for European Portuguese (pt_PT)
            Case casePtPt = [SELECT Id FROM Case WHERE Languages__c = 'pt_PT' LIMIT 1];
            documentCheckListContoller handlerPtPt = new documentCheckListContoller();
            handlerPtPt.caseId = casePtPt.Id;
            List<String> translatedCheckListPtPt = handlerPtPt.RejectedDocumentChecklist;
            
            // Test for Brazilian Portuguese (pt_BR)
            Case casePtBr = [SELECT Id FROM Case WHERE Languages__c = 'pt_BR' LIMIT 1];
            documentCheckListContoller handlerPtBr = new documentCheckListContoller();
            handlerPtBr.caseId = casePtBr.Id;
            List<String> translatedCheckListPtBr = handlerPtBr.RejectedDocumentChecklist;
            Test.stopTest();
        }
    }
    
}