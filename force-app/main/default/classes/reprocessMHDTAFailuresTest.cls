@isTest
/*Class to test reprocessMHDTAFailures*/

//Updated Class names to comply with a naming convention.
public class ReprocessMHDTAFailuresTest {
    
   
   //test Setup method : Added as part of review now fix
   @testSetup static void setupTestData(){
       
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
       
       System.runAs(testUser){
            List<Contact> conList = new List<Contact>();
            List<Case> caseList = new List<Case>();
            
            Contact con1 = new Contact(FirstName='Cristian',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.newInstance(2015, 06, 14),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
            insert con1;
            
            // create a  record to attach it to a ContentVersion record
            Case cs1 = new Case();   
            cs1.Renters_Contact__c = con1.Id;
            cs1.Origin = 'Web';
            cs1.Paid_To__c = 'Landlord';
            cs1.status= 'Draft';
            cs1.city__c = 'Acton';
            caseList.add(cs1);        
            
            
            // create a  record to attach it to a ContentVersion record
            Case cs2 = new Case();   
            cs2.Renters_Contact__c = con1.Id;
            cs2.Origin = 'Web';
            cs2.Paid_To__c = 'Landlord';
            cs2.status= 'Draft';
            cs2.city__c = 'Acton';
            caseList.add(cs2);
            
            // create a  record to attach it to a ContentVersion record
            Case cs3 = new Case();   
            cs3.Renters_Contact__c = con1.Id;
            cs3.Origin = 'Web';
            cs3.Paid_To__c = 'Landlord';
            cs3.status= 'Draft';
            cs3.city__c = 'Acton';
            caseList.add(cs3);
            
            insert(caseList);
            
            Contact con2 = new Contact(Case__c = cs2.Id,Relationship__c ='Spouse', FirstName='Cristian2',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.today().addYears(-15),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',Race__c = 'White',Do_Not_Have_SSN__c = false);        
            Contact con3 = new Contact(Case__c = cs3.Id,FirstName='Cristian3',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.today().addYears(-15),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino', Relationship__c = 'Spouse',Race__c = 'White',Do_Not_Have_SSN__c = false);
            Contact con4 = new Contact(Case__c = cs3.Id,Relationship__c ='Spouse',FirstName='Cristian4',LastName='Dominguez',MailingStreet='55 Massachusetts Avenue',MailingState='MA',MailingCity='Cambridge',MailingPostalCode='02142', Birthdate=Date.today().addYears(-15),Contact_Type__c  = 'Household', SSN__c = '132465798', Contact_Gender__c = 'Man (Boy, if child)', Ethnicity__c = 'Hispanic/Latino',Race__c = 'White',Do_Not_Have_SSN__c = false);
            
            conList.add(con2);
            conList.add(con3);
            conList.add(con4);
            insert conList;
       }
    }
       /*Method to validate reprocess MHDTA Failures contact*/
    @isTest
       public static void testReprocessMHDTAFailures(){
        //Used System.runAs to run test class as part of Review Now fix
        User testUser = [select id,name,email,UserRoleId from user where Email = 'standarduser@testorg.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Exception unexpectedException; // Mahesh:ReviewNow Changes
            try{
            reprocessMHDTAFailures obj = new reprocessMHDTAFailures('Renters_Contact__c != null');
            DataBase.executeBatch(obj);
            }catch(Exception e){
                unexpectedException = e;
            }
            Test.stopTest();
            
            // Mahesh:ReviewNow Chnages for assertion 
            Assert.areEqual(null, unexpectedException);
        }
    }
}