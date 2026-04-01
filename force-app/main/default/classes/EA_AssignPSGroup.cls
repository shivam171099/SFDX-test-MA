/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_AssignPSGroup
* @DESCRIPTION  :  Assign EA_Shelter_Appliacation_permission permission set
* @AUTHOR       :  
* @DATE         :  
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
------------------- Added as part of review now fix:Sunitha 
*/
global with sharing class EA_AssignPSGroup implements Database.Batchable<sObject>{
   /*returns a QueryLocator for records to process - Added as part of review now fix:Sunitha*/
   global Database.QueryLocator start(Database.BatchableContext bc){
       if(Test.isRunningTest()){
            return Database.getQueryLocator([SELECT Id,Username,Profile.Name FROM User WHERE IsActive = true AND Profile.Name IN ('MA Housing Customer Community','Delegate Customer Community Plus User','MA Housing Customer Community Member') AND Id NOT IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSetGroup.DeveloperName = 'EA_Shelter_Appliacation_permission') LIMIT 200]);
       }
       else{
           return Database.getQueryLocator([SELECT Id,Username,Profile.Name FROM User WHERE IsActive = true AND Profile.Name IN ('MA Housing Customer Community','Delegate Customer Community Plus User','MA Housing Customer Community Member') AND Id NOT IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSetGroup.DeveloperName = 'EA_Shelter_Appliacation_permission')]);
       }
       
   }
 /*Assign the Permission Set Group to users. - Added as part of review now fix:Sunitha*/
   global void execute(Database.BatchableContext bc, List<User> Users){
       PermissionSetGroup psg = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'EA_Shelter_Appliacation_permission' LIMIT 1];
        // Create PermissionSetAssignment records to assign the Permission Set Group to users
        List<PermissionSetAssignment> assignments = new List<PermissionSetAssignment>();
        for(User userDetails : Users) {
            PermissionSetAssignment assignment = new PermissionSetAssignment(
            AssigneeId = userDetails.Id,
            PermissionSetGroupId = psg.Id
        );
        assignments.add(assignment);
        }
        
       if(!assignments.isEmpty()){
           insert assignments;
       }
        
   }
  /*finish method - Added as part of review now fix:Sunitha*/
   global void finish(Database.BatchableContext bc){
		   
        
   }

}