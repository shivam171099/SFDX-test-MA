public with sharing class LanguagePreference {
    @AuraEnabled
    public static boolean updateLanguage (String preferredLang) {
        try{     
            if(preferredLang != null && Schema.sObjectType.User.fields.LanguageLocaleKey.isUpdateable()){
            
                User userObj = new User(id=UserInfo.getUserId()); 
                userObj.LanguageLocaleKey = preferredLang;
             
                update userObj;
                user loggedInUser = [select id,name,contactId,contact.Preferred_Language__c from user where id=:userObj.id WITH SECURITY_ENFORCED];
                if(loggedInUser.ContactId != Null && Schema.sObjectType.Contact.fields.Preferred_Language__c.isUpdateable()){
                    Contact portalContact = new Contact(Id = loggedInUser.Contact.Id);
                    portalContact.Preferred_Language__c = preferredLang;
                    update portalContact;
                }
            }
            
        }catch(Exception exp) {
            system.debug('exp'+exp);
            return false;
        }
        return true;
        
    }
    }