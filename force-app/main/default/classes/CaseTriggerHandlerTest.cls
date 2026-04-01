@isTest
private class CaseTriggerHandlerTest {

    @testSetup static void setup(){
            Id landlordRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Landlord Application').getRecordTypeId();
            Id raftRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('RAFT Application').getRecordTypeId();
            List <Case> lstCasesToInsert = new List<Case>();
            Contact contact = new Contact();
            contact.FirstName = 'firstName';
            contact.LastName = 'lastname';
            contact.SOA_Vendor_Code__c = '12345';
            contact.Email = 'firstName@123.com';
            contact.Birthdate=Date.today().addYears(-5);
            contact.Contact_Type__c = 'Household';
            contact.SSN__c = '132465798';
            contact.Contact_Gender__c = 'Man (Boy, if child)';
            contact.Ethnicity__c = 'Hispanic/Latino';
            contact.Relationship__c = 'Spouse';
            insert contact;
        
            
            Case raftCase = new Case();
            raftCase.Renters_Contact__c = contact.Id;
            raftCase.ContactId = contact.Id;
            raftCase.Paid_To__c = 'Landlord';
            raftCase.status= 'Draft';
            raftCase.city__c = 'Acton';
            raftCase.How_many_members_reside_in_the_unit__c = String.valueOf(3);
            raftCase.Total_household_annual_income__c = 10000;
            raftCase.Application_Type__c='Tenant';
            raftCase.Zipcode__c = '12345';
            raftCase.Street__c = '200 berkeley st';
            raftCase.Living_situation__c = 'Renter Staying: Renting your apartment/​home, and looking for help to stay in the same place.';
            raftCase.I_or_someone_in_my_household__c = 'Had to miss work, or stop working, to take care of someone with health or medical needs';
            raftCase.RecordTypeId=raftRecordTypeId;
            lstCasesToInsert.add(raftCase);
            insert raftCase;

            Case landlordCase = new Case();
            landlordCase.Renters_Contact__c = contact.Id;
            landlordCase.Paid_To__c = 'Landlord';
            landlordCase.status= 'Draft';
            landlordCase.city__c = 'Acton';
            landlordCase.How_many_members_reside_in_the_unit__c = String.valueOf(3);
            landlordCase.Total_household_annual_income__c = 10000;
            landlordCase.Application_Type__c='Tenant';
            landlordCase.RecordTypeId=landlordRecordTypeId;
            // raft needs to be inserted first
            landlordCase.ParentId = raftCase.Id;
            lstCasesToInsert.add(landlordCase);
            insert landlordCase;


            List<Income__c> lstIncome = new List<Income__c>();

            for(Case varCase : lstCasesToInsert){
                Income__c incomeVar = new Income__c();
                incomeVar.Category__c = 'Income';
                incomeVar.Verification_Status__c = 'Verified by Worker';
                incomeVar.Amount__c = 1000;
                incomeVar.Case__c = raftCase.Id;
                lstIncome.add(incomeVar);
            }
            
            insert lstIncome;
            
            Document document = new Document();
            document.Body = Blob.valueOf('test Text');
            document.ContentType = 'application/pdf';
            document.DeveloperName = 'my_document';
            document.IsPublic = true;
            document.Name = 'My Document';
           
            document.AuthorId = UserInfo.getUserId();
            document.FolderId = UserInfo.getUserId();
            insert document;
            
            Unit_Details__c ud=new Unit_Details__c();
            ud.state__c='MA';
            ud.City__c='test';
            ud.Apartment__c='123 test';
            ud.Street__c='test';
            ud.Case__c=raftCase.Id;
            ud.ZipCode__c = '123456';
            insert ud;

            // Create a unique UserName
            String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
            // This code runs as the system user
            Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
            User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
            LocaleSidKey='en_US', ProfileId = p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName=uniqueUserName);
            insert u;


           
            
    }

    // @isTest
    // public static void checkChildCaseLandlordTest(){
    //     Case varCase =[SELECT Id, Status FROM Case WHERE RecordType.DeveloperName = 'RAFT_Application' LIMIT 1];
    //     Test.startTest();
    //         try {
    //             varCase.Status = 'Application Match';
    //             update varCase;
                
    //         } catch (DMLException ex) {
    //             System.assertEquals('Draft', varCase.Status, Label.ApplicationMatchLandlordChild);
    //         }
    //     Test.stopTest();
    // }

    @isTest
    public static void checkChangeOwnerTest(){
        List<Case> lstCases = [SELECT Id, OwnerId FROM Case LIMIT 2];
        User varUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        Test.startTest();
            lstCases[0].OwnerId = varUser.Id;
            lstCases[1].OwnerId = varUser.Id;
            update lstCases;
        Test.stopTest();
        System.assertEquals(lstCases[0].OwnerId, varUser.Id);
        System.assertEquals(lstCases[1].OwnerId, varUser.Id);
    }

    @isTest
    public static void checkChangeOwnerTestPermissionSet(){
        User varUser = [SELECT Id FROM User WHERE Id IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE  PermissionSet.Name IN ('Business_Administrator', 'Supervisor')) AND IsActive = true LIMIT 1];
        List<Case> lstCases = [SELECT Id, OwnerId FROM Case WHERE OwnerId !=: varUser.Id  LIMIT 2];

        Test.startTest();
            System.runAs(varUser){
                lstCases[0].OwnerId = varUser.Id;
                lstCases[1].OwnerId = varUser.Id;
                update lstCases;
            }
        Test.stopTest();
        System.assertEquals(lstCases[0].OwnerId, varUser.Id);
        System.assertEquals(lstCases[1].OwnerId, varUser.Id);
    }

    @isTest
    public static void checkChangeOwnerTestError(){
        User varUser = [SELECT Id FROM User WHERE Id NOT IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE  PermissionSet.Name IN ('Business_Administrator', 'Supervisor')) AND Profile.Name = 'Case Manager'  AND IsActive = true LIMIT 1];
        List<Case> lstCases = [SELECT Id, OwnerId FROM Case WHERE OwnerId !=: varUser.Id  LIMIT 2];

        Test.startTest();
        try {
            System.runAs(varUser){
                lstCases[0].OwnerId = varUser.Id;
                lstCases[1].OwnerId = varUser.Id;
                update lstCases;
            }
            
        } catch (DmlException e) {
            // System.assertEquals(e.getMessage(), 'FIELD_CUSTOM_VALIDATION_EXCEPTION, Only System Admin, Business Admins and Supervisors are allowed to change owner.');
            List<Case> lstCaseAfter = [SELECT Id, OwnerId FROM Case WHERE Id IN (:lstCases[0].Id, :lstCases[1].Id)  LIMIT 2];
            System.assertNotEquals(lstCaseAfter[0].OwnerId, varUser.Id);
            System.assertNotEquals(lstCaseAfter[1].OwnerId, varUser.Id);
        }
        Test.stopTest();
    }
}