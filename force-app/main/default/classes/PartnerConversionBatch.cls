/** @description Batch class to convert community users to partner users */
public with sharing class PartnerConversionBatch implements Database.Batchable<sObject>{
    /** @description Returns query locator for active portal users */
    public Database.QueryLocator start(Database.BatchableContext BC){   
        return Database.getQueryLocator([SELECT Alias, CommunityNickname, ContactId, Email, EmailEncodingKey, FirstName, LanguageLocaleKey, LastName, LocaleSidKey, ProfileId, Username, IsPartner, EA_Diversion_User__c, User_Type__c, EA_Regions__c, NewHomebaseAppPermission__c, Is_Mass_Gov_Advocate__c, TimeZoneSidKey, AccountId
        FROM User
        WHERE Profile.Name = 'Delegate Customer Community Plus User'
        AND IsActive = true
        AND IsPortalEnabled = true]);  
          
    }
  
     /** @description Converts users to partner profile and assigns permission sets */
     public void execute(Database.BatchableContext BC, List<User> scope){
          
        // retrieve MA Partner Delegate Minimum Access
        Id maPartnerDelegateId = [SELECT Id FROM Profile WHERE Name = 'MA Partner Delegate Minimum Access'].Id;



        // check public group logic

        // collections to update/insert
        List<Id> lstAccountId = new List<Id>();
        List<User> usersToCreate = new List<User>();
        List<User> usersToDeactivate = new List<User>();
        List<Account> lstAccountsPartnerToConvert = new List<Account>();

        for(User varUser : scope){
            //new users
            //IsPartner = true and Is_Mass_Gov_Advocate__c = varUser.Is_Mass_Gov_Advocate__c not writable
            User partnerUser = new User(Alias  = varUser.Alias, CommunityNickname = varUser.CommunityNickname + '012Partner', ContactId = varUser.ContactId, Email = varUser.Email, EmailEncodingKey = varUser.EmailEncodingKey, FirstName = varUser.FirstName, LanguageLocaleKey = varUser.LanguageLocaleKey, LastName = varUser.LastName, LocaleSidKey = varUser.LocaleSidKey, ProfileId = maPartnerDelegateId, TimeZoneSidKey = varUser.TimeZoneSidKey, Username = varUser.Username, EA_Diversion_User__c = varUser.EA_Diversion_User__c, User_Type__c = varUser.User_Type__c, EA_Regions__c = varUser.EA_Regions__c, NewHomebaseAppPermission__c = varUser.NewHomebaseAppPermission__c);


            
            // existing users
            varUser.IsPortalEnabled = false;
            varUser.IsActive = false;
            varUser.Username =  '_' + varUser.Username + '_invalid' + Math.random()*10;
            varUser.CommunityNickname =   '_' + varUser.CommunityNickname + '_invalid' + Math.random()*10;



            lstAccountId.add(varUser.AccountId);
            usersToCreate.add(partnerUser);
            usersToDeactivate.add(varUser);
        }

        // accounts to convert tp Partner
        for(Account varAccount : [SELECT Id FROM Account WHERE Id IN :lstAccountId]){
            varAccount.IsPartner = true;
            lstAccountsPartnerToConvert.add(varAccount);
        }
        
        Savepoint sp = Database.setSavepoint();

        try{
            //update usersToDeactivate;

            //update lstAccountsPartnerToConvert;

            //insert usersToCreate;

            // permission set ids
            Id delegatePartnerId = [SELECT Id FROM PermissionSet WHERE Name = 'Delegate_Partner'].Id;
            Id eaDelegatePartnerAssessmentId = [SELECT Id FROM PermissionSet WHERE Name = 'EA_Assessment_Partner_Permission'].Id;
            List<PermissionSetAssignment> delegatePartnerAssignment = new List<PermissionSetAssignment>();
            List<PermissionSetAssignment> eaDelegatePartnerAssignment = new List<PermissionSetAssignment>();

            for(User inserterdUser : usersToCreate){
                    if(inserterdUser.EA_Diversion_User__c){
                    PermissionSetAssignment varPermissionSetAssignment = new PermissionSetAssignment(AssigneeId = inserterdUser.Id, PermissionSetId = eaDelegatePartnerAssessmentId);
                    eaDelegatePartnerAssignment.add(varPermissionSetAssignment);
                }
                    PermissionSetAssignment varPermissionSetAssignmentDelegate = new PermissionSetAssignment(AssigneeId = inserterdUser.Id, PermissionSetId = delegatePartnerId);
                    delegatePartnerAssignment.add(varPermissionSetAssignmentDelegate);
            }

            //insert eaDelegatePartnerAssignment;
            //insert delegatePartnerAssignment;

        } catch(Exception ex){
            CreateLogMessage.logMessageRecord('PartnerConversionBatch', 'Execute', ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');            Database.rollback(sp);
            Database.rollback(sp);            
            Database.releaseSavepoint(sp);
        }



     }
  
     /** @description Batch finish callback */
     public void finish(Database.BatchableContext BC){
     }
}