/** @description ERAP login controller for user registration and portal creation 
 * 
 * DUPLICATE PROCESSING BUSINESS RULES:
 * 1. Exact matches have full automation (Person Account creation/linking)
 * 2. Fuzzy matches have minimal automation (manual staff determination)
 * 3. : Fuzzy matches CANNOT be parents (masters) of exact match groups
 * 4. When fuzzy and exact matches are in same group, exact matches maintain precedence
 */
public without Sharing class ERAPLoginController {
    public static string exactMatchRule = 'Exact_Match';
    public static string fuzzyMatchRule = 'Fuzzy_Match';
    
    // Recursion prevention flag
    private static Boolean isProcessingDuplicates = false;
    
    /** @description Validates user input during registration */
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
    
    /** @description Creates portal users for RAFT and EA programs */
    public static string createUserforRAFTnEA(Account account, Contact contact, User user) {
        Savepoint sp = null;
        try {
            sp = Database.setSavepoint();
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Standard_Account').getRecordTypeId();
            account.RecordTypeId = recordTypeId;
            boolean results = validdateEmailDomain(contact.Email, account.WhichOrganizationDoYouWorkFor__c);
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
    @TestVisible
    @future
    /** @description Assigns permission sets asynchronously */ //ApexDoc comments should be present- class Method level Added as part of review now fix:Neha*/
    private static void assignPermissionSetsAsync(Id userId){
        try {
            assignPermissionSetGroup(userId);
        } catch (Exception e ){
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'assignPermissionSetsAsync', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
    
    /** @description Assigns EA Shelter permission set group */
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
    
    /** @description Creates ERAP portal users with comprehensive setup */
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
            //Schema.DescribeSObjectResult accountObjAccessCheck = Account.sObjectType.getDescribe();//Commented As it was unused - Review Now Fix Neha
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
            boolean results=validdateEmailDomain(email,organizarionWork);
            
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
    
    /** @description Validates email domain against organization restrictions */
    public static boolean validdateEmailDomain(string emailId,string orgName){ //Updated the method name to follow camel casing as part of review now rule "Method names should comply with a naming convention".
        integer index=emailId.indexOf('@')+1;
        integer length=emailId.length();
        string domainvalue=emailId.substring(index,length);
        boolean flag=false;
        
        Map<String, ERAP_Domain__mdt> mapDomains = ERAP_Domain__mdt.getAll();
        if(mapDomains!=null && !mapDomains.keySet().isEmpty() && string.isNotBlank(orgName)){
            for(String domainName: mapDomains.keySet()){
                if(mapDomains.get(domainName).Domain_Name__c==domainvalue && mapDomains.get(domainName).Label==orgName ){
                    flag=true;   
                }
            }
        }
        return flag;
    }
    
    /** @description Creates family member users with HOH functionality */
     public static string createUserforFamilyMember(string conFName,string conLName,string contactID,string emailAddress,string userTypeVa,string caseID,string familyMemberAccID){
        Savepoint sp = null; 
        
        try {
            final integer STRING_LENGTH = 14;
            String aleaNumberN=String.valueOf((integer)(Math.ceil(Math.random()*9)));
            for(integer j = 1; j<STRING_LENGTH; j++) {
                aleaNumberN += String.valueOf((integer)(Math.ceil(Math.random()*9)));
            }
            sp = Database.setSavepoint();
            Profile portalProfile = [SELECT Id FROM Profile WHERE Name='MA Housing Customer Community' Limit 1];
            User user1 = new User(
                UserName = emailAddress,
                FirstName = conFName,
                LastName = conLName,
                Alias = conLName.length() >2 ?conLName.subString(0,2) :conLName ,
                email = emailAddress,
                ContactId = contactID,
                ProfileId = portalProfile.Id,
                EmailEncodingKey = 'UTF-8',
                CommunityNickname =  conFName + aleaNumberN,
                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                User_Type__c = 'Tenant'
            );
            Database.insert(user1);
            if(string.isNotBlank(user1.Id) ) {
                assignPermissionSetsAsync(user1.Id);
            }
            
            final integer STRING_LENGTH_Val = 6;
            String aleaNumberN_Val = String.valueOf(Math.Round(Math.Random() * ((Math.pow(10,STRING_LENGTH_Val) - 1)-Math.pow(10,STRING_LENGTH_Val -1)) + Math.pow(10,STRING_LENGTH_Val -1)));
            string encryptedCode = aleaNumberN_Val + '-'+contactID + '-' +caseId;
            string sysAdminId = [select id,name from user where name ='System Admin' LIMIT 1].ID;
            
            contact con = new contact ();
            con.EA_Encrypted_Change_HOH_Code__c = encryptedCode;
            con.EA_HOH_Changed_Date__c = system.now();
            con.id 		= contactID;
            con.Email = emailAddress;
            con.OwnerId = sysAdminId;
            con.EA_HOHOwnershipAccepted__c = false;
            con.Is_HOH__c=true;
            con.EA_Skip_Validation_Rule__c = 'Updated From Updated HOH Flow' + system.NOW();
            if(string.isNotBlank(contactID) && Schema.sObjectType.Contact.isUpdateable()){
                update con;
            }
            
            Account acc = new Account();
            acc.id=familyMemberAccID;
            acc.Type = 'Renter';
            if(string.isNotBlank(familyMemberAccID) && Schema.sObjectType.Account.isUpdateable()){
                update acc;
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
    
    /** added this method to a without sharing Apex class because Datacloud.FindDuplicates.findDuplicates() is a standard method throws an “insufficient privileges” error for guest users with sharing context.
    * Invoked from ERAPContactTrigger 
    * @description method to fetch all the duplicate contacts and associate to person account
    * If there are no matches then create person account
    * Only processes contacts when Name, SSN, or Birth_Date__c changes to avoid unnecessary processing
    * Overloaded method with old contact values for field change detection */
    public static void fetchDulplicateContacts(List<Contact> conList, Map<Id, Contact> oldContactMap){
        // Call the 3-parameter version with null case status (default behavior - apply draft filtering)
        fetchDulplicateContacts(conList, oldContactMap, null);
    }
    
    /** @description Overloaded method with triggering case status parameter
    * @param conList List of contacts to process
    * @param oldContactMap Map of old contact values for field change detection
    * @param caseStatus The status of the triggering case (parameter kept for backward compatibility) */
    public static void fetchDulplicateContacts(List<Contact> conList, Map<Id, Contact> oldContactMap, String caseStatus){
        if (!shouldProcessDuplicates(conList)) {
            return;
        }

        List<Contact> contactsToProcess = filterContactsForDuplicateCheck(conList, oldContactMap);
        if (contactsToProcess.isEmpty()) {
            return;
        }
        
        Map<Id, Contact> contactsWithAccountInfo = queryContactsWithAccountInfo(contactsToProcess);
        
        isProcessingDuplicates = true;
        try {
            // First process duplicate detection and get the newly determined match types
            Map<Id, String> newMatchTypes = processDuplicateDetectionWithMatchTypes(contactsToProcess, contactsWithAccountInfo);
            
            //  FIX: Handle master contact changes AFTER duplicate processing is complete
            // This ensures the leaving contact has already been updated/moved before we re-evaluate masters
            // Pass the newly determined match types so we can identify contacts that became unique
            if (oldContactMap != null) {
                handleMasterContactChanges(conList, oldContactMap, newMatchTypes);
            } else {
                // ENHANCED: When oldContactMap is null (e.g., case moves out of draft), 
                // still run master contact changes to handle any Person Account re-evaluations
                handleMasterContactChangesWithoutOldMap(conList, newMatchTypes);
            }
        } catch (Exception ex) {
            handleDuplicateProcessingError(ex);
        } finally {
            isProcessingDuplicates = false;
        }
    }
    
    /** @description Checks if duplicate processing should proceed */
    public static Boolean shouldProcessDuplicates(List<Contact> conList) {
        if (isProcessingDuplicates || (conList == null || conList.isEmpty())) {
            return false;
        }
        return true;
    }
    
    /** @description Creates map of contacts with account information from Trigger.new data */
    public static Map<Id, Contact> queryContactsWithAccountInfo(List<Contact> contactsToProcess) {
        Map<Id, Contact> contactsWithAccountInfo = new Map<Id, Contact>();
        
        // Use the data we already have from Trigger.new instead of querying database
        for (Contact con : contactsToProcess) {
            contactsWithAccountInfo.put(con.Id, con);
        }
        
        return contactsWithAccountInfo;
    }
    
    /** @description Main duplicate detection processing logic with match type tracking */
    public static Map<Id, String> processDuplicateDetectionWithMatchTypes(List<Contact> contactsToProcess, Map<Id, Contact> contactsWithAccountInfo) {
        Map<Id, String> contactMatchTypes = new Map<Id, String>();
        
        // Call the existing method and track match types
        processDuplicateDetection(contactsToProcess, contactsWithAccountInfo, false);
        
        // Determine match types for each contact
        List<Datacloud.FindDuplicatesResult> results = Datacloud.FindDuplicates.findDuplicates(contactsToProcess);
        for (Integer i = 0; i < results.size() && i < contactsToProcess.size(); i++) {
            Contact currentContact = contactsToProcess[i];
            String matchType = determineContactMatchType(results[i], currentContact);
            if (matchType != null) {
                contactMatchTypes.put(currentContact.Id, matchType);
            }
        }
        
        return contactMatchTypes;
    }
    
    /** @description Main duplicate detection processing logic */
    public static Map<Id, Contact> processDuplicateDetection(List<Contact> contactsToProcess, Map<Id, Contact> contactsWithAccountInfo,Boolean invokingFlag) {
        List<Datacloud.FindDuplicatesResult> results = Datacloud.FindDuplicates.findDuplicates(contactsToProcess);
        DuplicateProcessingData data = new DuplicateProcessingData();
        Set<Id> exactMatchContactIds = new Set<Id>();
        for (Integer i = 0; i < results.size() && i < contactsToProcess.size(); i++) {
            Contact currentContact = contactsToProcess[i];
            Contact contactWithAccountInfo = contactsWithAccountInfo.get(currentContact.Id);
            String matchType = determineContactMatchType(results[i], currentContact);
            processContactByMatchType(matchType, currentContact, contactWithAccountInfo, results[i], data);
        }
        
       // DuplicateProcessingData processingData = classifyContacts(results, contactsToProcess, contactsWithAccountInfo);
        
                Map<Id, Contact> allMatchingContacts = queryAllMatchingContacts(data.allMatchingContactIds);
        
        if(invokingFlag){
            return allMatchingContacts;
        }
        
                        // Apply draft case filtering to all matching contacts - completely exclude contacts with draft cases
        List<Contact> allMatchingContactsList = allMatchingContacts.values();
        List<Contact> filteredMatchingContacts = filterContactsWithDraftCases(allMatchingContactsList);
        
        // Step 5: Process filtered contacts for duplicate detection
        if (!filteredMatchingContacts.isEmpty()) {
            
            // Create filtered map containing only contacts that passed draft case filtering
            Map<Id, Contact> filteredAllMatchingContacts = new Map<Id, Contact>();
            for (Contact con : filteredMatchingContacts) {
                filteredAllMatchingContacts.put(con.Id, con);
            }
            
            // Get set of contacts with draft cases for complete exclusion
            Set<Id> originalMatchingIds = allMatchingContacts.keySet();
            Set<Id> filteredMatchingIds = filteredAllMatchingContacts.keySet();
            Set<Id> contactsWithDraftCases = new Set<Id>();
            
            for (Id originalId : originalMatchingIds) {
                if (!filteredMatchingIds.contains(originalId)) {
                    contactsWithDraftCases.add(originalId);
                }
            }
            
            // Filter out processing contacts that have draft cases themselves
            List<Contact> finalFilteredContactsToProcess = new List<Contact>();
            List<Datacloud.FindDuplicatesResult> finalFilteredResults = new List<Datacloud.FindDuplicatesResult>();
            
            for (Integer i = 0; i < results.size() && i < contactsToProcess.size(); i++) {
                Contact currentContact = contactsToProcess[i];
                
                // Completely exclude contacts that have draft cases
                if (!contactsWithDraftCases.contains(currentContact.Id)) {
                    finalFilteredContactsToProcess.add(currentContact);
                    finalFilteredResults.add(results[i]);
                } 
            }
            // Process bulk matches with completely filtered data - no contacts with draft cases involved
            processBulkMatches(filteredAllMatchingContacts, finalFilteredResults, finalFilteredContactsToProcess);
            
        } else if (!allMatchingContactsList.isEmpty()) {
            // Step 5a: Handle case where filteredMatchingContacts is empty but allMatchingContactsList has records
            // This means there were matches but they were filtered out due to draft cases
            // These should be identified as Unique matches
            
            // Mark all contactsToProcess as Unique since they had matches but all were filtered out
            List<Contact> contactsToMarkAsUnique = new List<Contact>();
            
            for (Contact currentContact : contactsToProcess) {
                contactsToMarkAsUnique.add(new Contact(
                    Id = currentContact.Id,
                    Contact_Match_Type__c = 'Unique',
                    Contact_Duplicate_Type__c = 'Master'
                ));
            }
            
            // Update contacts with Unique match type
            if (!contactsToMarkAsUnique.isEmpty()) {
                updateContactsWithMatchTypes(contactsToMarkAsUnique);
                
                // Create Person Accounts for these newly identified unique contacts
                List<Contact> contactsForAccountCreation = new List<Contact>();
                for (Contact con : contactsToProcess) {
                    // Only add contacts that don't already have Person Accounts
                    Contact contactWithAccountInfo = contactsWithAccountInfo.get(con.Id);
                    if (contactWithAccountInfo != null && String.isBlank(contactWithAccountInfo.Person_Account__c)) {
                        contactsForAccountCreation.add(contactWithAccountInfo);
                    }
                }
                
                if (!contactsForAccountCreation.isEmpty()) {
                    ERAPLoginController.createAccount(contactsForAccountCreation);
                }
            }
            
            return null; // Exit after processing unique matches
        }
        
        // Filter out any contacts that were processed in bulk matches from unique contact updates
        List<Contact> trulyUniqueContacts = new List<Contact>();
        Set<Id> contactsToProcessIds = new Set<Id>();
        for (Contact con : contactsToProcess) {
            contactsToProcessIds.add(con.Id);
        }
        
        for (Contact con : data.contactsToUpdate) {
            // Only include contacts that are in contactsToProcess and weren't processed in bulk matches
            if (contactsToProcessIds.contains(con.Id) && !data.allMatchingContactIds.contains(con.Id)) {
                trulyUniqueContacts.add(con);
            } 
        }
        
        // Only process truly unique contacts (not processed in bulk matches)
        updateContactsWithMatchTypes(trulyUniqueContacts);
        processUniqueContacts(data.uniqueContacts);
        
        return null;
    }
    
    /** @description Processes individual contact based on its match type */
    public static void processContactByMatchType(String matchType, Contact currentContact, Contact contactWithAccountInfo, 
                                                 Datacloud.FindDuplicatesResult result, DuplicateProcessingData data) {
        if (matchType == 'Exact' || matchType == 'Fuzzy') {
            handleMatchedContact(matchType, currentContact, result, data);
        } else if (matchType == 'Unique') {
            handleUniqueContact(currentContact, contactWithAccountInfo, data);
        } 
    }
    
    /** @description Handles contacts that have matches (exact or fuzzy) */
    public static void handleMatchedContact(String matchType, Contact currentContact, 
                                           Datacloud.FindDuplicatesResult result, DuplicateProcessingData data) {
        Set<Id> matchingIds = collectMatchingContactIds(result, currentContact,matchType);
        data.allMatchingContactIds.addAll(matchingIds);
        
        //  FIX: Also add the processing contact itself to allMatchingContactIds
        // This ensures the processing contact is included in the queryAllMatchingContacts query
        data.allMatchingContactIds.add(currentContact.Id);
        
        // Both exact and fuzzy matches are handled in processBulkMatches
        // Do not add individual contact updates here to avoid conflicts
    }
    
    /** @description Handles unique contacts that need account creation */
    public static void handleUniqueContact(Contact currentContact, Contact contactWithAccountInfo, DuplicateProcessingData data) {
        data.contactsToUpdate.add(new Contact(
            Id = currentContact.Id,
            Contact_Match_Type__c = 'Unique',
            Contact_Duplicate_Type__c = 'Master'
        ));
        
        if (contactWithAccountInfo != null && String.isBlank(contactWithAccountInfo.Person_Account__c)) {
            data.uniqueContacts.add(contactWithAccountInfo);
        }
    }
    
    /** @description Queries all matching contacts for bulk processing */
    public static Map<Id, Contact> queryAllMatchingContacts(Set<Id> allMatchingContactIds) {
        if (allMatchingContactIds.isEmpty()) {
            return new Map<Id, Contact>();
        }
        
        return new Map<Id, Contact>([
            SELECT Id, FirstName, LastName, Name, Person_Account__c,Person_Account__r.Name, Contact_Match_Type__c, Master_Contact__c,
                   Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c,SSN__c,Birth_Date__c
            FROM Contact
            WHERE Id IN :allMatchingContactIds
            AND Contact_Type__c IN ('Household', '', NULL)
            AND IsPersonAccount != true
            WITH SECURITY_ENFORCED
            LIMIT 49999
        ]);
    }

    /** @description Processes unique contacts for account creation */
    public static void processUniqueContacts(List<Contact> uniqueContacts) {
        if (uniqueContacts.isEmpty()) {
            return;
        }
        
        List<Contact> safeUniqueContacts = validateUniqueContacts(uniqueContacts);
        
        if (!safeUniqueContacts.isEmpty()) {
            ERAPLoginController.createAccount(safeUniqueContacts);
        } 
    }
    
    /** @description Validates unique contacts before account creation */
    public static List<Contact> validateUniqueContacts(List<Contact> uniqueContacts) {
        List<Contact> safeUniqueContacts = new List<Contact>();
        
        for (Contact con : uniqueContacts) {
            if (String.isBlank(con.Contact_Match_Type__c) || 
                con.Contact_Match_Type__c == 'Unique' || 
                con.Contact_Match_Type__c == 'Pending') {
                safeUniqueContacts.add(con);
            } 
        }
        
        return safeUniqueContacts;
    }
    
    /** @description Handles errors during duplicate processing */
    public static void handleDuplicateProcessingError(Exception ex) {
        CreateLogMessage.logMessageRecord('ERAPLoginController', 'fetchDulplicateContacts', 
            ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
    }
    
    /** @description Data structure to hold duplicate processing information */
    public class DuplicateProcessingData {
        public Set<Id> allMatchingContactIds;
        public List<Contact> contactsToUpdate;
        public List<Contact> uniqueContacts;
        
        //DuplicateProcessingData method
        public DuplicateProcessingData() {
            this.allMatchingContactIds = new Set<Id>();
            this.contactsToUpdate = new List<Contact>();
            this.uniqueContacts = new List<Contact>();
        }
    }
    
        /** @description Filters contacts to only process those with relevant field changes, case associations, and no draft cases */
    private static List<Contact> filterContactsForDuplicateCheck(List<Contact> conList, Map<Id, Contact> oldContactMap) {
        List<Contact> contactsToProcess = new List<Contact>();
        
        for (Contact newContact : conList) {
            // Skip contacts where Contact_Type__c is not Household or IsPersonAccount is true
            if ((newContact.Contact_Type__c != 'Household' && newContact.Contact_Type__c != '' &&  newContact.Contact_Type__c != NULL) || newContact.IsPersonAccount == true) {
                continue;
            }
            
            // For insert operations, always process
            if (oldContactMap == null) {
                contactsToProcess.add(newContact);
                continue;
            }
            
            // For update operations, check if relevant fields changed OR if case association changed
            Contact oldContact = oldContactMap.get(newContact.Id);
            if (oldContact != null && (hasRelevantFieldChanges(newContact, oldContact) || hasCaseAssociationChanges(newContact, oldContact))) {
                contactsToProcess.add(newContact);
            }
        }
        
        // Check for draft cases and filter out contacts with draft cases
        return filterContactsWithDraftCases(contactsToProcess);
    }
    
    /** @description Checks if case association fields have changed */
    private static Boolean hasCaseAssociationChanges(Contact newContact, Contact oldContact) {
        return (newContact.Case__c != oldContact.Case__c);
    }
    
    /** @description Filters out contacts that have associated Cases in Draft status and contacts without any case associations */
    private static List<Contact> filterContactsWithDraftCases(List<Contact> contactsToProcess) {
        if (contactsToProcess.isEmpty()) {
            return contactsToProcess;
        }

        // Collect running contact IDs
        Set<Id> collectedContactIds = new Set<Id>();
        for (Contact con : contactsToProcess) {
            collectedContactIds.add(con.Id);
        }
        
        Set<Id> contactsWithDraftCases = new Set<Id>();
        Set<Id> contactsWithNonDraftCases = new Set<Id>();
        Set<Id> contactsWithAnyCaseAssociation = new Set<Id>();
        
        try {
            // Step 1: Query ALL Case_Family__c records (not just draft) to identify contacts with case associations
            List<Case_Family__c> allCaseFamilyRecords = [
                SELECT Id, Contact__c, Case__r.Status 
                FROM Case_Family__c 
                WHERE Contact__c IN :collectedContactIds 
                AND Contact__r.Contact_Type__c IN ('Household', '', NULL)
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            // Collect contacts that have any case association via Case_Family__c
            for (Case_Family__c cf : allCaseFamilyRecords) {
                contactsWithAnyCaseAssociation.add(cf.Contact__c);
                
                // Track draft and non-draft cases for filtering
                if (cf.Case__r.Status == 'Draft') {
                    contactsWithDraftCases.add(cf.Contact__c);
                } else {
                    contactsWithNonDraftCases.add(cf.Contact__c);
                }
            }

            // Step 2: Check direct case association on Contact (all statuses)
            List<Contact> contactsWithDirectCases = [
                SELECT Id, Case__r.Status 
                FROM Contact 
                WHERE Id IN :collectedContactIds 
                AND Case__c != null
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            for (Contact con : contactsWithDirectCases) {
                contactsWithAnyCaseAssociation.add(con.Id);
                
                // Track draft and non-draft cases for filtering
                if (con.Case__r.Status == 'Draft') {
                    contactsWithDraftCases.add(con.Id);
                } else {
                    contactsWithNonDraftCases.add(con.Id);
                }
            }
            
            // Step 3: Query ALL Cases where Renters_Contact__c matches our contact IDs
            List<Case> allCasesWithRentersContact = [
                SELECT Id, Status, Renters_Contact__c 
                FROM Case 
                WHERE Renters_Contact__c IN :collectedContactIds 
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            for (Case c : allCasesWithRentersContact) {
                contactsWithAnyCaseAssociation.add(c.Renters_Contact__c);
                
                // Track draft and non-draft cases for filtering
                if (c.Status == 'Draft') {
                    contactsWithDraftCases.add(c.Renters_Contact__c);
                } else {
                    contactsWithNonDraftCases.add(c.Renters_Contact__c);
                }
            }
            
            // Step 4: Query ALL Cases where Landlord_Contact__c matches our contact IDs
            List<Case> allCasesWithLandlordContact = [
                SELECT Id, Landlord_Contact__c, Status 
                FROM Case 
                WHERE Landlord_Contact__c IN :collectedContactIds 
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            for (Case c : allCasesWithLandlordContact) {
                contactsWithAnyCaseAssociation.add(c.Landlord_Contact__c);
                
                // Track draft and non-draft cases for filtering
                if (c.Status == 'Draft') {
                    contactsWithDraftCases.add(c.Landlord_Contact__c);
                } else {
                    contactsWithNonDraftCases.add(c.Landlord_Contact__c);
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'filterContactsWithDraftCases', 
                'Error checking for case associations: ' + ex.getMessage(), 'ERROR');
            // If error occurs, return original list to avoid blocking processing
            return contactsToProcess;
        }
        
        // Filter contacts based on case associations:
        // - SKIP: Contacts with no case associations
        // - SKIP: Contacts with ONLY Draft cases (no non-Draft cases)
        // - INCLUDE: Contacts with at least one non-Draft case (even if they also have Draft cases)
        List<Contact> filteredContacts = new List<Contact>();
        for (Contact con : contactsToProcess) {
            if (!contactsWithAnyCaseAssociation.contains(con.Id)) {
                // No case associations - skip
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'filterContactsWithDraftCases', 
                    'FILTERED OUT: Contact ' + con.Id + ' has no case associations - skipping duplicate processing', 'INFO');
            } else if (contactsWithNonDraftCases.contains(con.Id)) {
                // Has at least one non-Draft case - INCLUDE for duplicate processing
                // (even if they also have Draft cases)
                filteredContacts.add(con);
            } else if (contactsWithDraftCases.contains(con.Id)) {
                // Has ONLY Draft cases (no non-Draft cases) - skip
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'filterContactsWithDraftCases', 
                    'FILTERED OUT: Contact ' + con.Id + ' has ONLY Draft cases - skipping duplicate processing', 'INFO');
            }
        }
        
        return filteredContacts;
    }
    
    /** @description Checks if relevant fields for duplicate detection have changed */
    private static Boolean hasRelevantFieldChanges(Contact newContact, Contact oldContact) {
        return (newContact.FirstName != oldContact.FirstName ||
                newContact.LastName != oldContact.LastName ||
                newContact.SSN__c != oldContact.SSN__c ||
                newContact.Birth_Date__c != oldContact.Birth_Date__c ||
                newContact.Email != oldContact.Email ||
                newContact.Phone != oldContact.Phone ||
                newContact.OtherPhone != oldContact.OtherPhone ||
                newContact.Alternate_Email__c != oldContact.Alternate_Email__c);
    }
    
    /** @description Determines the match type for a contact based on duplicate results */
    private static String determineContactMatchType(Datacloud.FindDuplicatesResult contactResult, Contact currentContact) {
        Boolean exactMatchFound = false;
        String matchType = '';
        if (!contactResult.isSuccess()) {
            return null;
        }
        
        // First pass: Check for exact matches only
        for(Datacloud.DuplicateResult dupResult : contactResult.getDuplicateResults()) {
            if (dupResult.duplicateRule == exactMatchRule) {
                if (hasMatchingRecords(dupResult, currentContact, 'Exact')) {
                    exactMatchFound = true;
                    matchType = 'Exact';
                    return matchType;
                }
              // Second pass: Check for fuzzy matches only if no exact matches found
            }else if(!exactMatchFound && dupResult.duplicateRule == fuzzyMatchRule){
                if (hasMatchingRecords(dupResult, currentContact, 'Fuzzy')) {
                    matchType = 'Fuzzy';
                    return matchType;
                }
            }
        }
        
        matchType = matchType <> 'Fuzzy' && matchType <> 'Exact' ? 'Unique' : matchType;
        return matchType;
    }
    
    /** @description Checks if duplicate result has matching records */
    private static Boolean hasMatchingRecords(Datacloud.DuplicateResult dupResult, Contact currentContact, String matchType) {
        for (Datacloud.MatchResult matchResult : dupResult.getMatchResults()) {
            if (matchResult.isSuccess() && !matchResult.getMatchRecords().isEmpty()) {
                return true;
            }
        }
        return false;
    }
    
    /** @description Updates contacts with their match types */
    private static void updateContactsWithMatchTypes(List<Contact> contactsToUpdate) {
        if (contactsToUpdate.isEmpty()) {
            return;
        }
        
        // Check for duplicate IDs in the list before insertion
        Set<Id> contactIds = new Set<Id>();
        List<Contact> uniqueContacts = new List<Contact>();
        
        for (Contact contact : contactsToUpdate) {
            if (contact.Id != null && !contactIds.contains(contact.Id)) {
                contactIds.add(contact.Id);
                uniqueContacts.add(contact);
            } else if (contact.Id == null) {
                // Include contacts without IDs (new records)
                uniqueContacts.add(contact);
            } else {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateContactsWithMatchTypes', 
                    'Duplicate contact ID found and skipped: ' + contact.Id, 'WARNING');
            }
        }
        
        if (uniqueContacts.isEmpty()) {
            return;
        }
        
        Database.SaveResult[] updateResults ;
        if(Schema.sObjectType.Contact.isUpdateable()){
          updateResults = Database.update(uniqueContacts, false);
        }
        for (Database.SaveResult contactResult : updateResults) {
            if (!contactResult.isSuccess()) {
                for (Database.Error err : contactResult.getErrors()) {
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'fetchDulplicateContacts', 
                        'Contact match type update failed: ' + err.getMessage(), 'ERROR');
                }
            }
        }
    }
    
    /** @description create new account for the contact and associate person account*/
    public static void createAccount(List<Contact> conList){
        if (conList == null || conList.isEmpty()) {
            return;
        }
        
        try {
            
            List<Account> accountsToCreate = new List<Account>();
            Map<Integer, Contact> indexToContactMap = new Map<Integer, Contact>();

            prepareAccountsForCreation(conList, accountsToCreate, indexToContactMap);
            
            if (!accountsToCreate.isEmpty()) {
                processAccountCreation(accountsToCreate, indexToContactMap);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'createAccount', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
        /** @description Prepares accounts for bulk creation */
    private static void prepareAccountsForCreation(List<Contact> conList,
                                                   List<Account> accountsToCreate, Map<Integer, Contact> indexToContactMap) {
                                                                
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person').getRecordTypeId();
        for (Integer i = 0; i < conList.size(); i++) {
            Contact con = conList[i];
            // Only create account if contact doesn't already have a Person_Account__c and has required fields
            if (con != null && String.isNotBlank(con.FirstName) && String.isNotBlank(con.LastName)) {
                Account account = new Account();
                account.FirstName = con.FirstName;
                account.LastName =  con.LastName; 
                account.RecordTypeId = recordTypeId;
                account.Master_Contact__pc = con.Id;
                account.OwnerId = System.Label.AdminIdTaskcreation;
                accountsToCreate.add(account);
                indexToContactMap.put(i, con);
            }
        }
    }
    
    /** @description Processes account creation and contact updates */
    private static void processAccountCreation(List<Account> accountsToCreate, Map<Integer, Contact> indexToContactMap) {
        Database.SaveResult[] saveResults = Database.insert(accountsToCreate, false);
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for (Integer i = 0; i < saveResults.size(); i++) {
            Database.SaveResult sr = saveResults[i];
            if (sr.isSuccess()) {
                Contact originalContact = indexToContactMap.get(i);
                if (originalContact != null) {
                    // Create new Contact instance to avoid read-only error
                    Contact contactToUpdate = new Contact(
                        Id = originalContact.Id,
                        Person_Account__c = sr.getId()
                        // DO NOT set Contact_Match_Type__c here - it should already be set correctly
                        // Setting it to 'Unique' here would override fuzzy/exact classifications
                    );
                    contactsToUpdate.add(contactToUpdate);
                }
            } else {
                logAccountCreationErrors(sr.getErrors());
            }
        }
        
      if (!contactsToUpdate.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
            Database.SaveResult[] contactUpdateResults = Database.update(contactsToUpdate, false);
            
            // Log results of contact updates with Person Account IDs
            for (Integer i = 0; i < contactUpdateResults.size(); i++) {
                Database.SaveResult contactResult = contactUpdateResults[i];
                Contact updatedContact = contactsToUpdate[i];
                
                if (!contactResult.isSuccess()) {
                    for (Database.Error err : contactResult.getErrors()) {
                        CreateLogMessage.logMessageRecord('ERAPLoginController', 'processAccountCreation', 
                            'Failed to update contact with Person Account: ' + err.getMessage(), 'ERROR');
                    }
                }
            }
        }
    }
    
    /** @description Logs account creation errors */
    public static void logAccountCreationErrors(List<Database.Error> errors) {
        for (Database.Error err : errors) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'createAccount', 
                'Account creation failed: ' + err.getMessage(), 'ERROR');
        }
    }
    
    /** @description Determines master contact based on simplified 4-step business rules:
     * 0. Filter out inactive contacts (name contains "Inactive")
     * 1. Portal Contact (most recent if multiple) - if newly created is portal contact then it is the Master
     * 2. HoH Contact using Is_HOH__c field (most recent if multiple)  
     * 3. Most recent contact (fallback)
     */
    public static Contact determineMasterContact(List<Contact> contacts, Map<Id, Boolean> contactToHoHMap, Map<Id, Boolean> contactToPortalMap) {
        if (contacts == null || contacts.isEmpty()) {
            return null;
        }
        
        // Step 0: Filter out inactive contacts (name contains "Inactive")
        List<Contact> activeContacts = new List<Contact>();
        for (Contact con : contacts) {
            if (!isInactiveContact(con)) {
                activeContacts.add(con);
            } 
        }
        
        // If all contacts are inactive, fall back to original list to avoid null pointer
        if (activeContacts.isEmpty()) {
            activeContacts = contacts;
        }
        
        Contact masterContact = null;
        String determinationReason = '';
        
        // Step 1: Check for Portal Contacts (FIRST PRECEDENCE)
        List<Contact> portalContacts = new List<Contact>();
        for (Contact con : activeContacts) {
            Boolean hasPortal = contactToPortalMap.get(con.Id);
            if (hasPortal != null && hasPortal == true) {
                portalContacts.add(con);
            }
        }
        
        if (!portalContacts.isEmpty()) {
            // Find most recent portal contact
            masterContact = findMostRecentContact(portalContacts);
            determinationReason = 'Step 1: Portal Contact (most recent)';
            return masterContact;
        }
        
        // Step 2: Check for HoH Contacts using Is_HOH__c field
        List<Contact> hohContacts = new List<Contact>();
        for (Contact con : activeContacts) {
            if (con.Is_HOH__c == true) {
                hohContacts.add(con);
            }
        }
        
        if (!hohContacts.isEmpty()) {
            // Find most recent HoH contact
            masterContact = findMostRecentContact(hohContacts);
            determinationReason = 'Step 2: HoH Contact using Is_HOH__c (most recent)';
            return masterContact;
        }
        
        // Step 3: Most recent contact (fallback)
        masterContact = findMostRecentContact(activeContacts);
        determinationReason = 'Step 3: Most recent contact (fallback)';
        
        return masterContact;
    }
    
    /** @description Overloaded method for backward compatibility - calls main method with empty portal map */
    private static Contact determineMasterContact(List<Contact> contacts, Map<Id, Boolean> contactToHoHMap) {
        Map<Id, Boolean> emptyPortalMap = new Map<Id, Boolean>();
        return determineMasterContact(contacts, contactToHoHMap, emptyPortalMap);
    }
    
    /** @description Checks if contact is inactive based on name containing "inactive" */
    private static Boolean isInactiveContact(Contact con) {
        if (String.isBlank(con.Name)) {
            return false;
        }
        return con.Name.toLowerCase().contains('inactive');
    }
    
    /** @description Finds most recently created contact from a group */
    private static Contact findMostRecentContact(List<Contact> groupContacts) {
        if (groupContacts == null || groupContacts.isEmpty()) {
            return null;
        }
        
        Contact mostRecentContact = groupContacts[0];
        for (Contact con : groupContacts) {
            if (con.CreatedDate > mostRecentContact.CreatedDate) {
                mostRecentContact = con;
            }
        }

        return mostRecentContact;
    }
    
    /** @description Finds existing Person Account from matching contacts or creates new one if none exists */
    private static Id findExistingPersonAccount(List<Contact> contacts, Contact masterContact) {
        // First, look for existing master contacts (Contact_Duplicate_Type__c = 'Master') with Person_Account__c
        for (Contact con : contacts) {
            if (con.Contact_Duplicate_Type__c == 'Master' && String.isNotBlank(con.Person_Account__c)) {
                return con.Person_Account__c;
            }
        }
        
        // If no existing Person Account found, create a new one
        Id newPersonAccountId = createPersonAccountForMaster(masterContact);
        
        if (newPersonAccountId != null) {
            return newPersonAccountId;
        } else {
            return null;
        }
    }
    
    /** @description Creates Person Account for master contact */
    private static Id createPersonAccountForMaster(Contact masterContact) {
        try {
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('Person').getRecordTypeId();
            
            Account personAccount = new Account(
                FirstName = masterContact.FirstName,
                LastName = masterContact.LastName,
                RecordTypeId = recordTypeId,
                Master_Contact__pc = masterContact.Id,
                OwnerId = System.Label.AdminIdTaskcreation
            );
            
            insert personAccount;
            
            return personAccount.Id;
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'createPersonAccountForMaster', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
            return null;
        }
    }
    
    /** @description Collects matching contact IDs from duplicate results */
    private static Set<Id> collectMatchingContactIds(Datacloud.FindDuplicatesResult result, Contact currentContact, String matchType) {
        Set<Id> matchingIds = new Set<Id>();
        matchType = matchType == 'Exact' ? 'Exact_Match' : 'Fuzzy_Match';
        if (!result.isSuccess()) {
            return matchingIds;
        }
        
        // Combine all nested loops into single method
        for (Datacloud.DuplicateResult dupResult : result.getDuplicateResults()) {
            for (Datacloud.MatchResult matchResult : dupResult.getMatchResults()) {
                if (matchResult.isSuccess() && !matchResult.getMatchRecords().isEmpty() && dupResult.duplicateRule == matchType) {
                    for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
                        SObject record = matchRecord.getRecord();
                        if (record instanceof Contact) {
                            matchingIds.add(record.Id);
                        }
                    }
                }
            }
        }
        
        return matchingIds;
    }
    
    /** @description Processes bulk matches without SOQL in loops */
    public static void processBulkMatches(Map<Id, Contact> allMatchingContacts,
                                          List<Datacloud.FindDuplicatesResult> results,
                                          List<Contact> contactsToProcess) {
        
        List<Contact> allContactsToUpdate = new List<Contact>();
        Set<Id> processedContactIds = new Set<Id>(); // Track processed contacts to avoid duplicates
        Map<Id, Id> masterChanges = new Map<Id, Id>(); // Track master changes: oldMasterId -> newMasterId
        Map<Id, Id> personAccountUpdates = new Map<Id, Id>(); // Track Person Account updates: personAccountId -> newMasterContactId
        
        // Query portal status upfront to avoid SOQL in loops
        Set<Id> allContactIds = allMatchingContacts.keySet();
        Map<Id, Boolean> contactToPortalMap = queryPortalStatusForContacts(allContactIds);
        
        // BULKIFIED: Collect all Master_Contact__c IDs that might need to be queried upfront
        Set<Id> masterContactIdsToQuery = new Set<Id>();
        for (Contact con : allMatchingContacts.values()) {
            if (con.Master_Contact__c != null && !allMatchingContacts.containsKey(con.Master_Contact__c)) {
                masterContactIdsToQuery.add(con.Master_Contact__c);
            }
        }
        
        // Query all master contacts upfront OUTSIDE the loop
        Map<Id, Contact> additionalMasterContacts = new Map<Id, Contact>();
        if (!masterContactIdsToQuery.isEmpty()) {
            try {
                additionalMasterContacts = new Map<Id, Contact>([
                    SELECT Id, FirstName, LastName, Name, Person_Account__c, Contact_Match_Type__c, 
                           Master_Contact__c, Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c
                    FROM Contact 
                    WHERE Id IN :masterContactIdsToQuery 
                    AND IsPersonAccount != true
                    WITH SECURITY_ENFORCED 
                    LIMIT 10000
                ]);
            } catch (Exception ex) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'processBulkMatches', 
                    'Error querying additional master contacts: ' + ex.getMessage(), 'ERROR');
            }
        }
        
        // BULKIFIED: Pre-collect Person Account IDs that may need remaining contacts queried
        // This is for Exact Master -> Fuzzy transition scenario
        Set<Id> personAccountIdsToQuery = new Set<Id>();
        Set<Id> leavingContactIds = new Set<Id>();
        for (Integer i = 0; i < results.size() && i < contactsToProcess.size(); i++) {
            Contact currentContact = contactsToProcess[i];
            Contact contactWithFullInfo = allMatchingContacts.get(currentContact.Id);
            String matchType = determineContactMatchType(results[i], currentContact);
            
            // Check for Exact Master transitioning to Fuzzy scenario
            if (matchType == 'Fuzzy' && contactWithFullInfo != null && 
                contactWithFullInfo.Contact_Match_Type__c == 'Exact' && 
                contactWithFullInfo.Contact_Duplicate_Type__c == 'Master' &&
                String.isNotBlank(contactWithFullInfo.Person_Account__c)) {
                personAccountIdsToQuery.add(contactWithFullInfo.Person_Account__c);
                leavingContactIds.add(currentContact.Id);
            }
        }
        
        // BULKIFIED: Query all remaining contacts for affected Person Accounts in ONE query
        Map<Id, List<Contact>> remainingContactsByPersonAccount = new Map<Id, List<Contact>>();
        if (!personAccountIdsToQuery.isEmpty()) {
            try {
                List<Contact> allRemainingContacts = [
                    SELECT Id, FirstName, LastName, Name, Contact_Match_Type__c, 
                           Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c, Person_Account__c
                    FROM Contact 
                    WHERE Person_Account__c IN :personAccountIdsToQuery 
                    AND Id NOT IN :leavingContactIds
                    AND Contact_Type__c IN ('Household', '', NULL)
                    AND IsPersonAccount != true
                    WITH SECURITY_ENFORCED 
                    LIMIT 50000
                ];
                
                // Group by Person Account
                for (Contact con : allRemainingContacts) {
                    if (!remainingContactsByPersonAccount.containsKey(con.Person_Account__c)) {
                        remainingContactsByPersonAccount.put(con.Person_Account__c, new List<Contact>());
                    }
                    remainingContactsByPersonAccount.get(con.Person_Account__c).add(con);
                }
                
                // Query portal status for all remaining contacts upfront
                Set<Id> remainingContactIds = new Set<Id>();
                for (Contact con : allRemainingContacts) {
                    remainingContactIds.add(con.Id);
                }
                if (!remainingContactIds.isEmpty()) {
                    Map<Id, Boolean> remainingPortalMap = queryPortalStatusForContacts(remainingContactIds);
                    // Merge into main portal map
                    contactToPortalMap.putAll(remainingPortalMap);
                }
            } catch (Exception ex) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'processBulkMatches', 
                    'Error querying remaining contacts for Person Accounts: ' + ex.getMessage(), 'ERROR');
            }
        }
        
        // BULKIFIED: Pre-collect all missing fuzzy contact IDs for Exact Master -> Fuzzy transition
        // This avoids SOQL inside the main processing loop
        Set<Id> allMissingFuzzyIds = new Set<Id>();
        for (Integer i = 0; i < results.size() && i < contactsToProcess.size(); i++) {
            Contact currentContact = contactsToProcess[i];
            Contact contactWithFullInfo = allMatchingContacts.get(currentContact.Id);
            String matchType = determineContactMatchType(results[i], currentContact);
            
            // Check for Exact Master transitioning to Fuzzy scenario
            if (matchType == 'Fuzzy' && contactWithFullInfo != null && 
                contactWithFullInfo.Contact_Match_Type__c == 'Exact' && 
                contactWithFullInfo.Contact_Duplicate_Type__c == 'Master' &&
                String.isNotBlank(contactWithFullInfo.Person_Account__c)) {
                
                // Get the fuzzy contacts that this contact now matches with
                Set<Id> fuzzyMatchingIds = collectMatchingContactIds(results[i], currentContact, 'Fuzzy');
                
                // Collect IDs that are NOT in allMatchingContacts
                for (Id fuzzyId : fuzzyMatchingIds) {
                    if (!allMatchingContacts.containsKey(fuzzyId) && fuzzyId != currentContact.Id) {
                        allMissingFuzzyIds.add(fuzzyId);
                    }
                }
            }
        }
        
        // BULKIFIED: Query all missing fuzzy contacts in ONE query outside the loop
        Map<Id, Contact> missingFuzzyContactsMap = new Map<Id, Contact>();
        if (!allMissingFuzzyIds.isEmpty()) {
            try {
                List<Contact> missingFuzzyContacts = [
                    SELECT Id, FirstName, LastName, Name, Person_Account__c, Contact_Match_Type__c,
                           Master_Contact__c, Contact_Duplicate_Type__c, CreatedDate, Is_HOH__c,
                           SSN__c, Birth_Date__c
                    FROM Contact
                    WHERE Id IN :allMissingFuzzyIds
                    AND Contact_Type__c IN ('Household', '', NULL)
                    AND IsPersonAccount != true
                    WITH SECURITY_ENFORCED
                    LIMIT 50000
                ];
                
                for (Contact con : missingFuzzyContacts) {
                    missingFuzzyContactsMap.put(con.Id, con);
                }
            } catch (Exception ex) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'processBulkMatches',
                    'Error querying missing fuzzy contacts: ' + ex.getMessage(), 'ERROR');
            }
        }

        // Process each contact's matches
        for (Integer i = 0; i < results.size() && i < contactsToProcess.size(); i++) {
            Contact currentContact = contactsToProcess[i];

            // Skip if this contact has already been processed as part of another group
            if (processedContactIds.contains(currentContact.Id)) {
                continue;
            }
            
            String matchType = determineContactMatchType(results[i], currentContact);
            
            // Get the contact with full info from allMatchingContacts
            Contact contactWithFullInfo = allMatchingContacts.get(currentContact.Id);
            
            // NEW: Check for Exact Duplicate transitioning to Fuzzy scenario
            // This happens when a contact was previously Exact Duplicate but now matches as Fuzzy
            if (matchType == 'Fuzzy' && contactWithFullInfo != null && 
                contactWithFullInfo.Contact_Match_Type__c == 'Exact' && 
                contactWithFullInfo.Contact_Duplicate_Type__c == 'Duplicate' &&
                contactWithFullInfo.Master_Contact__c != null) {
                
                // Get the previous master contact from pre-queried maps (no SOQL in loop)
                Contact previousMaster = allMatchingContacts.get(contactWithFullInfo.Master_Contact__c);
                if (previousMaster == null) {
                    previousMaster = additionalMasterContacts.get(contactWithFullInfo.Master_Contact__c);
                }
                
                // Handle the Exact-to-Fuzzy transition
                if (previousMaster != null) {
                    handleExactToFuzzyTransition(contactWithFullInfo, previousMaster, allContactsToUpdate, allMatchingContacts);
                    processedContactIds.add(currentContact.Id);
                    
                    continue; // Skip normal processing for this contact
                }
            }
            
            // NEW: Check for Unique Master transitioning to Fuzzy scenario
            // This happens when a contact was previously Unique Master but now matches as Fuzzy
            if (matchType == 'Fuzzy' && contactWithFullInfo != null && 
                contactWithFullInfo.Contact_Match_Type__c == 'Unique' && 
                contactWithFullInfo.Contact_Duplicate_Type__c == 'Master') {
                
                // Get the fuzzy contacts that this contact now matches with
                Set<Id> fuzzyMatchingIds = collectMatchingContactIds(results[i], currentContact, 'Fuzzy');
                
                // Find the first matched fuzzy contact to determine the master
                Contact matchedFuzzyContact = null;
                for (Id matchedId : fuzzyMatchingIds) {
                    if (matchedId != currentContact.Id) {
                        matchedFuzzyContact = allMatchingContacts.get(matchedId);
                        if (matchedFuzzyContact == null) {
                            matchedFuzzyContact = additionalMasterContacts.get(matchedId);
                        }
                        if (matchedFuzzyContact != null) {
                            break;
                        }
                    }
                }
                
                // Handle the Unique-to-Fuzzy transition
                if (matchedFuzzyContact != null) {
                    handleUniqueToFuzzyTransition(contactWithFullInfo, matchedFuzzyContact, allContactsToUpdate);
                    processedContactIds.add(currentContact.Id);
                   
                    continue; // Skip normal processing for this contact
                }
            }
            
            // NEW: Check for Exact Master transitioning to Fuzzy scenario
            // This happens when a contact was previously Exact Master but now matches as Fuzzy
            if (matchType == 'Fuzzy' && contactWithFullInfo != null && 
                contactWithFullInfo.Contact_Match_Type__c == 'Exact' && 
                contactWithFullInfo.Contact_Duplicate_Type__c == 'Master' &&
                String.isNotBlank(contactWithFullInfo.Person_Account__c)) {
                
                // Get the fuzzy contacts that this contact now matches with
                Set<Id> fuzzyMatchingIds = collectMatchingContactIds(results[i], currentContact, 'Fuzzy');
                List<Contact> matchedContacts = getMatchingContactsFromBulkQuery(fuzzyMatchingIds, allMatchingContacts);
                
                // BULKIFIED: Use pre-queried missing fuzzy contacts instead of SOQL in loop
                // This happens when the fuzzy group exists but wasn't part of the current trigger batch
                for (Id fuzzyId : fuzzyMatchingIds) {
                    if (!allMatchingContacts.containsKey(fuzzyId) && fuzzyId != currentContact.Id) {
                        // Look up from pre-queried map instead of running SOQL
                        if (missingFuzzyContactsMap.containsKey(fuzzyId)) {
                            matchedContacts.add(missingFuzzyContactsMap.get(fuzzyId));
                        }
                    }
                }

                // Analyze matched contacts to determine handling approach
                Boolean hasUniqueOrExactMatch = false;
                Boolean allMatchesAreFuzzy = true;
                Contact matchedMasterContact = null;
                List<Contact> fuzzyMatchedContacts = new List<Contact>();
                
                for (Contact matchedContact : matchedContacts) {
                    if (matchedContact.Id == currentContact.Id) {
                        continue; // Skip self
                    }
                    
                    if (matchedContact.Contact_Match_Type__c == 'Unique' || matchedContact.Contact_Match_Type__c == 'Exact') {
                        hasUniqueOrExactMatch = true;
                        allMatchesAreFuzzy = false;
                        matchedMasterContact = matchedContact;
                        break;
                    } else if (matchedContact.Contact_Match_Type__c == 'Fuzzy') {
                        fuzzyMatchedContacts.add(matchedContact);
                        if (matchedContact.Contact_Duplicate_Type__c == 'Master') {
                            matchedMasterContact = matchedContact;
                        }
                    }
                }
                
                // STEP 1: Handle old Person Account - determine new master for remaining exact duplicates
                // Use pre-queried data to avoid SOQL in loop
                Id oldPersonAccountId = contactWithFullInfo.Person_Account__c;
                List<Contact> remainingContacts = remainingContactsByPersonAccount.get(oldPersonAccountId);
                handleOldPAForMasterLeavingBulk(currentContact.Id, oldPersonAccountId, remainingContacts, allContactsToUpdate, masterChanges, contactToPortalMap, personAccountUpdates);
                
                // STEP 2: Handle based on matched contact types
                if (hasUniqueOrExactMatch && matchedMasterContact != null) {
                    // Matched with Unique or Exact contact - simply update running contact
                    Id masterContactId = matchedMasterContact.Contact_Duplicate_Type__c == 'Master' ? 
                        matchedMasterContact.Id : matchedMasterContact.Master_Contact__c;
                    
                    if (masterContactId == null) {
                        masterContactId = matchedMasterContact.Id;
                    }
                    
                    Contact contactToUpdate = new Contact(
                        Id = currentContact.Id,
                        Contact_Match_Type__c = 'Fuzzy',
                        Contact_Duplicate_Type__c = 'Duplicate',
                        Master_Contact__c = masterContactId
                    );
                    
                    // UPDATED LOGIC: When Exact contacts become Fuzzy, do NOT preserve Person Account
                    // Only preserve PA for contacts that were already Fuzzy (from batch job)
                    if (contactWithFullInfo.Contact_Match_Type__c == 'Exact') {
                        // Exact contact becoming Fuzzy - blank out PA
                        contactToUpdate.Person_Account__c = null;
                    } else if (String.isBlank(contactWithFullInfo.Person_Account__c)) {
                        // Fuzzy contact without PA - set to null
                        contactToUpdate.Person_Account__c = null;
                    }
                    // If Fuzzy contact already has PA (from batch), don't set Person_Account__c field at all
                    
                    allContactsToUpdate.add(contactToUpdate);
                   
                        
                } else if (!fuzzyMatchedContacts.isEmpty()) {
                    // Matched with Fuzzy group
                    // Find the current master of the fuzzy group FIRST
                    Id currentFuzzyMasterId = null;
                    for (Contact fuzzyContact : fuzzyMatchedContacts) {
                        if (fuzzyContact.Contact_Duplicate_Type__c == 'Master') {
                            currentFuzzyMasterId = fuzzyContact.Id;
                            break;
                        } else if (fuzzyContact.Master_Contact__c != null && currentFuzzyMasterId == null) {
                            currentFuzzyMasterId = fuzzyContact.Master_Contact__c;
                        }
                    }

                    //  FIX: If fuzzy group already has a master, transitioning contact becomes Duplicate
                    // Do NOT re-run master determination - respect existing master
                    if (currentFuzzyMasterId != null) {
                        // Fuzzy group already has a master - transitioning contact becomes Duplicate
                        Contact contactToUpdate = new Contact(
                            Id = currentContact.Id,
                            Contact_Match_Type__c = 'Fuzzy',
                            Contact_Duplicate_Type__c = 'Duplicate',
                            Master_Contact__c = currentFuzzyMasterId
                        );
                        
                        // UPDATED LOGIC: When Exact contacts become Fuzzy, do NOT preserve Person Account
                        // Only preserve PA for contacts that were already Fuzzy (from batch job)
                        if (contactWithFullInfo.Contact_Match_Type__c == 'Exact') {
                            // Exact contact becoming Fuzzy - blank out PA
                            contactToUpdate.Person_Account__c = null;
                        } else if (String.isBlank(contactWithFullInfo.Person_Account__c)) {
                            // Fuzzy contact without PA - set to null
                            contactToUpdate.Person_Account__c = null;
                        }
                        // If Fuzzy contact already has PA (from batch), don't set Person_Account__c field at all
                        
                        allContactsToUpdate.add(contactToUpdate);
                        processedContactIds.add(currentContact.Id);

                    } else {
                        // No master in fuzzy group - re-run master determination on combined group
                        List<Contact> combinedGroup = new List<Contact>();
                        combinedGroup.add(contactWithFullInfo);
                        combinedGroup.addAll(fuzzyMatchedContacts);

                        Contact newMaster = determineMasterContact(combinedGroup, new Map<Id, Boolean>(), contactToPortalMap);

                        if (newMaster != null) {
                            // Update all contacts in the combined group
                            for (Contact con : combinedGroup) {
                                Boolean isMaster = (con.Id == newMaster.Id);
                                Contact contactToUpdate = new Contact(
                                    Id = con.Id,
                                    Contact_Match_Type__c = 'Fuzzy',
                                    Contact_Duplicate_Type__c = isMaster ? 'Master' : 'Duplicate',
                                    Master_Contact__c = isMaster ? null : newMaster.Id
                                );

                                // UPDATED LOGIC: When Exact contacts become Fuzzy, do NOT preserve Person Account
                                // Only preserve PA for contacts that were already Fuzzy (from batch job)
                                if (con.Id == currentContact.Id) {
                                    if (con.Contact_Match_Type__c == 'Exact') {
                                        // Exact contact becoming Fuzzy - blank out PA
                                        contactToUpdate.Person_Account__c = null;
                                    } else if (String.isBlank(con.Person_Account__c)) {
                                        // Fuzzy contact without PA - set to null
                                        contactToUpdate.Person_Account__c = null;
                                    }
                                    // If Fuzzy contact already has PA (from batch), don't set Person_Account__c field at all
                                }

                                allContactsToUpdate.add(contactToUpdate);
                                processedContactIds.add(con.Id);
                            }

                            CreateLogMessage.logMessageRecord('ERAPLoginController', 'processBulkMatches',
                                'Exact Master ' + currentContact.Id + ' joined fuzzy group (no existing master). ' +
                                'New Master determined: ' + newMaster.Id, 'INFO');
                        }
                    }
                } else {
                    // No valid matches found - just update to Fuzzy with no master
                    Contact contactToUpdate = new Contact(
                        Id = currentContact.Id,
                        Contact_Match_Type__c = 'Fuzzy',
                        Contact_Duplicate_Type__c = 'Master',  // Becomes master of new fuzzy group
                        Master_Contact__c = null
                    );
                    
                    // UPDATED LOGIC: When Exact contacts become Fuzzy, do NOT preserve Person Account
                    // Only preserve PA for contacts that were already Fuzzy (from batch job)
                    if (contactWithFullInfo.Contact_Match_Type__c == 'Exact') {
                        // Exact contact becoming Fuzzy - blank out PA
                        contactToUpdate.Person_Account__c = null;
                    } else if (String.isBlank(contactWithFullInfo.Person_Account__c)) {
                        // Fuzzy contact without PA - set to null
                        contactToUpdate.Person_Account__c = null;
                    }
                    // If Fuzzy contact already has PA (from batch), don't set Person_Account__c field at all
                    
                    allContactsToUpdate.add(contactToUpdate);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'processBulkMatches', 
                        'Exact Master ' + currentContact.Id + ' has no valid fuzzy matches. ' +
                        'Updated to Fuzzy Master.', 'WARNING');
                }
                
                processedContactIds.add(currentContact.Id);
                continue; // Skip normal processing for this contact
            }
            
            if (matchType == 'Exact' || matchType == 'Fuzzy') {
                Set<Id> matchingIds = collectMatchingContactIds(results[i], currentContact, matchType);
                List<Contact> matchingContacts = getMatchingContactsFromBulkQuery(matchingIds, allMatchingContacts);
                
                //  FIX: Always include the processing contact in the matching contacts list
                // This ensures that when the second case is submitted, the processing contact is included with existing matches
                Boolean processingContactIncluded = false;
                for (Contact con : matchingContacts) {
                    if (con.Id == currentContact.Id) {
                        processingContactIncluded = true;
                        break;
                    }
                }
                
                // If processing contact is not in the matching contacts, add it
                if (!processingContactIncluded && allMatchingContacts.containsKey(currentContact.Id)) {
                    matchingContacts.add(allMatchingContacts.get(currentContact.Id));
                }
                
                if (!matchingContacts.isEmpty()) {
                    // Mark all contacts in this group as processed WITHIN THIS TRANSACTION ONLY
                    // This ensures each contact is only processed once per transaction but allows reprocessing in subsequent transactions
                    for (Contact con : matchingContacts) {
                        processedContactIds.add(con.Id);
                    }
                                        if (matchType == 'Fuzzy') {
                        processFuzzyMatchGroup(matchingContacts, allContactsToUpdate, contactToPortalMap);
                                        } else if (matchType == 'Exact') {
                        processExactMatchGroup(matchingContacts, allContactsToUpdate, contactToPortalMap, masterChanges, currentContact, personAccountUpdates);
                    }
                }
            }
        }
        
                // Process all master changes in bulk OUTSIDE the loop to avoid SOQL in loops
        if (!masterChanges.isEmpty()) {
            processBulkMasterChanges(masterChanges, allContactsToUpdate);
        }
        
        //  FIX: Bulk update Person Accounts OUTSIDE the loop to avoid DML in loops
        if (!personAccountUpdates.isEmpty()) {
            updatePersonAccountsMasterContactBulk(personAccountUpdates);
        }
        
        // Bulk update all contacts
        if (!allContactsToUpdate.isEmpty()) {
            // Collect duplicate contact IDs that need PA field sync (for async processing)
            Set<Id> duplicateContactIdsForPASync = new Set<Id>();
            for (Contact con : allContactsToUpdate) {
                if (con.Person_Account__c != null) {
                    duplicateContactIdsForPASync.add(con.Id);
                }
            }
            
            // Update contacts with match types synchronously
            updateContactsWithMatchTypes(allContactsToUpdate);
            
            // Sync PA fields asynchronously to avoid duplicate contact issues
            if (!duplicateContactIdsForPASync.isEmpty()) {
                syncPAFieldsToContactsAsync(duplicateContactIdsForPASync);
            }
        }
    }
    
    /** @description Queries portal status for all contacts upfront to avoid SOQL in loops 
     * Returns map with contact ID as key and boolean indicating if contact has portal user */
    public static Map<Id, Boolean> queryPortalStatusForContacts(Set<Id> contactIds) {
        Map<Id, Boolean> contactToPortalMap = new Map<Id, Boolean>();
        
        if (contactIds.isEmpty()) {
            return contactToPortalMap;
        }
        
        try {
            // Initialize all contacts as non-portal
            for (Id contactId : contactIds) {
                contactToPortalMap.put(contactId, false);
            }
            
            // Query Users to find which contacts have portal access
            List<User> portalUsers = [SELECT ContactId 
                                     FROM User 
                                     WHERE ContactId IN :contactIds 
                                     AND IsActive = true
                                     WITH USER_MODE LIMIT 10000] ;
            
            // Mark contacts that have portal users
            for (User u : portalUsers) {
                if (u.ContactId != null) {
                    contactToPortalMap.put(u.ContactId, true);
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'queryPortalStatusForContacts', 
                'Error querying Users for portal: ' + ex.getMessage(), 'ERROR');
        }
        
        return contactToPortalMap;
    }
    
    /** @description Gets matching contacts from bulk query results */
    public static List<Contact> getMatchingContactsFromBulkQuery(Set<Id> matchingIds, Map<Id, Contact> allMatchingContacts) {
        List<Contact> matchingContacts = new List<Contact>();
        for (Id contactId : matchingIds) {
            if (allMatchingContacts.containsKey(contactId)) {
                matchingContacts.add(allMatchingContacts.get(contactId));
            }
        }
        return matchingContacts;
    }
    
            /** @description Processes exact match group without individual SOQL queries 
         * Enhanced to handle fuzzy contacts in exact groups per business requirements */
    public static void processExactMatchGroup(List<Contact> matchingContacts, List<Contact> allContactsToUpdate, Map<Id, Boolean> contactToPortalMap, Map<Id, Id> masterChanges, Contact processingContact, Map<Id, Id> personAccountUpdates) {
        if (matchingContacts.isEmpty()) {
            return;
        }
        
                // Find fuzzy master if there are fuzzy contacts in the group
        Boolean hasFuzzyContact = false;
        Contact fuzzyMasterContact = null;
        Boolean processingContactWasFuzzy = false;
        
        for (Contact con : matchingContacts) {
            if (con.Contact_Match_Type__c == 'Fuzzy') {
                if (con.Id == processingContact.Id) {
                    processingContactWasFuzzy = true;
                } else {
                    hasFuzzyContact = true;
                    fuzzyMasterContact = con;
                }
            }
        }
        
        // Enhanced master determination logic for exact matches
        Contact masterContact = null;
        Id personAccountId = null;
        Contact oldMasterContact = null;
        
            if(!hasFuzzyContact){
            // Find existing exact master if any
            for (Contact con : matchingContacts) {
                if (con.Contact_Match_Type__c == 'Exact' && con.Contact_Duplicate_Type__c == 'Master') {
                    oldMasterContact = con;
                    break;
                }
            }
            
            // Rerun master determination rules for exact matches
            masterContact = determineMasterContact(matchingContacts, new Map<Id, Boolean>(), contactToPortalMap);
            personAccountId = findExistingPersonAccount(matchingContacts, masterContact);
            
            // If master changed, collect the change for bulk processing outside the loop
            if (oldMasterContact != null && oldMasterContact.Id != masterContact.Id) {
                masterChanges.put(oldMasterContact.Id, masterContact.Id);
            }
        }
        
        // Update all contacts based on enhanced business rules
        Contact groupMaster = null;
        Boolean masterChangeDetected = false;
        
        for (Contact con : matchingContacts) {
            Boolean isMaster = (masterContact != null && con.Id == masterContact.Id);
            String finalMatchType;
            String finalDuplicateType;
            Id finalMasterContactId;
            Id finalPersonAccountId;
            
            // Apply enhanced business rules
            if (hasFuzzyContact && fuzzyMasterContact != null) {
                // ISSUE 2 FIX: When fuzzy contacts now match as Exact (e.g., Phone/Email updated to match),
                // they should be UPGRADED to Exact match type and get a Person Account.
                // This method is called for EXACT matches, so fuzzy contacts in this group are now exact matches.
                
                if (groupMaster == null) {
                    groupMaster = determineMasterContact(matchingContacts, new Map<Id, Boolean>(), contactToPortalMap);
                    
                    //  FIX: Track master changes for bulk processing of related fuzzy contacts
                    Id oldFuzzyMasterId = null;
                    if (fuzzyMasterContact.Contact_Duplicate_Type__c == 'Master') {
                        oldFuzzyMasterId = fuzzyMasterContact.Id;
                    } else if (fuzzyMasterContact.Master_Contact__c != null) {
                        oldFuzzyMasterId = fuzzyMasterContact.Master_Contact__c;
                    }
                    
                    // If master changed from the old fuzzy master, track the change
                    if (oldFuzzyMasterId != null && oldFuzzyMasterId != groupMaster.Id) {
                        masterChanges.put(oldFuzzyMasterId, groupMaster.Id);
                        masterChangeDetected = true;
                    }
                    
                    // ISSUE 2 FIX: Create Person Account for the group since they are now Exact matches
                    // Find existing Person Account or create new one for the master
                    personAccountId = findExistingPersonAccount(matchingContacts, groupMaster);
                }
                
                Boolean isGroupMaster = (con.Id == groupMaster.Id);
                
                // ISSUE 2 FIX: UPGRADE fuzzy contacts to Exact since they now match exactly
                // This happens when Phone/Email is updated to create an exact match between fuzzy contacts
                finalMatchType = 'Exact';
                finalDuplicateType = isGroupMaster ? 'Master' : 'Duplicate';
                finalMasterContactId = isGroupMaster ? null : groupMaster.Id;
                finalPersonAccountId = personAccountId; // Assign Person Account to all exact matches

            } else {
                // Normal exact match processing
                finalMatchType = 'Exact';
                finalDuplicateType = isMaster ? 'Master' : 'Duplicate';
                finalMasterContactId = isMaster ? null : masterContact.Id;
                finalPersonAccountId = personAccountId;

            }
            
            Contact contactToUpdate = new Contact(
                Id = con.Id,
                Contact_Match_Type__c = finalMatchType,
                Contact_Duplicate_Type__c = finalDuplicateType,
                Master_Contact__c = (con.Id == finalMasterContactId) ? null : finalMasterContactId,
                Person_Account__c = finalPersonAccountId
            );
            
            allContactsToUpdate.add(contactToUpdate);

        }
        
                //  FIX: Collect Person Account updates instead of performing DML in loop
        // Update the Person Account's Master_Contact__c field to point to the master contact
        // ISSUE 2 FIX: Also update when fuzzy contacts are upgraded to exact (hasFuzzyContact case)
        if (personAccountId != null) {
            // Determine the correct master contact ID for the Person Account update
            Id masterIdForPA = hasFuzzyContact ? (groupMaster != null ? groupMaster.Id : null) : (masterContact != null ? masterContact.Id : null);
            if (masterIdForPA != null) {
                personAccountUpdates.put(personAccountId, masterIdForPA);
            }
        }
    }
    
        /** @description Processes fuzzy match group with Person Account detection
         * BUSINESS RULES:
         * 1. Check whole group for Person Account presence
         * 2. If any contact has Person Account → Mark non-exact contacts as Duplicate, Match Type: Fuzzy, Master Contact: existing master
         * 3. If no Person Account found → Run master determination rules, fuzzy contact can be determined as master
         * 4. NEVER change exact match types to fuzzy
         * 5. Fuzzy contacts should not have Person Account */
    public static void processFuzzyMatchGroup(List<Contact> matchingContacts, List<Contact> allContactsToUpdate, Map<Id, Boolean> contactToPortalMap) {
        if (matchingContacts.isEmpty()) {
            return;
        }
        
        // Separate contacts by match type to enforce business rule
        List<Contact> exactMatchContacts = new List<Contact>();
        List<Contact> nonExactContacts = new List<Contact>();
        
        for (Contact con : matchingContacts) {
            if (con.Contact_Match_Type__c == 'Exact') {
                exactMatchContacts.add(con);
            } else {
                nonExactContacts.add(con);
            }
        }
        
        // STEP 1: Check WHOLE GROUP for Person Account presence
        Contact existingMasterWithPA = null;
        for (Contact con : matchingContacts) {
            if (String.isNotBlank(con.Person_Account__c) && con.Contact_Duplicate_Type__c == 'Master') {
                existingMasterWithPA = con;
                break;
            }
        }
        
        if (existingMasterWithPA != null) {
            // REQUIREMENT 1: Person Account exists in group - mark non-exact contacts as duplicates
            
            for (Contact con : nonExactContacts) {
                if (con.Id != existingMasterWithPA.Id) {
                    Contact contactToUpdate = new Contact(
                        Id = con.Id,
                        Contact_Match_Type__c = 'Fuzzy',
                        Contact_Duplicate_Type__c = existingMasterWithPA.Id == con.Id? 'Master':'Duplicate',
                        Master_Contact__c = existingMasterWithPA.Id
                    );
                    
                    //  FIX: Only set Person_Account__c = null for contacts that don't already have one
                    // This preserves Person Accounts from previous exact matches
                    if (String.isBlank(con.Person_Account__c)) {
                        contactToUpdate.Person_Account__c = null;
                    } 
                    allContactsToUpdate.add(contactToUpdate);
                }
            }
            
            // REQUIREMENT 3: Exact matches maintain their existing relationships (no updates)

        } else {
            // REQUIREMENT 2: No Person Account found in whole group - run master determination rules
            // NEW LOGIC: For fuzzy groups with no PA, run master rules and fuzzy contact can be determined as master
            Contact determinedMaster = determineMasterContact(matchingContacts, new Map<Id, Boolean>(), contactToPortalMap);

            // Process all contacts in the group based on master determination
            for (Contact con : matchingContacts) {
                Boolean isMaster = (con.Id == determinedMaster.Id);
                String finalMatchType;
                String finalDuplicateType;
                Id finalMasterContactId;
                
                if (con.Contact_Match_Type__c == 'Exact') {
                    // Exact matches maintain their type but may become duplicates if not selected as master
                    finalMatchType = 'Exact';
                    finalDuplicateType = isMaster ? 'Master' : 'Duplicate';
                    finalMasterContactId = isMaster ? null : determinedMaster.Id;
                } else {
                    // Fuzzy contacts can now become masters when no PA exists in group
                    finalMatchType = 'Fuzzy';
                    finalDuplicateType = isMaster ? 'Master' : 'Duplicate';
                    finalMasterContactId = isMaster ? null : determinedMaster.Id;
                }
                
                Contact contactToUpdate = new Contact(
                    Id = con.Id,
                    Contact_Match_Type__c = finalMatchType,
                    Contact_Duplicate_Type__c = finalDuplicateType,
                    Master_Contact__c = finalMasterContactId
                );
                
                //  FIX: Only set Person_Account__c = null for contacts that don't already have one
                // This preserves Person Accounts from previous exact matches
                if (String.isBlank(con.Person_Account__c)) {
                    contactToUpdate.Person_Account__c = null;
                } 
                
                allContactsToUpdate.add(contactToUpdate);
            }
        }
        
        // Note: Person Account updates are not performed for fuzzy matches
        // Staff will manually determine Person Account relationships
    }
    
    /** @description Updates Person Account's Master_Contact__c field to point to the new master contact */
    public static void updatePersonAccountMasterContact(Id personAccountId, Id newMasterContactId) {
        try {
            Account personAccountToUpdate = new Account(
                Id = personAccountId,
                Master_Contact__pc = newMasterContactId
            );
            
            Database.SaveResult updateResult = Database.update(personAccountToUpdate, false);
            
            if (!updateResult.isSuccess()){
                for (Database.Error err : updateResult.getErrors()) {
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'updatePersonAccountMasterContact', 
                        'Failed to update Person Account Master_Contact__c: ' + err.getMessage(), 'ERROR');
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updatePersonAccountMasterContact', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
        /** @description Updates multiple Person Accounts' Master_Contact__c field to point to the new master contact */
    public static void updatePersonAccountsMasterContact(Set<Id> personAccountIds, Id newMasterContactId) {
        if (personAccountIds.isEmpty()) {
            return;
        }
        
        try {
            List<Account> personAccountsToUpdate = new List<Account>();
            
            for (Id personAccountId : personAccountIds) {
                personAccountsToUpdate.add(new Account(
                    Id = personAccountId,
                    Master_Contact__pc = newMasterContactId
                ));
            }
            
            Database.SaveResult[] updateResults = Database.update(personAccountsToUpdate, false);
            
            for (Integer i = 0; i < updateResults.size(); i++) {
                Database.SaveResult updateResult = updateResults[i];
                Id personAccountId = personAccountsToUpdate[i].Id;
                
                if (!updateResult.isSuccess()) {
                    for (Database.Error err : updateResult.getErrors()) {
                        CreateLogMessage.logMessageRecord('ERAPLoginController', 'updatePersonAccountsMasterContact', 
                            'Failed to update Person Account Master_Contact__c for ' + personAccountId + ': ' + err.getMessage(), 'ERROR');
                    }
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updatePersonAccountsMasterContact', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /** @description Bulk updates Person Accounts' Master_Contact__c field using map */
    public static void updatePersonAccountsMasterContactBulk(Map<Id, Id> personAccountUpdates) {
        if (personAccountUpdates.isEmpty()) {
            return;
        }
        
        try {
            List<Account> personAccountsToUpdate = new List<Account>();
            
            for (Id personAccountId : personAccountUpdates.keySet()) {
                Id newMasterContactId = personAccountUpdates.get(personAccountId);
                if (newMasterContactId != null) {
                    personAccountsToUpdate.add(new Account(
                        Id = personAccountId,
                        Master_Contact__pc = newMasterContactId
                    ));
                }
            }
            
            if (!personAccountsToUpdate.isEmpty()) {
                Database.SaveResult[] updateResults = Database.update(personAccountsToUpdate, false);
                
                for (Integer i = 0; i < updateResults.size(); i++) {
                    Database.SaveResult updateResult = updateResults[i];
                    Id personAccountId = personAccountsToUpdate[i].Id;
                    
                    if (!updateResult.isSuccess()) {
                        for (Database.Error err : updateResult.getErrors()) {
                            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updatePersonAccountsMasterContactBulk', 
                                'Failed to update Person Account Master_Contact__c for ' + personAccountId + ': ' + err.getMessage(), 'ERROR');
                        }
                    }
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updatePersonAccountsMasterContactBulk', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /** @description Processes all master changes in bulk to avoid SOQL in loops */
    public static void processBulkMasterChanges(Map<Id, Id> masterChanges, List<Contact> allContactsToUpdate) {
        if (masterChanges.isEmpty()) {
            return;
        }
        
        try {
            // Get all old master IDs for bulk query
            Set<Id> oldMasterIds = masterChanges.keySet();
            
            //  FIX: Track contacts already in allContactsToUpdate to prevent duplicates
            Set<Id> contactsAlreadyInList = new Set<Id>();
            for (Contact con : allContactsToUpdate) {
                contactsAlreadyInList.add(con.Id);
            }
            
            // Single SOQL query to get all fuzzy contacts that need updating
            List<Contact> fuzzyContactsToUpdate = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact 
                WHERE Master_Contact__c IN :oldMasterIds 
                AND Contact_Match_Type__c = 'Fuzzy'
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            // Update all fuzzy contacts to point to their new masters (only if not already in list)
            for (Contact fuzzyContact : fuzzyContactsToUpdate) {
                Id oldMasterId = fuzzyContact.Master_Contact__c;
                Id newMasterId = masterChanges.get(oldMasterId);
                
                if (newMasterId != null && !contactsAlreadyInList.contains(fuzzyContact.Id)) {
                    Contact contactToUpdate = new Contact(
                        Id = fuzzyContact.Id,
                        Master_Contact__c = newMasterId
                    );
                    allContactsToUpdate.add(contactToUpdate);
                    contactsAlreadyInList.add(fuzzyContact.Id); // Track to prevent future duplicates
                    
                }
            }
            
            //  FIX: Update old masters to become duplicates pointing to new masters (only if not already in list)
            for (Id oldMasterId : masterChanges.keySet()) {
                Id newMasterId = masterChanges.get(oldMasterId);
                
                if (!contactsAlreadyInList.contains(oldMasterId)) {
                    Contact demotedMaster = new Contact(
                        Id = oldMasterId,
                        Contact_Match_Type__c = 'Fuzzy',
                        Contact_Duplicate_Type__c = 'Duplicate',
                        Master_Contact__c = newMasterId
                    );
                    allContactsToUpdate.add(demotedMaster);
                    contactsAlreadyInList.add(oldMasterId); // Track to prevent future duplicates
                }
            }
            
            // Log summary of changes
            for (Id oldMasterId : masterChanges.keySet()) {
                Id newMasterId = masterChanges.get(oldMasterId);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'processBulkMasterChanges', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * Handles scenarios where master contacts change SSN/DOB/Email/Phone/Name and move to different Person Accounts
     * Ensures proper master contact assignment for affected Person Accounts
     */
    public static void handleMasterContactChanges(List<Contact> newContacts, Map<Id, Contact> oldContactMap, Map<Id, String> newMatchTypes) {
        try {
            // Filter out Owner contacts from processing
            List<Contact> eligibleContacts = new List<Contact>();
            for (Contact contact : newContacts) {
                if (contact.Contact_Type__c == 'Household' || contact.Contact_Type__c == '' ||  contact.Contact_Type__c == NULL) {
                    eligibleContacts.add(contact);
                }
            }
            
            if (eligibleContacts.isEmpty()) {
                return;
            }
            
            Set<Id> affectedPersonAccountIds = new Set<Id>();
            List<Contact> contactsBecameUnique = new List<Contact>();
            
            // Identify contacts with field changes that affect duplicate detection
            for (Contact newContact : eligibleContacts) {
                Contact oldContact = oldContactMap.get(newContact.Id);
                
                if (oldContact != null) {
                    boolean ssnChanged = (newContact.SSN__c != oldContact.SSN__c);
                    boolean dobChanged = (newContact.Birth_Date__c != oldContact.Birth_Date__c);
                    boolean emailChanged = (newContact.Email != oldContact.Email);
                    boolean phoneChanged = (newContact.Phone != oldContact.Phone);
                    boolean otherPhoneChanged = (newContact.OtherPhone != oldContact.OtherPhone);
                    boolean alternateEmailChanged = (newContact.Alternate_Email__c != oldContact.Alternate_Email__c);
                    boolean firstNameChanged = (newContact.FirstName != oldContact.FirstName);
                    boolean lastNameChanged = (newContact.LastName != oldContact.LastName);
                    boolean personAccountChanged = (newContact.Person_Account__c != oldContact.Person_Account__c);

                    //  FIX: Use newly determined match types instead of old database values
                    // Check if contact became unique after any field update using the fresh match type determination
                    String newMatchType = newMatchTypes.get(newContact.Id);
                    if ((ssnChanged || dobChanged || emailChanged || phoneChanged || otherPhoneChanged || alternateEmailChanged || firstNameChanged || lastNameChanged)
                        && newMatchType == 'Unique') {
                        contactsBecameUnique.add(newContact);
                    }

                    // If any relevant field changed OR Person Account changed, collect affected Person Accounts
                    if (ssnChanged || dobChanged || emailChanged || phoneChanged || otherPhoneChanged || alternateEmailChanged || firstNameChanged || lastNameChanged || personAccountChanged) {
                        // : Add old Person Account (if it exists) - this is the key requirement
                        if (String.isNotBlank(oldContact.Person_Account__c) && (oldContact.Contact_Match_Type__c != 'Fuzzy' && newMatchType != 'Fuzzy')) {
                            affectedPersonAccountIds.add(oldContact.Person_Account__c);
                            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChanges', 
                                'Contact ' + newContact.Id + ' leaving Person Account ' + oldContact.Person_Account__c + 
                                ' - will re-evaluate master', 'INFO');
                        }
                        
                        // Add new Person Account (if it exists and different from old)
                        if (String.isNotBlank(newContact.Person_Account__c) && 
                            newContact.Person_Account__c != oldContact.Person_Account__c) {
                            affectedPersonAccountIds.add(newContact.Person_Account__c);
                            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChanges', 
                                'Contact ' + newContact.Id + ' joining Person Account ' + newContact.Person_Account__c + 
                                ' - will re-evaluate master', 'INFO');
                        }
                        
                        // : Check if the leaving contact was a master
                        if (String.isNotBlank(oldContact.Person_Account__c) && 
                            oldContact.Contact_Duplicate_Type__c == 'Master') {
                            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChanges', 
                                'MASTER CONTACT LEAVING: Contact ' + newContact.Id + ' was master of Person Account ' + 
                                oldContact.Person_Account__c + ' - forcing master re-determination', 'INFO');
                        }
                    }
                }
            }
            
            // FIRST: Handle contacts that became unique - create new Person Accounts
            if (!contactsBecameUnique.isEmpty()) {
                handleContactsBecameUnique(contactsBecameUnique, oldContactMap);
            }
            
            // SECOND: Process affected Person Accounts to ensure proper master assignment
            if (!affectedPersonAccountIds.isEmpty()) {
                rerunMasterContactRulesForPersonAccounts(affectedPersonAccountIds);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChanges', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
        /**
     * Handles contacts that became unique after field updates (SSN/DOB/Email/Phone/Name)
     * Creates new Person Accounts first, then updates contacts in single DML operation
     * BUSINESS RULES:
     * - If updated contact was Master: New master determined for existing PA, all children updated
     * - If updated contact was Duplicate: Duplicate type updated to Master for new PA
     * - Handle fuzzy masters that don't have Person Accounts - query duplicates via Master_Contact__c
     */
    public static void handleContactsBecameUnique(List<Contact> contactsBecameUnique, Map<Id, Contact> oldContactMap) {
        try {
            if (contactsBecameUnique.isEmpty()) {
                return;
            }
            
            // Step 1: Identify old Person Accounts that will lose their masters AND fuzzy master groups
            Set<Id> oldPersonAccountIds = new Set<Id>();
            Set<Id> fuzzyMasterIds = new Set<Id>();
            
            for (Contact uniqueContact : contactsBecameUnique) {
                Contact oldContact = oldContactMap.get(uniqueContact.Id);
                if (oldContact != null && oldContact.Contact_Duplicate_Type__c == 'Master') {
                    
                    if (String.isNotBlank(oldContact.Person_Account__c)) {
                        // Exact master with Person Account
                        oldPersonAccountIds.add(oldContact.Person_Account__c);
                        CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleContactsBecameUnique', 
                            'Exact master contact ' + uniqueContact.Id + ' leaving Person Account ' + oldContact.Person_Account__c + 
                            ' - will need new master determination', 'INFO');
                    } else {
                        // Fuzzy master without Person Account - need to find duplicates via Master_Contact__c
                        fuzzyMasterIds.add(uniqueContact.Id);
                    }
                }
            }
            
            // Step 2: Create Person Accounts first
            List<Account> personAccountsToCreate = new List<Account>();
            Map<Integer, Contact> indexToContactMap = new Map<Integer, Contact>();
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person').getRecordTypeId();
            
            for (Integer i = 0; i < contactsBecameUnique.size(); i++) {
                Contact uniqueContact = contactsBecameUnique[i];
                
                Account personAccount = new Account(
                    FirstName = uniqueContact.FirstName,
                    LastName = uniqueContact.LastName,
                    RecordTypeId = recordTypeId,
                    Master_Contact__pc = uniqueContact.Id,
                    OwnerId = System.Label.AdminIdTaskcreation
                );
                
                personAccountsToCreate.add(personAccount);
                indexToContactMap.put(i, uniqueContact);
            }
            
            // Step 3: Insert Person Accounts
            Database.SaveResult[] accountResults = Database.insert(personAccountsToCreate, false);
            
            // Step 4: Prepare contact updates with Person Account IDs
            List<Contact> contactsToUpdate = new List<Contact>();
            
            for (Integer i = 0; i < accountResults.size(); i++) {
                Database.SaveResult accountResult = accountResults[i];
                Contact uniqueContact = indexToContactMap.get(i);
                Contact oldContact = oldContactMap.get(uniqueContact.Id);
                
                if (accountResult.isSuccess() && oldContact != null) {
                    Id newPersonAccountId = accountResult.getId();
                    String oldDuplicateType = oldContact.Contact_Duplicate_Type__c;
                    
                    // BUSINESS RULE: All contacts that become unique become Masters of their new Person Account
                    // Whether they were previously Master or Duplicate, they become Master of new PA
                    Contact contactToUpdate = new Contact(
                        Id = uniqueContact.Id,
                        Contact_Match_Type__c = 'Unique',
                        Contact_Duplicate_Type__c = 'Master',
                        Master_Contact__c = null,
                        Person_Account__c = newPersonAccountId
                    );
                    contactsToUpdate.add(contactToUpdate);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleContactsBecameUnique', 
                        'Contact ' + uniqueContact.Id + ' updated from ' + oldDuplicateType + ' to Master (Unique) - ' +
                        'assigned to new Person Account ' + newPersonAccountId, 'INFO');
                        
                } else if (!accountResult.isSuccess()) {
                    // Log Person Account creation errors
                    for (Database.Error err : accountResult.getErrors()) {
                        CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleContactsBecameUnique', 
                            'Failed to create Person Account for contact ' + uniqueContact.Id + ': ' + err.getMessage(), 'ERROR');
                    }
                }
            }
            
            // Step 5: Update all contacts in single DML operation
            if (!contactsToUpdate.isEmpty()) {
                updateContactsWithMatchTypes(contactsToUpdate);
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleContactsBecameUnique', 
                    'Successfully processed ' + contactsToUpdate.size() + ' contacts that became unique with new Person Accounts', 'INFO');
            }
            
                        // Step 6:  - Handle old Person Accounts that lost their masters
            // This ensures existing PAs get new masters and all children are updated
            if (!oldPersonAccountIds.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleContactsBecameUnique', 
                    'Processing ' + oldPersonAccountIds.size() + ' Person Accounts that lost their masters - will determine new masters', 'INFO');
                rerunMasterContactRulesForPersonAccounts(oldPersonAccountIds);
            }
            
            // Step 7:  - Handle fuzzy master groups that lost their masters
            // Query duplicates via Master_Contact__c and determine new masters
            if (!fuzzyMasterIds.isEmpty()) {
                handleFuzzyMasterGroupsLostMasters(fuzzyMasterIds);
            }
            
            // Step 8: Update fuzzy contacts pointing to contacts that became unique
            // When an exact master becomes unique, fuzzy contacts pointing to that master need to be updated
            // to reference the new master of the old Person Account
            if (!oldPersonAccountIds.isEmpty()) {
                updateFuzzyContactsForUniqueTransition(contactsBecameUnique, oldPersonAccountIds);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleContactsBecameUnique', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
        /**
     * Handles fuzzy master groups that lost their masters
     * Queries duplicate contacts via Master_Contact__c lookup and determines new masters
     */
    public static void handleFuzzyMasterGroupsLostMasters(Set<Id> fuzzyMasterIds) {
        try {
            if (fuzzyMasterIds.isEmpty()) {
                return;
            }
            
            // Query all duplicate contacts that reference the fuzzy masters
            List<Contact> duplicateContacts = [
                SELECT Id, FirstName, LastName, Name, Contact_Match_Type__c,
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c,
                       SSN__c, Birth_Date__c
                FROM Contact
                WHERE Master_Contact__c IN :fuzzyMasterIds
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED
                LIMIT 49999
            ];
            
            if (duplicateContacts.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleFuzzyMasterGroupsLostMasters', 
                    'No duplicate contacts found for fuzzy masters: ' + fuzzyMasterIds, 'INFO');
                return;
            }
            
            // Group duplicate contacts by their old master
            Map<Id, List<Contact>> duplicatesByOldMaster = new Map<Id, List<Contact>>();
            for (Contact duplicate : duplicateContacts) {
                Id oldMasterId = duplicate.Master_Contact__c;
                if (!duplicatesByOldMaster.containsKey(oldMasterId)) {
                    duplicatesByOldMaster.put(oldMasterId, new List<Contact>());
                }
                duplicatesByOldMaster.get(oldMasterId).add(duplicate);
            }
            
            // Query portal status for all duplicate contacts upfront
            Set<Id> allDuplicateIds = new Set<Id>();
            for (Contact duplicate : duplicateContacts) {
                allDuplicateIds.add(duplicate.Id);
            }
            Map<Id, Boolean> contactToPortalMap = queryPortalStatusForContacts(allDuplicateIds);
            
            List<Contact> contactsToUpdate = new List<Contact>();
            
                        List<Contact> singleContactsToMakeUnique = new List<Contact>();
            
            // Process each fuzzy master group
            for (Id oldFuzzyMasterId : duplicatesByOldMaster.keySet()) {
                List<Contact> groupDuplicates = duplicatesByOldMaster.get(oldFuzzyMasterId);
                
                if (groupDuplicates.isEmpty()) {
                    continue;
                }
                
                // : If only one contact left, make it unique with Person Account
                if (groupDuplicates.size() == 1) {
                    Contact singleContact = groupDuplicates[0];
                    
                    // Mark as unique master - will create Person Account later
                    Contact contactToUpdate = new Contact(
                        Id = singleContact.Id,
                        Contact_Match_Type__c = 'Unique',
                        Contact_Duplicate_Type__c = 'Master',
                        Master_Contact__c = null
                    );
                    
                    contactsToUpdate.add(contactToUpdate);
                    singleContactsToMakeUnique.add(singleContact);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleFuzzyMasterGroupsLostMasters', 
                        'Single contact ' + singleContact.Id + ' remaining after fuzzy master ' + oldFuzzyMasterId + 
                        ' left - converting to Unique Master with Person Account', 'INFO');
                    
                    continue;
                }
                
                // Multiple contacts - determine new master from the duplicate group
                Contact newMaster = determineMasterContact(groupDuplicates, new Map<Id, Boolean>(), contactToPortalMap);
                
                if (newMaster == null) {
                    continue;
                }
                
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleFuzzyMasterGroupsLostMasters', 
                    'New master determined for fuzzy group: ' + newMaster.Id + ' (was duplicate of ' + oldFuzzyMasterId + ')', 'INFO');
                
                // Update all contacts in this group
                for (Contact duplicate : groupDuplicates) {
                    boolean isMaster = (duplicate.Id == newMaster.Id);
                    
                    Contact contactToUpdate = new Contact(
                        Id = duplicate.Id,
                        Contact_Duplicate_Type__c = isMaster ? 'Master' : 'Duplicate',
                        Master_Contact__c = isMaster ? null : newMaster.Id
                        // Keep existing Contact_Match_Type__c (should be 'Fuzzy')
                    );
                    
                    contactsToUpdate.add(contactToUpdate);
                }
            }
            
                        // Bulk update all contacts
            if (!contactsToUpdate.isEmpty()) {
                updateContactsWithMatchTypes(contactsToUpdate);
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleFuzzyMasterGroupsLostMasters', 
                    'Successfully updated ' + contactsToUpdate.size() + ' contacts in fuzzy master groups', 'INFO');
            }
            
            // Create Person Accounts for single contacts that became unique
            if (!singleContactsToMakeUnique.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleFuzzyMasterGroupsLostMasters', 
                    'Creating Person Accounts for ' + singleContactsToMakeUnique.size() + ' contacts that became unique after fuzzy master left', 'INFO');
                createAccount(singleContactsToMakeUnique);
            }
            
            // (Scenario 3): Handle nested fuzzy references
            // When a fuzzy master leaves, there might be other fuzzy contacts pointing to contacts in this group
            // that also need to be updated to point to the new master
            if (!duplicatesByOldMaster.isEmpty()) {
                updateNestedFuzzyReferences(fuzzyMasterIds, duplicatesByOldMaster, contactToPortalMap);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleFuzzyMasterGroupsLostMasters', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * Reruns master contact determination rules for affected Person Accounts
     * Ensures each Person Account has exactly one master contact
     */
    public static void rerunMasterContactRulesForPersonAccounts(Set<Id> personAccountIds) {
        try {
            if (personAccountIds.isEmpty()) {
                return;
            }
            
            // Query all contacts associated with affected Person Accounts
            List<Contact> allAffectedContacts = [
                SELECT Id, FirstName, LastName, Name, Person_Account__c, Contact_Match_Type__c, 
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c,
                       SSN__c, Birth_Date__c
                FROM Contact 
                WHERE Person_Account__c IN :personAccountIds 
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            // Group contacts by Person Account
            Map<Id, List<Contact>> contactsByPersonAccount = new Map<Id, List<Contact>>();
            for (Contact con : allAffectedContacts) {
                if (!contactsByPersonAccount.containsKey(con.Person_Account__c)) {
                    contactsByPersonAccount.put(con.Person_Account__c, new List<Contact>());
                }
                contactsByPersonAccount.get(con.Person_Account__c).add(con);
            }
            
            // Query portal status for all contacts upfront
            Set<Id> allContactIds = new Set<Id>();
            for (Contact con : allAffectedContacts) {
                allContactIds.add(con.Id);
            }
            Map<Id, Boolean> contactToPortalMap = queryPortalStatusForContacts(allContactIds);
            
            List<Contact> contactsToUpdate = new List<Contact>();
            Map<Id, Id> masterChanges = new Map<Id, Id>();
            
            // Process each Person Account group
            for (Id personAccountId : contactsByPersonAccount.keySet()) {
                List<Contact> groupContacts = contactsByPersonAccount.get(personAccountId);
                
                if (groupContacts.isEmpty()) {
                    continue;
                }
                
                // Find current master in the group
                Contact currentMaster = null;
                for (Contact con : groupContacts) {
                    if (con.Contact_Duplicate_Type__c == 'Master') {
                        currentMaster = con;
                        break;
                    }
                }
                
                //  FIX: Always determine new master using business rules
                // This ensures that when a master contact leaves, we re-evaluate who should be the new master
                Contact newMaster = determineMasterContact(groupContacts, new Map<Id, Boolean>(), contactToPortalMap);
                
                if (newMaster == null) {
                    continue;
                }
                
                //  FIX: Always track master changes when we have a current master
                // This ensures that even if the same contact remains master, we update all relationships
                if (currentMaster != null) {
                    // If the master actually changed, track it for bulk processing
                    if (currentMaster.Id != newMaster.Id) {
                        masterChanges.put(currentMaster.Id, newMaster.Id);
                    } else {
                        CreateLogMessage.logMessageRecord('ERAPLoginController', 'rerunMasterContactRulesForPersonAccounts', 
                            'Master remains same for Person Account ' + personAccountId + ': ' + newMaster.Id, 'INFO');
                    }
                } else {
                    // No current master found, this Person Account needs a master assigned
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'rerunMasterContactRulesForPersonAccounts', 
                        'No current master found for Person Account ' + personAccountId + ', assigning new master: ' + newMaster.Id, 'INFO');
                }
                
                                // : Check if only one contact remains - convert to unique master
                if (groupContacts.size() == 1) {
                    Contact singleContact = groupContacts[0];
                    
                    Contact contactToUpdate = new Contact(
                        Id = singleContact.Id,
                        Contact_Match_Type__c = 'Unique',
                        Contact_Duplicate_Type__c = 'Master',
                        Master_Contact__c = null
                        // Keep existing Person_Account__c unchanged
                    );
                    
                    contactsToUpdate.add(contactToUpdate);
                    
                } else {
                    //  FIX: Always update all contacts in this Person Account group
                    // This ensures proper master/duplicate relationships and ONLY ONE MASTER per Person Account
                    for (Contact con : groupContacts) {
                        boolean isMaster = (con.Id == newMaster.Id);
                        
                        // : Ensure only the determined master is marked as Master, all others as Duplicate
                        Contact contactToUpdate = new Contact(
                            Id = con.Id,
                            Contact_Duplicate_Type__c = isMaster ? 'Master' : 'Duplicate',
                            Master_Contact__c = isMaster ? null : newMaster.Id
                            // Keep existing Contact_Match_Type__c and Person_Account__c unchanged
                        );
                        
                        contactsToUpdate.add(contactToUpdate);

                    }
                }
                
                // Always update Person Account's Master_Contact__c field
                updatePersonAccountMasterContact(personAccountId, newMaster.Id);
            }
            
            // Process all master changes and update contacts
            if (!masterChanges.isEmpty()) {
                updateAllDuplicatesForMasterChanges(masterChanges, contactsToUpdate);
            
            //  Update external fuzzy contacts that reference old masters but are OUTSIDE the affected Person Accounts
            // This ensures fuzzy contacts associated with the older master are updated to reference the new master
                updateFuzzyConForMasterChanges(masterChanges, personAccountIds, contactsToUpdate);
            }
            
            // Bulk update all contacts
            if (!contactsToUpdate.isEmpty()) {
                updateContactsWithMatchTypes(contactsToUpdate);
                
                // Ensure only one master per Person Account after updates
                validateSingleMasterPerPersonAccount(personAccountIds);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'rerunMasterContactRulesForPersonAccounts', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * Validates that each Person Account has exactly one master contact
     * Fixes any violations by demoting extra masters to duplicates
     */
    public static void validateSingleMasterPerPersonAccount(Set<Id> personAccountIds) {
        try {
            if (personAccountIds.isEmpty()) {
                return;
            }
            
            // Query all contacts in affected Person Accounts to check for multiple masters
            List<Contact> allContacts = [
                SELECT Id, Person_Account__c, Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate
                FROM Contact 
                WHERE Person_Account__c IN :personAccountIds 
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            // Group contacts by Person Account and identify violations
            Map<Id, List<Contact>> contactsByPersonAccount = new Map<Id, List<Contact>>();
            for (Contact con : allContacts) {
                if (!contactsByPersonAccount.containsKey(con.Person_Account__c)) {
                    contactsByPersonAccount.put(con.Person_Account__c, new List<Contact>());
                }
                contactsByPersonAccount.get(con.Person_Account__c).add(con);
            }
            
            List<Contact> contactsToFix = new List<Contact>();
            
            // Check each Person Account for multiple masters
            for (Id personAccountId : contactsByPersonAccount.keySet()) {
                List<Contact> groupContacts = contactsByPersonAccount.get(personAccountId);
                List<Contact> masters = new List<Contact>();
                
                // Find all masters in this Person Account
                for (Contact con : groupContacts) {
                    if (con.Contact_Duplicate_Type__c == 'Master') {
                        masters.add(con);
                    }
                }
                
                // If multiple masters found, fix the violation
                if (masters.size() > 1) {
                    // Keep the most recent master, demote others to duplicates
                    Contact keepMaster = findMostRecentContact(masters);
                    
                    for (Contact master : masters) {
                        if (master.Id != keepMaster.Id) {
                            // Demote this master to duplicate
                            Contact contactToFix = new Contact(
                                Id = master.Id,
                                Contact_Duplicate_Type__c = 'Duplicate',
                                Master_Contact__c = keepMaster.Id
                            );
                            contactsToFix.add(contactToFix);
                            
                        }
                    }
                } else if (masters.size() == 1) {
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'validateSingleMasterPerPersonAccount', 
                        'VALIDATION PASSED: Person Account ' + personAccountId + ' has exactly 1 master contact', 'INFO');
                }
            }
            
            // Apply fixes if any violations were found
            if (!contactsToFix.isEmpty()) {
                updateContactsWithMatchTypes(contactsToFix);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'validateSingleMasterPerPersonAccount', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * Updates all duplicate contacts when master contacts change
     * Handles both exact and fuzzy duplicate relationships
     */
    public static void updateAllDuplicatesForMasterChanges(Map<Id, Id> masterChanges, List<Contact> contactsToUpdate) {
        try {
            if (masterChanges.isEmpty()) {
                return;
            }
            
            Set<Id> oldMasterIds = masterChanges.keySet();
            
            // Track contacts already in the update list to prevent duplicates
            Set<Id> contactsAlreadyInList = new Set<Id>();
            for (Contact con : contactsToUpdate) {
                contactsAlreadyInList.add(con.Id);
            }
            
            // Query all contacts that reference the old masters
            List<Contact> duplicateContacts = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact 
                WHERE Master_Contact__c IN :oldMasterIds 
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            // Update all duplicate contacts to point to new masters
            for (Contact duplicateContact : duplicateContacts) {
                Id oldMasterId = duplicateContact.Master_Contact__c;
                Id newMasterId = masterChanges.get(oldMasterId);
                
                if (newMasterId != null && !contactsAlreadyInList.contains(duplicateContact.Id)) {
                    Contact contactToUpdate = new Contact(
                        Id = duplicateContact.Id,
                        Master_Contact__c = newMasterId
                    );
                    contactsToUpdate.add(contactToUpdate);
                    contactsAlreadyInList.add(duplicateContact.Id);
                }
            }
            
            // Update old masters to become duplicates (if not already in the list)
            for (Id oldMasterId : masterChanges.keySet()) {
                Id newMasterId = masterChanges.get(oldMasterId);
                
                if (!contactsAlreadyInList.contains(oldMasterId)) {
                    Contact demotedMaster = new Contact(
                        Id = oldMasterId,
                        Contact_Duplicate_Type__c = 'Duplicate',
                        Master_Contact__c = newMasterId
                    );
                    contactsToUpdate.add(demotedMaster);
                    contactsAlreadyInList.add(oldMasterId);
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateAllDuplicatesForMasterChanges', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * Handles master contact changes when oldContactMap is null (e.g., case moves out of draft)
     * Re-runs ALL the same logic as handleMasterContactChanges including fuzzy master handling,
     * contacts becoming unique, Person Account re-evaluation, etc.
     */
    public static void handleMasterContactChangesWithoutOldMap(List<Contact> contacts, Map<Id, String> newMatchTypes) {
        try {
            // Filter out Owner contacts from processing
            List<Contact> eligibleContacts = new List<Contact>();
            for (Contact contact : contacts) {
                if (contact.Contact_Type__c == 'Household' || contact.Contact_Type__c == '' ||  contact.Contact_Type__c == NULL) {
                    eligibleContacts.add(contact);
                }
            }
            
            if (eligibleContacts.isEmpty()) {
                return;
            }
            
            // COMPREHENSIVE LOGIC: Re-run all the same scenarios as handleMasterContactChanges
            Set<Id> affectedPersonAccountIds = new Set<Id>();
            List<Contact> contactsBecameUnique = new List<Contact>();
            Set<Id> fuzzyMasterIds = new Set<Id>();
            
            // Process each contact to identify all scenarios that need handling
            for (Contact contact : eligibleContacts) {
                String newMatchType = newMatchTypes.get(contact.Id);
                
                // SCENARIO 1: Contact became unique - same logic as original method
                if (newMatchType == 'Unique') {
                    contactsBecameUnique.add(contact);
                    
                    // : Check if this contact was a master and identify what it was leaving
                    if (contact.Contact_Duplicate_Type__c == 'Master') {
                        if (String.isNotBlank(contact.Person_Account__c)) {
                            // Exact master with Person Account leaving
                            affectedPersonAccountIds.add(contact.Person_Account__c);

                        } else {
                            // Fuzzy master without Person Account - need to find duplicates via Master_Contact__c
                            fuzzyMasterIds.add(contact.Id);
                        }
                    }
                }
                
                // SCENARIO 2: Collect all Person Account IDs for re-evaluation (same as original)
                if (String.isNotBlank(contact.Person_Account__c)) {
                    affectedPersonAccountIds.add(contact.Person_Account__c);
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChangesWithoutOldMap', 
                        'Person Account ' + contact.Person_Account__c + ' will be re-evaluated for master determination', 'INFO');
                }
            }
            
            // EXECUTE ALL THE SAME LOGIC AS handleMasterContactChanges:
            
            // FIRST: Handle contacts that became unique - create new Person Accounts
            // This is the EXACT same logic as handleContactsBecameUnique method
            if (!contactsBecameUnique.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChangesWithoutOldMap', 
                    'Processing ' + contactsBecameUnique.size() + ' contacts that became unique - creating Person Accounts', 'INFO');
                
                // Step 1: Create Person Accounts first (same as handleContactsBecameUnique)
                List<Account> personAccountsToCreate = new List<Account>();
                Map<Integer, Contact> indexToContactMap = new Map<Integer, Contact>();
                Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person').getRecordTypeId();
                
                for (Integer i = 0; i < contactsBecameUnique.size(); i++) {
                    Contact uniqueContact = contactsBecameUnique[i];
                    
                    Account personAccount = new Account(
                        FirstName = uniqueContact.FirstName,
                        LastName = uniqueContact.LastName,
                        RecordTypeId = recordTypeId,
                        Master_Contact__pc = uniqueContact.Id,
                        OwnerId = System.Label.AdminIdTaskcreation
                    );
                    
                    personAccountsToCreate.add(personAccount);
                    indexToContactMap.put(i, uniqueContact);
                }
                
                // Step 2: Insert Person Accounts
                Database.SaveResult[] accountResults = Database.insert(personAccountsToCreate, false);
                
                // Step 3: Update contacts with Person Account IDs
                List<Contact> contactsToUpdate = new List<Contact>();
                
                for (Integer i = 0; i < accountResults.size(); i++) {
                    Database.SaveResult accountResult = accountResults[i];
                    Contact uniqueContact = indexToContactMap.get(i);
                    
                    if (accountResult.isSuccess()) {
                        Id newPersonAccountId = accountResult.getId();
                        
                        // BUSINESS RULE: All contacts that become unique become Masters of their new Person Account
                        Contact contactToUpdate = new Contact(
                            Id = uniqueContact.Id,
                            Contact_Match_Type__c = 'Unique',
                            Contact_Duplicate_Type__c = 'Master',
                            Master_Contact__c = null,
                            Person_Account__c = newPersonAccountId
                        );
                        contactsToUpdate.add(contactToUpdate);
                            
                    } 
                }
                
                // Step 4: Update all contacts in single DML operation
                if (!contactsToUpdate.isEmpty()) {
                    updateContactsWithMatchTypes(contactsToUpdate);
                }
            }
            
            // SECOND: Handle fuzzy master groups that lost their masters
            // This is the EXACT same logic as handleFuzzyMasterGroupsLostMasters method
            if (!fuzzyMasterIds.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChangesWithoutOldMap', 
                    'Processing ' + fuzzyMasterIds.size() + ' fuzzy master groups that lost their masters - will determine new masters', 'INFO');
                handleFuzzyMasterGroupsLostMasters(fuzzyMasterIds);
            }
            
            // THIRD: Process affected Person Accounts to ensure proper master assignment
            // This is the EXACT same logic as rerunMasterContactRulesForPersonAccounts method
            if (!affectedPersonAccountIds.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChangesWithoutOldMap', 
                    'Processing ' + affectedPersonAccountIds.size() + ' Person Accounts that need master re-determination', 'INFO');
                rerunMasterContactRulesForPersonAccounts(affectedPersonAccountIds);
            }
            
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleMasterContactChangesWithoutOldMap',
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /** @description Handles the scenario where an Exact Duplicate becomes Fuzzy
     * Business Rules:
     * 1. Former Exact Master becomes Unique if no other Exact duplicates exist
     * 2. Former Exact Master's Person Account is PRESERVED
     * 3. Transitioning contact becomes Fuzzy Duplicate pointing to former Master
     * 4. Transitioning contact's Person Account is REMOVED
     */
    public static void handleExactToFuzzyTransition(
        Contact processingContact,
        Contact previousMaster,
        List<Contact> allContactsToUpdate,
        Map<Id, Contact> allMatchingContacts
    ) {
        if (previousMaster == null) {
            return;
        }
        
        // Check if previous Master has other Exact duplicates
        Boolean hasOtherExactDuplicates = checkForOtherExactDuplicates(
            previousMaster.Id, 
            processingContact.Id
        );
        
        // Update Contact A (previous Master)
        if (!hasOtherExactDuplicates) {
            // Contact A becomes Unique - Person Account PRESERVED
            Contact masterToUpdate = new Contact(
                Id = previousMaster.Id,
                Contact_Match_Type__c = 'Unique',
                Contact_Duplicate_Type__c = 'Master',
                Master_Contact__c = null
                // Person_Account__c NOT touched - preserved
            );
            allContactsToUpdate.add(masterToUpdate);

        }
        
        // Update Contact B (processing contact) - becomes Fuzzy Duplicate
        Contact contactToUpdate = new Contact(
            Id = processingContact.Id,
            Contact_Match_Type__c = 'Fuzzy',
            Contact_Duplicate_Type__c = 'Duplicate',
            Master_Contact__c = previousMaster.Id  // Still points to Contact A
        );
        
        // UPDATED LOGIC: When Exact contacts become Fuzzy, do NOT preserve Person Account
        // Only preserve PA for contacts that were already Fuzzy (from batch job)
        if (processingContact.Contact_Match_Type__c == 'Exact') {
            // Exact contact becoming Fuzzy - blank out PA
            contactToUpdate.Person_Account__c = null;
        } else if (String.isBlank(processingContact.Person_Account__c)) {
            // Fuzzy contact without PA - set to null
            contactToUpdate.Person_Account__c = null;
        }
        // If Fuzzy contact already has PA (from batch), don't set Person_Account__c field at all
        
        allContactsToUpdate.add(contactToUpdate);

    }
    
    /** @description Checks if a Master contact has other Exact duplicates besides the transitioning contact
     * @param masterId The ID of the Master contact
     * @param excludeContactId The ID of the contact to exclude from the count (the one transitioning to Fuzzy)
     * @return Boolean true if other Exact duplicates exist, false otherwise
     */
    public static Boolean checkForOtherExactDuplicates(Id masterId, Id excludeContactId) {
        try {
            Integer otherExactCount = [
                SELECT COUNT()
                FROM Contact
                WHERE Master_Contact__c = :masterId
                AND Contact_Match_Type__c = 'Exact'
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND Id != :excludeContactId
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
            
            return otherExactCount > 0;
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'checkForOtherExactDuplicates', 
                'Error checking for other Exact duplicates: ' + ex.getMessage(), 'ERROR');
            return false;
        }
    }
    
    /** @description Handles the scenario where a Unique Master contact becomes Fuzzy
     * Business Rules:
     * 1. Updated contact becomes Fuzzy Duplicate
     * 2. Master_Contact__c is set to the matched fuzzy contact's master (if matched is Duplicate) or the matched contact itself (if matched is Master)
     * 3. Person Account is REMOVED from the updated contact
     * @param processingContact The contact that was Unique and is now becoming Fuzzy
     * @param matchedFuzzyContact The fuzzy contact that the processing contact now matches with
     * @param allContactsToUpdate List to add contact updates to
     */
    public static void handleUniqueToFuzzyTransition(
        Contact processingContact,
        Contact matchedFuzzyContact,
        List<Contact> allContactsToUpdate
    ) {
        if (matchedFuzzyContact == null) {
            return;
        }
        
        // Determine who the master should be
        Id masterContactId = null;
        
        if (matchedFuzzyContact.Contact_Duplicate_Type__c == 'Master') {
            // Matched contact is already a Master - use it as the master
            masterContactId = matchedFuzzyContact.Id;
        } else if (matchedFuzzyContact.Contact_Duplicate_Type__c == 'Duplicate' && matchedFuzzyContact.Master_Contact__c != null) {
            // Matched contact is a Duplicate - use its master
            masterContactId = matchedFuzzyContact.Master_Contact__c;
        } else {
            // Fallback - use the matched contact as master
            masterContactId = matchedFuzzyContact.Id;
        }
        
        // Update the processing contact (former Unique Master) - becomes Fuzzy Duplicate
        Contact contactToUpdate = new Contact(
            Id = processingContact.Id,
            Contact_Match_Type__c = 'Fuzzy',
            Contact_Duplicate_Type__c = 'Duplicate',
            Master_Contact__c = masterContactId
        );
        
        // Only set Person_Account__c = null for contacts that don't already have one
        // This preserves Person Accounts created by EA_BatchCreatePersonAccForFuzzy batch job
        if (String.isBlank(processingContact.Person_Account__c)) {
            contactToUpdate.Person_Account__c = null;
        }
        
        allContactsToUpdate.add(contactToUpdate);

    }
    
    /** @description BULKIFIED: Handles the old Person Account when an Exact Master is leaving to become Fuzzy
     * Uses pre-queried remaining contacts data to avoid SOQL in loops
     * Determines new master for remaining contacts, or makes single contact Unique
     * @param leavingContactId The ID of the contact that is leaving the Person Account
     * @param personAccountId The ID of the Person Account being left
     * @param remainingContacts Pre-queried list of remaining contacts in the Person Account (can be null)
     * @param allContactsToUpdate List to add contact updates to
     * @param masterChanges Map to track master changes for bulk processing
     * @param contactToPortalMap Map of contact IDs to portal status (already includes remaining contacts)
     * @param personAccountUpdates Map to track Person Account updates
     */
    public static void handleOldPAForMasterLeavingBulk(
        Id leavingContactId,
        Id personAccountId,
        List<Contact> remainingContacts,
        List<Contact> allContactsToUpdate,
        Map<Id, Id> masterChanges,
        Map<Id, Boolean> contactToPortalMap,
        Map<Id, Id> personAccountUpdates
    ) {
        try {
            // Use pre-queried remaining contacts - no SOQL in this method
            if (remainingContacts == null || remainingContacts.isEmpty()) {
                return;
            }
            
            // Track contacts already in allContactsToUpdate to prevent duplicates
            Set<Id> contactsAlreadyInList = new Set<Id>();
            for (Contact con : allContactsToUpdate) {
                contactsAlreadyInList.add(con.Id);
            }
            
            if (remainingContacts.size() == 1) {
                // Only one contact left - make it Unique Master
                Contact singleContact = remainingContacts[0];
                
                if (!contactsAlreadyInList.contains(singleContact.Id)) {
                    Contact contactToUpdate = new Contact(
                        Id = singleContact.Id,
                        Contact_Match_Type__c = 'Unique',
                        Contact_Duplicate_Type__c = 'Master',
                        Master_Contact__c = null
                        // Keep Person_Account__c unchanged
                    );
                    allContactsToUpdate.add(contactToUpdate);
                }
                
                // Update Person Account's Master_Contact__c
                personAccountUpdates.put(personAccountId, singleContact.Id);

            } else {
                // Multiple contacts - determine new master using pre-queried portal map
                Contact newMaster = determineMasterContact(remainingContacts, new Map<Id, Boolean>(), contactToPortalMap);
                
                if (newMaster != null) {
                    // Track master change for bulk processing
                    masterChanges.put(leavingContactId, newMaster.Id);
                    
                    // Update all remaining contacts (only if not already in list)
                    for (Contact con : remainingContacts) {
                        if (!contactsAlreadyInList.contains(con.Id)) {
                            Boolean isMaster = (con.Id == newMaster.Id);
                            Contact contactToUpdate = new Contact(
                                Id = con.Id,
                                Contact_Duplicate_Type__c = isMaster ? 'Master' : 'Duplicate',
                                Master_Contact__c = isMaster ? null : newMaster.Id
                            );
                            allContactsToUpdate.add(contactToUpdate);
                        }
                    }
                    
                    // Update Person Account's Master_Contact__c
                    personAccountUpdates.put(personAccountId, newMaster.Id);
                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleOldPAForMasterLeavingBulk', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /** @description DEPRECATED: Handles the old Person Account when an Exact Master is leaving to become Fuzzy
     * This method contains SOQL inside and should NOT be called from within loops.
     * Use handleOldPAForMasterLeavingBulk instead.
     * @param leavingContactId The ID of the contact that is leaving the Person Account
     * @param personAccountId The ID of the Person Account being left
     * @param allContactsToUpdate List to add contact updates to
     * @param masterChanges Map to track master changes for bulk processing
     * @param contactToPortalMap Map of contact IDs to portal status
     * @param personAccountUpdates Map to track Person Account updates
     */
    public static void handleOldPAForMasterLeaving(
        Id leavingContactId,
        Id personAccountId,
        List<Contact> allContactsToUpdate,
        Map<Id, Id> masterChanges,
        Map<Id, Boolean> contactToPortalMap,
        Map<Id, Id> personAccountUpdates
    ) {
        try {
            // Query remaining contacts in the Person Account (excluding the leaving contact)
            // WARNING: This method should NOT be called from within loops due to SOQL
            List<Contact> remainingContacts = [
                SELECT Id, FirstName, LastName, Name, Contact_Match_Type__c, 
                       Contact_Duplicate_Type__c, Master_Contact__c, CreatedDate, Is_HOH__c
                FROM Contact 
                WHERE Person_Account__c = :personAccountId 
                AND Id != :leavingContactId
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 10000
            ];
            
            if (remainingContacts.isEmpty()) {
                return;
            }
            
            // Query portal status for remaining contacts
            Set<Id> remainingContactIds = new Set<Id>();
            for (Contact con : remainingContacts) {
                remainingContactIds.add(con.Id);
            }
            Map<Id, Boolean> remainingPortalMap = queryPortalStatusForContacts(remainingContactIds);
            
            // Track contacts already in allContactsToUpdate to prevent duplicates
            Set<Id> contactsAlreadyInList = new Set<Id>();
            for (Contact con : allContactsToUpdate) {
                contactsAlreadyInList.add(con.Id);
            }
            
            if (remainingContacts.size() == 1) {
                // Only one contact left - make it Unique Master
                Contact singleContact = remainingContacts[0];
                
                if (!contactsAlreadyInList.contains(singleContact.Id)) {
                    Contact contactToUpdate = new Contact(
                        Id = singleContact.Id,
                        Contact_Match_Type__c = 'Unique',
                        Contact_Duplicate_Type__c = 'Master',
                        Master_Contact__c = null
                        // Keep Person_Account__c unchanged
                    );
                    allContactsToUpdate.add(contactToUpdate);
                }
                
                // Update Person Account's Master_Contact__c
                personAccountUpdates.put(personAccountId, singleContact.Id);
            } else {
                // Multiple contacts - determine new master
                Contact newMaster = determineMasterContact(remainingContacts, new Map<Id, Boolean>(), remainingPortalMap);
                
                if (newMaster != null) {
                    // Track master change for bulk processing
                    masterChanges.put(leavingContactId, newMaster.Id);
                    
                    // Update all remaining contacts (only if not already in list)
                    for (Contact con : remainingContacts) {
                        if (!contactsAlreadyInList.contains(con.Id)) {
                            Boolean isMaster = (con.Id == newMaster.Id);
                            Contact contactToUpdate = new Contact(
                                Id = con.Id,
                                Contact_Duplicate_Type__c = isMaster ? 'Master' : 'Duplicate',
                                Master_Contact__c = isMaster ? null : newMaster.Id
                            );
                            allContactsToUpdate.add(contactToUpdate);
                        }
                    }
                    
                    // Update Person Account's Master_Contact__c
                    personAccountUpdates.put(personAccountId, newMaster.Id);

                }
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'handleOldPAForMasterLeaving', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     *  Updates external fuzzy contacts that reference old masters but are OUTSIDE the affected Person Accounts
     * This ensures that when a master contact changes on a Person Account, any fuzzy contacts associated with 
     * the older master contact are updated to reference the new master contact instead.
     * @param masterChanges Map of old master IDs to new master IDs
     * @param affectedPersonAccountIds Set of Person Account IDs that are being processed (to exclude from query)
     * @param contactsToUpdate List to add contact updates to
     */
    public static void updateFuzzyConForMasterChanges(Map<Id, Id> masterChanges, Set<Id> affectedPersonAccountIds, List<Contact> contactsToUpdate) {
        try {
            if (masterChanges.isEmpty()) {
                return;
            }
            
            Set<Id> oldMasterIds = masterChanges.keySet();
            
            // Track contacts already in the update list to prevent duplicates
            Set<Id> contactsAlreadyInList = new Set<Id>();
            for (Contact con : contactsToUpdate) {
                contactsAlreadyInList.add(con.Id);
            }
            
            // Query external fuzzy contacts that reference old masters but are OUTSIDE the affected Person Accounts
            // These are fuzzy contacts that were associated with the old master but don't belong to the same Person Account
            List<Contact> externalFuzzyContacts = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c, Person_Account__c
                FROM Contact 
                WHERE Master_Contact__c IN :oldMasterIds 
                AND Contact_Match_Type__c = 'Fuzzy'
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND (Person_Account__c = null OR Person_Account__c NOT IN :affectedPersonAccountIds)
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            if (externalFuzzyContacts.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyConForMasterChanges', 
                    'No external fuzzy contacts found referencing old masters: ' + oldMasterIds, 'INFO');
                return;
            }
            
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyConForMasterChanges', 
                'Found ' + externalFuzzyContacts.size() + ' external fuzzy contacts referencing old masters - updating to new masters', 'INFO');
            
            // Update all external fuzzy contacts to point to their new masters
            for (Contact fuzzyContact : externalFuzzyContacts) {
                Id oldMasterId = fuzzyContact.Master_Contact__c;
                Id newMasterId = masterChanges.get(oldMasterId);
                
                if (newMasterId != null && !contactsAlreadyInList.contains(fuzzyContact.Id)) {
                    Contact contactToUpdate = new Contact(
                        Id = fuzzyContact.Id,
                        Master_Contact__c = newMasterId
                    );
                    contactsToUpdate.add(contactToUpdate);
                    contactsAlreadyInList.add(fuzzyContact.Id);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyConForMasterChanges', 
                        'Updated external fuzzy contact ' + fuzzyContact.Id + ' from old master ' + oldMasterId + 
                        ' to new master ' + newMasterId, 'INFO');
                }
            }
            
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyConForMasterChanges', 
                'Successfully queued ' + externalFuzzyContacts.size() + ' external fuzzy contacts for update', 'INFO');
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyConForMasterChanges', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     *  FIX: Updates fuzzy contacts that were pointing to contacts that became unique
     * When an exact master becomes unique, fuzzy contacts pointing to that master need to be updated
     * to reference the new master of the old Person Account
     * @param contactsBecameUnique List of contacts that became unique
     * @param oldPersonAccountIds Set of Person Account IDs that lost their masters
     */
    public static void updateFuzzyContactsForUniqueTransition(List<Contact> contactsBecameUnique, Set<Id> oldPersonAccountIds) {
        try {
            if (contactsBecameUnique.isEmpty() || oldPersonAccountIds.isEmpty()) {
                return;
            }
            
            // Collect IDs of contacts that became unique
            Set<Id> uniqueContactIds = new Set<Id>();
            for (Contact con : contactsBecameUnique) {
                uniqueContactIds.add(con.Id);
            }
            
            // Query fuzzy contacts that were pointing to the contacts that became unique
            List<Contact> fuzzyContactsToUpdate = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact 
                WHERE Master_Contact__c IN :uniqueContactIds 
                AND Contact_Match_Type__c = 'Fuzzy'
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            if (fuzzyContactsToUpdate.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyContactsForUniqueTransition', 
                    'No fuzzy contacts found pointing to contacts that became unique', 'INFO');
                return;
            }
            
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyContactsForUniqueTransition', 
                'Found ' + fuzzyContactsToUpdate.size() + ' fuzzy contacts pointing to contacts that became unique', 'INFO');
            
            // Query the new masters of the old Person Accounts
            Map<Id, Id> oldPAToNewMasterMap = new Map<Id, Id>();
            List<Account> personAccountsWithNewMasters = [
                SELECT Id, Master_Contact__pc
                FROM Account 
                WHERE Id IN :oldPersonAccountIds 
                AND Master_Contact__pc != null
                WITH SECURITY_ENFORCED 
                LIMIT 10000
            ];
            
            for (Account pa : personAccountsWithNewMasters) {
                oldPAToNewMasterMap.put(pa.Id, pa.Master_Contact__pc);
            }
            
            // Build mapping from old master (contact that became unique) to new master
            Map<Id, Id> oldMasterToNewMasterMap = new Map<Id, Id>();
            
            // Query the old Person Account for each contact that became unique
            List<Contact> contactsWithOldPA = [
                SELECT Id, Person_Account__c
                FROM Contact 
                WHERE Id IN :uniqueContactIds 
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 10000
            ];
            
            // Note: At this point, the contacts that became unique have NEW Person Accounts
            // We need to find the new master of the OLD Person Account
            // The oldPersonAccountIds contains the OLD Person Account IDs
            
            // For each old Person Account, get its new master
            for (Id oldPAId : oldPersonAccountIds) {
                Id newMasterId = oldPAToNewMasterMap.get(oldPAId);
                if (newMasterId != null) {
                    // Find which contact that became unique was the old master of this PA
                    for (Contact uniqueContact : contactsBecameUnique) {
                        // The unique contact was the old master - map it to the new master
                        oldMasterToNewMasterMap.put(uniqueContact.Id, newMasterId);
                    }
                }
            }
            
            // Update fuzzy contacts to point to new masters
            List<Contact> contactsToUpdate = new List<Contact>();
            
            for (Contact fuzzyContact : fuzzyContactsToUpdate) {
                Id oldMasterId = fuzzyContact.Master_Contact__c;
                Id newMasterId = oldMasterToNewMasterMap.get(oldMasterId);
                
                if (newMasterId != null) {
                    Contact contactToUpdate = new Contact(
                        Id = fuzzyContact.Id,
                        Master_Contact__c = newMasterId
                    );
                    contactsToUpdate.add(contactToUpdate);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyContactsForUniqueTransition', 
                        'Updated fuzzy contact ' + fuzzyContact.Id + ' from old master ' + oldMasterId + 
                        ' to new master ' + newMasterId, 'INFO');
                } else {
                    // No new master found - the fuzzy contact should become unique
                    Contact contactToUpdate = new Contact(
                        Id = fuzzyContact.Id,
                        Contact_Match_Type__c = 'Unique',
                        Contact_Duplicate_Type__c = 'Master',
                        Master_Contact__c = null
                    );
                    contactsToUpdate.add(contactToUpdate);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyContactsForUniqueTransition', 
                        'Fuzzy contact ' + fuzzyContact.Id + ' has no new master - converting to Unique Master', 'INFO');
                }
            }
            
            // Bulk update all fuzzy contacts
            if (!contactsToUpdate.isEmpty()) {
                updateContactsWithMatchTypes(contactsToUpdate);
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyContactsForUniqueTransition', 
                'Successfully updated ' + contactsToUpdate.size() + ' fuzzy contacts for unique transition', 'INFO');
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateFuzzyContactsForUniqueTransition', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * (Scenario 3): Updates nested fuzzy references when a fuzzy master leaves
     * When a fuzzy master leaves, there might be other fuzzy contacts pointing to contacts in that group
     * (nested references) that also need to be updated to point to the new master
     * @param oldFuzzyMasterIds Set of old fuzzy master IDs that left
     * @param duplicatesByOldMaster Map of old master IDs to their duplicate contacts (with new masters determined)
     * @param contactToPortalMap Map of contact IDs to portal status
     */
    public static void updateNestedFuzzyReferences(Set<Id> oldFuzzyMasterIds, Map<Id, List<Contact>> duplicatesByOldMaster, Map<Id, Boolean> contactToPortalMap) {
        try {
            if (oldFuzzyMasterIds.isEmpty() || duplicatesByOldMaster.isEmpty()) {
                return;
            }
            
            // Collect all contact IDs in the affected groups (these are the contacts that might have nested references)
            Set<Id> allGroupContactIds = new Set<Id>();
            for (Id oldMasterId : duplicatesByOldMaster.keySet()) {
                List<Contact> groupContacts = duplicatesByOldMaster.get(oldMasterId);
                for (Contact con : groupContacts) {
                    allGroupContactIds.add(con.Id);
                }
            }
            
            // Also add the old master IDs themselves
            allGroupContactIds.addAll(oldFuzzyMasterIds);
            
            // Query fuzzy contacts that point to any contact in the affected groups (nested references)
            // These are contacts OUTSIDE the group that reference contacts INSIDE the group
            List<Contact> nestedFuzzyContacts = [
                SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Master_Contact__c
                FROM Contact 
                WHERE Master_Contact__c IN :allGroupContactIds 
                AND Contact_Match_Type__c = 'Fuzzy'
                AND Contact_Duplicate_Type__c = 'Duplicate'
                AND Id NOT IN :allGroupContactIds
                AND Contact_Type__c IN ('Household', '', NULL)
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED 
                LIMIT 49999
            ];
            
            if (nestedFuzzyContacts.isEmpty()) {
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateNestedFuzzyReferences', 
                    'No nested fuzzy contacts found pointing to affected groups', 'INFO');
                return;
            }
            
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateNestedFuzzyReferences', 
                'Found ' + nestedFuzzyContacts.size() + ' nested fuzzy contacts pointing to affected groups', 'INFO');
            
            // Build mapping from old references to new masters
            // For each group, find the new master (the contact that was determined as master)
            Map<Id, Id> oldRefToNewMasterMap = new Map<Id, Id>();
            
            for (Id oldMasterId : duplicatesByOldMaster.keySet()) {
                List<Contact> groupContacts = duplicatesByOldMaster.get(oldMasterId);
                
                // Find the new master in this group
                Id newMasterId = null;
                for (Contact con : groupContacts) {
                    if (con.Contact_Duplicate_Type__c == 'Master' || 
                        (con.Master_Contact__c == null && groupContacts.size() == 1)) {
                        newMasterId = con.Id;
                        break;
                    }
                }
                
                // If no explicit master found, determine it
                if (newMasterId == null && !groupContacts.isEmpty()) {
                    Contact determinedMaster = determineMasterContact(groupContacts, new Map<Id, Boolean>(), contactToPortalMap);
                    if (determinedMaster != null) {
                        newMasterId = determinedMaster.Id;
                    }
                }
                
                if (newMasterId != null) {
                    // Map the old master to the new master
                    oldRefToNewMasterMap.put(oldMasterId, newMasterId);
                    
                    // Also map all contacts in the group to the new master
                    // (in case nested contacts were pointing to duplicates in the group)
                    for (Contact con : groupContacts) {
                        if (con.Id != newMasterId) {
                            oldRefToNewMasterMap.put(con.Id, newMasterId);
                        }
                    }
                }
            }
            
            // Update nested fuzzy contacts to point to new masters
            List<Contact> contactsToUpdate = new List<Contact>();
            
            for (Contact nestedContact : nestedFuzzyContacts) {
                Id oldRefId = nestedContact.Master_Contact__c;
                Id newMasterId = oldRefToNewMasterMap.get(oldRefId);
                
                if (newMasterId != null && newMasterId != oldRefId) {
                    Contact contactToUpdate = new Contact(
                        Id = nestedContact.Id,
                        Master_Contact__c = newMasterId
                    );
                    contactsToUpdate.add(contactToUpdate);
                    
                    CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateNestedFuzzyReferences', 
                        'Updated nested fuzzy contact ' + nestedContact.Id + ' from old reference ' + oldRefId + 
                        ' to new master ' + newMasterId, 'INFO');
                }
            }
            
            // Bulk update all nested fuzzy contacts
            if (!contactsToUpdate.isEmpty()) {
                updateContactsWithMatchTypes(contactsToUpdate);
                CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateNestedFuzzyReferences', 
                    'Successfully updated ' + contactsToUpdate.size() + ' nested fuzzy contacts', 'INFO');
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'updateNestedFuzzyReferences', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
    
    /**
     * @description Queries Person Accounts with fields needed for syncing to duplicate contacts
     * @param personAccountIds Set of Person Account IDs to query
     * @return Map of Person Account ID to Account record with sync fields
     */
    public static Map<Id, Account> queryPersonAccountsForSync(Set<Id> personAccountIds) {
        if (personAccountIds.isEmpty()) {
            return new Map<Id, Account>();
        }
        
        try {
            return new Map<Id, Account>([
                SELECT Id, EA_Account_Name__c, EA_ETO_SubjectID__pc, EA_ETO_GUID__pc, EA_ETO_ParticipantID__pc
                       //Tenant_Key__pc, ID_me_Verification__pc, ID_me_Unique_Identifier__pc,
                       //ID_me_Response_Date__pc, ID_me_Requested_Date__pc,
                       //ID_me_Last_Name__pc, ID_me_First_Name__pc
                FROM Account
                WHERE Id IN :personAccountIds 
                AND IsPersonAccount = true 
                AND EA_Account_Name__c != null
                WITH SECURITY_ENFORCED
                LIMIT 10000
            ]);
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'queryPersonAccountsForSync', 
                'Error querying Person Accounts for sync: ' + ex.getMessage(), 'ERROR');
            return new Map<Id, Account>();
        }
    }
    
    /**
     * @description Asynchronously syncs Person Account fields to duplicate contacts
     * This method runs in a separate transaction to avoid duplicate contact issues
     * when both match type updates and PA field syncs need to happen
     * @param contactIds Set of Contact IDs that need PA field sync
     */
    @TestVisible
    @future
    public static void syncPAFieldsToContactsAsync(Set<Id> contactIds) {
        if (contactIds.isEmpty()) {
            return;
        }
        
        try {
            // Query contacts with their Person Account IDs
            List<Contact> contactsToSync = [
                SELECT Id, Person_Account__c, Contact_Duplicate_Type__c
                FROM Contact
                WHERE Id IN :contactIds
                AND Person_Account__c != null
                AND IsPersonAccount != true
                WITH SECURITY_ENFORCED
                LIMIT 10000
            ];
            
            if (contactsToSync.isEmpty()) {
                return;
            }
            
            // Collect Person Account IDs
            Set<Id> personAccountIds = new Set<Id>();
            for (Contact con : contactsToSync) {
                personAccountIds.add(con.Person_Account__c);
            }
            
            // Query Person Accounts with sync fields
            Map<Id, Account> personAccounts = queryPersonAccountsForSync(personAccountIds);
            
            if (personAccounts.isEmpty()) {
                return;
            }
            
            // Prepare contact updates with PA fields - only sync non-null values to avoid blanking out existing data
            List<Contact> contactsToUpdateList = new List<Contact>();
            for (Contact con : contactsToSync) {
                if (personAccounts.containsKey(con.Person_Account__c)) {
                    Account pa = personAccounts.get(con.Person_Account__c);
                    
                    // Only create update if PA has at least one field to sync
                    Contact contactToUpdate = new Contact(Id = con.Id);
                    Boolean hasFieldsToSync = false;
                    
                    // Only sync fields that have values on the Person Account
                    if (pa.EA_ETO_SubjectID__pc != null) {
                        contactToUpdate.EA_ETO_SubjectID__c = pa.EA_ETO_SubjectID__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.EA_ETO_GUID__pc != null) {
                        contactToUpdate.EA_ETO_GUID__c = pa.EA_ETO_GUID__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.EA_ETO_ParticipantID__pc != null) {
                        contactToUpdate.EA_ETO_ParticipantID__c = pa.EA_ETO_ParticipantID__pc;
                        hasFieldsToSync = true;
                    }
                   /* 
                   if (pa.Tenant_Key__pc != null) {
                        contactToUpdate.Tenant_Key__c = pa.Tenant_Key__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.ID_me_Verification__pc != null) {
                        contactToUpdate.ID_me_Verification__c = pa.ID_me_Verification__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.ID_me_Unique_Identifier__pc != null) {
                        contactToUpdate.ID_me_Unique_Identifier__c = pa.ID_me_Unique_Identifier__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.ID_me_Response_Date__pc != null) {
                        contactToUpdate.ID_me_Response_Date__c = pa.ID_me_Response_Date__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.ID_me_Requested_Date__pc != null) {
                        contactToUpdate.ID_me_Requested_Date__c = pa.ID_me_Requested_Date__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.ID_me_Last_Name__pc != null) {
                        contactToUpdate.ID_me_Last_Name__c = pa.ID_me_Last_Name__pc;
                        hasFieldsToSync = true;
                    }
                    if (pa.ID_me_First_Name__pc != null) {
                        contactToUpdate.ID_me_First_Name__c = pa.ID_me_First_Name__pc;
                        hasFieldsToSync = true;
                    }*/
                    
                    if (hasFieldsToSync) {
                        contactsToUpdateList.add(contactToUpdate);
                    }
                }
            }
            
            // Update contacts with PA fields
            if (!contactsToUpdateList.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
                Database.SaveResult[] updateResults = Database.update(contactsToUpdateList, false);
            }
            
        } catch (Exception ex) {
            CreateLogMessage.logMessageRecord('ERAPLoginController', 'syncPAFieldsToContactsAsync', 
                ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');
        }
    }
}