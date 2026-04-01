/*
*********************************************************
Apex Class Name    : CaseTriggerHandler
Created Date       : May 12, 2023
@description       : This is class is used to build Case Trigger business rules
@author            : Eduardo Marques
Modification Log:
Ver   Date         Author                               Modification
1.0   05-12-2023   Sriramreddy Mettu                      Initial Version
*********************************************************
*/
public with sharing class CaseTriggerHandler {

           /*
    *********************************************************
    @Method Name    : checkChangeOwner
    @author         : Eduardo Marques
    @description    : Throw error if user is not allowed to change the owner
    @param          : Map<Id,Case> mapCaseOld, Map<Id,Case> mapCaseNew
    @return         : 
    ********************************************************
    */
   public static void checkChangeOwner(Map<Id,Case> mapCaseOld, Map<Id,Case> mapCaseNew){
        if(mapCaseNew.size() > 1){
            if(!isAllowToChangeOwnerListView()){
                for(Case varNewCase : mapCaseNew.values()){
                    if(varNewCase.OwnerId != mapCaseOld.get(varNewCase.Id).Id && (varNewCase.ID_me_Verification__c == mapCaseOld.get(varNewCase.Id).ID_me_Verification__c)){
                        varNewCase.addError(Label.ChangeOwnerButtonStop);
                    }
                }
            }
        }
   }

       /*
    *********************************************************
    @Method Name    : isAllowToChangeOwnerListView
    @author         : Eduardo Marques
    @description    : check if user is allow to change list view
    @param          :
    @return         : Boolean
    ********************************************************
    */
   private static Boolean isAllowToChangeOwnerListView(){
    
       set<id> setProfileIds = new set<id>();
      
       for(Profile profilesPermitted: [SELECT Id FROM Profile WHERE Name IN ('System Administrator', 'Integration Job','Integration Job Pallium') ])
       {
           setProfileIds.add(profilesPermitted.Id);
       }     
       
        
        List<PermissionSetAssignment> lstPermissionsetCuerrentUser = [SELECT PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId =:UserInfo.getUserId() AND PermissionSet.Name IN ('Business_Administrator', 'Supervisor') LIMIT 50000];
        
        
        if(FeatureManagement.checkPermission('Accounting_Seed_Custom_Permission'))
           return true;
       
        //profile check
        if(setProfileIds.contains(UserInfo.getProfileId())){
            return true;
        }
        // permissionset check
        if(lstPermissionsetCuerrentUser != null  && lstPermissionsetCuerrentUser.size() > 0){
            return true;
        }
        return false;
   }
}