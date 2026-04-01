/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  LanguagePreference
* @DESCRIPTION  :  This class allows users to change the language preference
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
public with sharing class LanguagePreference {
    @AuraEnabled
    /* 
     * Updates LanguageLocaleKey on User as per the user preference.
     * Updates Preferred_Language__c on portal contact per the user preference.
     * @return true if update is sucessfull.
	*/
    public static boolean updateLanguage (String preferredLang) {
        try{     
            if(preferredLang != null && Schema.sObjectType.User.fields.LanguageLocaleKey.isUpdateable()){
            
                User userObj = new User(id=UserInfo.getUserId()); 
                userObj.LanguageLocaleKey = preferredLang;
             
                update userObj;
                user loggedInUser = [select id,name,contactId,contact.Preferred_Language__c from user where id=:userObj.id WITH SECURITY_ENFORCED LIMIT 1];
                if(loggedInUser.ContactId != Null && Schema.sObjectType.Contact.fields.Preferred_Language__c.isUpdateable()){
                    Contact portalContact = new Contact(Id = loggedInUser.Contact.Id);
                    portalContact.Preferred_Language__c = preferredLang;
                    update portalContact;
                }
            }
            
        }catch(Exception exp) {
            //Added LoggingLevel enum as parameter with System.debug statement: Review Now fix
             CreateLogMessage.logMessageRecord('LanguagePreference', 'updateLanguage', exp.getMessage() + '>>Line No.' + exp.getLineNumber(), 'ERROR');/*Removed System.debug - as part of review now fix:Neha*/
            return false;
        }
        return true;
        
    }
    }