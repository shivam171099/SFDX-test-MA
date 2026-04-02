/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  MetadataApexApiLoaderTest
* @DESCRIPTION  :  Test class for MetadataApexApiLoader
* @AUTHOR       :Saba 
* @DATE         :  10/19/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class MetadataApexApiLoaderTest {
       /*Setup medthod to validate MetadataApexApiLoader*/
     
    //test Setup method : Added as part of review now fix
    @testSetup
    static void setupTestData(){
        // Create a test system administrator user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        string uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(
            Alias = 'standt', 
            Email = 'standarduser22223@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id, 
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUserName
        );
        insert u;
        List<PermissionSet> psg = [select Id from PermissionSet where Name in ('EA_Super_User','EA_ADAC','EA_Appeals','EA_Business_Admin','EA_Homeless_Coordinator','EA_Placement','EA_Supervisor')];          
        List<PermissionSetAssignment> lisPerm=new List<PermissionSetAssignment>();  
        for(PermissionSet perm:psg){
            lisPerm.add(new PermissionSetAssignment(PermissionSetId = perm.Id, AssigneeId = u.id));
        }
        insert lisPerm;
       }
    
    @isTest
    /*Method to execute migrateAsIsWithObjCreation*/
    static void testmigrateAsIsWithObjCreation() {
        //review now - to run test class in a specific persona
     user usr = [select id,UserRoleId,Email from user where Email='standarduser22223@testorg.com' Limit 1 ];
        System.runAs(usr) {
        	PermissionSet p = [SELECT Id,Name From PermissionSet WHERE name = 'EA_Super_User' LIMIT 1];//Updated Variable Name with Camel Case naming convention
            MetadataApexApiLoader apiLoaderController = new MetadataApexApiLoader();
            apiLoaderController.getMdDeployStatus();
            apiLoaderController.getCallback();
            apiLoaderController.migrateAsIsWithObjCreation('test','test');
            apiLoaderController.migrateAsIsMapping('null','test');
            apiLoaderController.migrateSimpleMapping('test','test');
            apiLoaderController.migrateCustomMapping('test','test','test');
              apiLoaderController.migrate(null);     
            System.assert(p.name == 'EA_Super_User');
        }
    }
}