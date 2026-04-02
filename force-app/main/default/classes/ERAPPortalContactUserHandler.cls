/***********************************************************************
* @Name        : ERAPPortalContactUserHandler 
* @DESCRIPTION : This class will hanldle the Portal User Registration.
* @AUTHOR      : Sivaprasad G  
* @DATE        :  07/22/2022 
*
*
* MODIFICATION LOG:
* DEVELOPER                         DATE                               DESCRIPTION
* -------------------------------------------------------------------------------------- 
* Sivaprasad G                     07/22/2022                           Initial Copy

***********************************************************************/

public  with Sharing class ERAPPortalContactUserHandler implements Queueable {
    
    
    string FirstName;
    string LastName;
    string Email;
    string Lng;
    string AccountId;
    string portlusr;
    /*Constructor for ERAPPortalContactUserHandler - Added as part of review now fix:Sunitha*/
    public ERAPPortalContactUserHandler (string firstname,string lastname,string email,string lng,string accountId,string portusr){
        
        this.FirstName=firstname;
        this.LastName=lastname;
        this.Email=email;
        this.Lng=lng;
        this.AccountId=accountId;
        this.portlusr = portusr;
    }
    /*Executes delegate user creation logic - Added as part of review now fix:Sunitha*/
    public void execute(QueueableContext context)
    {
        user oguser =null;
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        final String USER_EMAILENCODINGKEY = 'ISO-8859-1';
        final String USER_LOCALESIDKEY = 'en_US';
        Profile pro = [select Id,name from Profile where Id = :UserInfo.getProfileId() limit 1];             
       system.debug('Profile Name--->'+pro.Name);
        List<User> userCreateList = new List<User>();      
        oguser = [Select id,accountId, contact.accountId,User_Type__c,Operate_Type__c,Account.OwnerId,Account.Owner.UserRoleId,EA_Regions__c  from User where id =:UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1] ;
        
        if(test.isRunningTest()){
            oguser = [Select id, contact.accountId,User_Type__c,Operate_Type__c,Account.OwnerId,Account.Owner.UserRoleId,EA_Regions__c  from User where id =:portlusr WITH SECURITY_ENFORCED Limit 1];
        }
       // Schema.DescribeSObjectResult conObjAccessCheck = Contact.sObjectType.getDescribe();
        Schema.DescribeSObjectResult conObjAccessCheck = gd.get('Contact').getDescribe();/*Pass on required object to avoid lazy loading of sObjectResult - Review Now Fix Neha*/
        Contact contactrec=new contact();
        contactrec.firstname=firstName;
        contactrec.lastname=lastName ;
        contactrec.email=Email;
        contactrec.accountId= oguser.contact.AccountId;
        contactrec.Is_Active__c=true;
        
        if(conObjAccessCheck.isCreateable() && !test.isRunningTest()){
            insert contactrec;
        }
        
      //  Schema.DescribeSObjectResult userObjAccessCheck = User.sObjectType.getDescribe();
        Schema.DescribeSObjectResult userObjAccessCheck = gd.get('User').getDescribe();/*Pass on required object to avoid lazy loading of sObjectResult - Review Now Fix Neha*/
        User usr =new User();
        usr.User_Type__c = oguser.User_Type__c;
        usr.Operate_Type__c = oguser.Operate_Type__c;
        usr.EA_Regions__c = oguser.EA_Regions__c;
        usr.ProfileId = pro.id;
        usr.username = contactrec.Email;
        usr.email = contactrec.Email;
        usr.languagelocalekey = Lng;//'en_US';
        usr.lastname=contactrec.LastName;
        usr.FirstName = contactrec.FirstName;
        usr.contactId = contactrec.id;
        usr.isactive=true;
        usr.Alias = contactrec.lastName.subString(0,2); 
        final integer STRING_LENGTH = 14;
        String aleaNumberN=String.valueOf((integer)(Math.ceil(Math.random()*9)));
        for(integer j = 1; j<STRING_LENGTH; j++) {
            aleaNumberN += String.valueOf((integer)(Math.ceil(Math.random()*9)));
        }
        usr.LocaleSidKey = USER_LOCALESIDKEY ; 
        usr.EmailEncodingKey = USER_EMAILENCODINGKEY; 
        usr.CommunityNickname = contactrec.firstName + aleaNumberN;
        usr.TimeZoneSidKey = 'America/New_York';                
        
        String nickname = ((contactrec.firstname != null && contactrec.firstname.length() > 0) ? contactrec.firstname.substring(0,1) : '' ) + contactrec.lastname.substring(0,1);
        nickname += String.valueOf(Crypto.getRandomInteger()).substring(1,7);
        usr.CommunityNickname= nickname;
        
        
        Database.DMLOptions dmlo = new Database.DMLOptions();
        dmlo.EmailHeader.triggerUserEmail = true;
        dmlo.EmailHeader.triggerAutoResponseEmail= true;
        usr.setOptions(dmlo);
        
        userCreateList.add(usr);

        //System.debug(LoggingLevel.ERROR,userCreateList);//Added LoggingLevel enum as parameter with System.debug statement: Review Now fix Neha//Removed System.debug statement: Review Now fix Neha
       // System.debug(LoggingLevel.ERROR,userObjAccessCheck); //Added LoggingLevel enum as parameter with System.debug statement: Review Now fix Neha//Removed System.debug statement: Review Now fix Neha
        
        if(!userCreateList.isEmpty() && userObjAccessCheck.isCreateable() && !test.isRunningTest()){
            //insert userCreateList;
            Map<string,object> params=new Map<string,object>();
            params.put('UserListInput',userCreateList);
            flow.Interview.Create_Delegate_User_List DelegateFlow=new  flow.Interview.Create_Delegate_User_List(params);
            DelegateFlow.start();
            List<String> createdUserIds = (List<String>) DelegateFlow.getVariableValue('CreatedUserIds');
            
            if (!createdUserIds.isEmpty()) {
                assignPermissionSetsToUsers(createdUserIds,pro.Name);
            }
            
        }
        
        
    }
    @future
    public static void assignPermissionSetsToUsers(List<String> userIds,string profileName) {
        try {
            List<PermissionSetAssignment> addPermissionsets = new List<PermissionSetAssignment>();
            
            if (!userIds.isEmpty()) {
                PermissionSetGroup permSet = null;
                if(profileName == 'MA Partner Delegate Minimum Access'){
                  	permSet = [SELECT Id, DeveloperName FROM PermissionSetGroup WHERE DeveloperName = 'Delegate_Partner_PSG'  LIMIT 1];
                } else if(profileName == 'Delegate Customer Community Plus User'){
                  	permSet = [SELECT Id, DeveloperName FROM PermissionSetGroup WHERE DeveloperName = 'EA_Shelter_Appliacation_permission'  LIMIT 1];
                }
                if (permSet != null) {
                    for (String userId : userIds) {
                        PermissionSetAssignment permAssign = new PermissionSetAssignment(
                            AssigneeId = userId,
                            PermissionSetGroupId = permSet.Id
                        );
                        addPermissionsets.add(permAssign);
                    }
                }
            }
            
            if (!addPermissionsets.isEmpty()) {
                insert addPermissionsets;
            }
        } catch (Exception e) {
           CreateLogMessage.logMessageRecord('assignPermissionSetsToUsers', 'ERAPPortalContactUserHandler', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
    
    
}