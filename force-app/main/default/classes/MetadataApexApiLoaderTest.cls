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

       static void setup() {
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
    static void testmigrateAsIsWithObjCreation() {
     
            MetadataApexApiLoader controller = new MetadataApexApiLoader();
            controller.getMdDeployStatus();
            controller.getCallback();
            
    }
}