public without Sharing class ERAPLoginController {
    
    public static String inputValidation(String firstName,String lastName,String email,String confirmEmail,String langCode){
        String errorMessage;
        
        try{            
            
            if(email != confirmEmail){
                errorMessage = 'Emails do Not Match';
                return errorMessage;
            }
            errorMessage = 'No Error';
            return errorMessage;
            
        }catch(exception ex){
            errorMessage = 'Unable to create user';
            return errorMessage;
        }
    }

public static string createUserforRAFTnEA(Account account, Contact contact, User user) {
    Savepoint sp = null;
    try {
         sp = Database.setSavepoint();
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
        account.RecordTypeId = recordTypeId;
        boolean results = ValiddateEmailDomain(contact.Email, account.WhichOrganizationDoYouWorkFor__c);
        insert account;

        user.ProfileId = [SELECT Id FROM Profile WHERE Name = 'MA Housing Customer Community' LIMIT 1].Id;

        Id portalUserId;

        if (user.User_Type__c != 'EA Shelter Provider/EA Diversion Worker' || 
        (user.User_Type__c == 'EA Shelter Provider/EA Diversion Worker' && results)) {
            String aleaNumberN = '';
            aleaNumberN += String.valueOf(Crypto.getRandomInteger()).substring(1,7);
            user.CommunityNickname = user.FirstName + aleaNumberN;
            portalUserId = Site.createExternalUser(user, account.Id, null);
            User createdUser = [SELECT Id, ContactId FROM User WHERE Id = :portalUserId LIMIT 1];
            
            contact.Id = createdUser.ContactId;
            if (createdUser.ContactId != null) {
                update contact;
            }
            
            if(user.User_Type__c == 'Tenant' || user.User_Type__c == 'Tenant Advocate') {
                assignPermissionSetsAsync(createdUser.Id);
            }

            return 'User Created';
        } else {
           return Label.Invalid_Email_Domain; 
        }

    }  catch (Exception exp) {
            String error='';
            error='User Registration Failed : '+exp.getMessage();
            Database.rollback(sp);
            return error;
    }
}


    @future
    private static void assignPermissionSetsAsync(Id userId){
        try {
        // assignPermissionSet(userId, 'Emergency_Accomodation_Access');
        // assignPermissionSet(userId, 'Industries_Assessment');
            assignPermissionSetGroup(userId);
        } catch (Exception e ){
            System.debug('Error assigning permission sets: ' + e.getMessage());
        }
    }

    private static void assignPermissionSet(Id userId, String permissionSetName){
        PermissionSet PermSet = [Select Id From PermissionSet Where Name = :permissionSetName Limit 1];
        if(permSet != null) {
            PermissionSetAssignment permAssign = new PermissionSetAssignment(
                AssigneeId = userId,
                PermissionSetId = permSet.Id
            );
            insert permAssign;
        }
    }
    
    private static void assignPermissionSetGroup(Id userId){
        PermissionSetGroup PermSet = [SELECT id,DeveloperName FROM PermissionSetGroup where DeveloperName = 'EA_Shelter_Appliacation_permission' Limit 1];
        if(permSet != null) {
            PermissionSetAssignment permAssign = new PermissionSetAssignment(
                AssigneeId = userId,
                PermissionSetGroupId = permSet.Id
            );
            insert permAssign;
        }
    }
    
    public static string createUserforERAP(String userFirstName,String userLastName, String userEmail,String userType,String userOperateType,String language,String organization,Date dateOfBirth, String userSSN){
        
        Savepoint sp = null;
        Contact conObject = null;
        
        try {
            
            sp = Database.setSavepoint();
            
            String email =userEmail;
            String firstName =userFirstName;
            String lastName =userLastName;
            String profile ='';
            String portalUserType=userType;
            String operateType=userOperateType;
            String organizarionWork=organization;
            Date dob = dateOfBirth;
            String ssn = userSSN;
            // String communityPlusLicenseUser=communityPlusUser;
            String lang =language;
            final String USER_EMAILENCODINGKEY = 'ISO-8859-1';
            final String USER_LOCALESIDKEY = 'en_US';
            
            String profileId = [Select Id From Profile Where Name ='MA Housing Customer Community' limit 1].Id;
            
            if(string.isNotBlank(portalUserType) && portalUserType=='Tenant' || portalUserType=='Tenant Advocate' || portalUserType=='EA Shelter Provider/EA Diversion Worker'){
                profile='Renter';
            }
            else{
                profile='Lessor';
            }
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
            Schema.DescribeSObjectResult accountObjAccessCheck = Account.sObjectType.getDescribe();
            Account account = new Account();
            account.Name = firstName + ' ' + lastName; 
            account.RecordTypeId=recordTypeId;
            
            account.Type = profile;
            account.WhichOrganizationDoYouWorkFor__c=organizarionWork;
            
            insert account;
            User userObj = new User(); 
            userObj.ProfileID =profileId;                         
            userObj.IsActive = true; 
            userObj.email = email; 
            userObj.username = email; 
            userObj.FirstName = firstName; 
            userObj.LastName = lastName;
            userObj.User_Type__c= portalUserType;
            userObj.Operate_Type__c= operateType;
            if(string.isNotBlank(lastName)){
                userObj.Alias = lastName.subString(0,2); 
            }
            final integer STRING_LENGTH = 14;
            String aleaNumberN=String.valueOf((integer)(Math.ceil(Math.random()*9)));
            for(integer j = 1; j<STRING_LENGTH; j++) {
                aleaNumberN += String.valueOf((integer)(Math.ceil(Math.random()*9)));
            }
            userObj.CommunityNickname = firstName + aleaNumberN;
            userObj.TimeZoneSidKey = 'America/New_York'; 
            userObj.LocaleSidKey = USER_LOCALESIDKEY ; 
            userObj.EmailEncodingKey = USER_EMAILENCODINGKEY; 
            userObj.LanguageLocaleKey =lang;
            boolean results=ValiddateEmailDomain(email,organizarionWork);
  
            if(portalUserType!='EA Shelter Provider/EA Diversion Worker' || (portalUserType=='EA Shelter Provider/EA Diversion Worker' && results)){ 
                Site.createExternalUser(userObj, account.Id, null);
                
            }
            else{
                return Label.Invalid_Email_Domain; 
            }
            Contact contactRecord=new Contact();
            contactRecord.IsPrimary__c=true; 
            contactRecord.Is_Active__c=true;
            contactRecord.Preferred_Language__c = lang;
            if(portalUserType=='Tenant'){
                contactRecord.Birthdate = dob;
                if(!String.isEmpty(ssn)){
                    contactRecord.SSN__c = ssn;
                    contactRecord.Do_Not_Have_SSN__c = false;
                } else {
                    contactRecord.Do_Not_Have_SSN__c = true;
                }
            }
            contactRecord.Id=userObj.contactId;
            if(userObj.contactId!=null){
                update contactRecord;
            }
            return 'User Created';
        }   
        
        catch(Exception exp) {
            String error='';
            error='User Registration Failed : '+exp.getMessage();
            Database.rollback(sp);
            return error;
        }
        
    }
    public static boolean ValiddateEmailDomain(string emailId,string orgName){
        integer index=emailId.indexOf('@')+1;
        integer length=emailId.length();
        string domainvalue=emailId.substring(index,length);
        boolean flag=false;
        
        Map<String, ERAP_Domain__mdt> mapDomains = ERAP_Domain__mdt.getAll();
        if(mapDomains!=null && !mapDomains.keySet().isEmpty() && string.isNotBlank(orgName)){
            for(String domainName: mapDomains.keySet()){
                if(mapDomains.get(domainName).Domain_Name__c==domainvalue && mapDomains.get(domainName).Label==orgName )
                    flag=true;   
            }
        }
        return flag;
    }
    
}