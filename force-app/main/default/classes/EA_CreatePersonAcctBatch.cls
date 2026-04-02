public with sharing class EA_CreatePersonAcctBatch implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator([SELECT Id, Contact_Match_Type__c, Contact_Duplicate_Type__c, Firstname, Lastname, Master_Contact__c, Phone, Birthdate, Email,
                                                Consent_to_receiving_text_messages__c, Contact_Gender__c, DriversLicenseNumber__c, Drivers_License_State__c,
                                                Is_HOH__c, Prefered_Method_of_Contact__c, Preferred_Language__c, SSN__c, Tenant_Key__c, ID_me_First_Name__c,
                                                ID_me_Last_Name__c, ID_me_Requested_Date__c, ID_me_Response_Date__c, ID_me_Unique_Identifier__c,ID_me_Verification__c,
                                                Is_Id_Me_Timeout_Flow_Executed_For_Conta__c, Total_Benefit_Award_12_Months__c, Expiration_Date__c, EA_Country_of_Citizenship__c,
                                                EA_Grade__c, EA_IfPositiveFindingsEnterSexOffender__c, EA_LanguagePreferenceForHeadOfHousehold__c, EA_Race__c,EA_RelationshipToHeadOfHousehold__c,
                                                EA_CountriesOfCitizenship__c, EA_Countries_of_Citizenship__c, EA_ETO_GUID__c, EA_ETO_ParticipantID__c, EA_ETO_SubjectID__c,EA_NameOfSchool__c,
                                                EA_School_City__c, EA_School_Street_PO_BOX__c, EA_School_Zip_Code__c, EA_ETO_FamilyID__c, EA_CORI_Check_Outcome__c, EA_Date_CORI_check_was_requested__c,
                                                Formatted_SSN__c, EA_ReapplicationStatus__c, EA_Exit_Plan_Notes_Date_Time__c, EA_Exit_Plan_Notes__c, EA_Exit_Plan__c, Sex__c, Alternate_Email__c,
                                                OtherPhone, Barred_from_EA_until__c
                                        FROM Contact
                                        WHERE Contact_Duplicate_Type__c IN (:Label.MatchMaster)
                                        AND Contact_Match_Type__c IN (:Label.MatchExact,:Label.MatchUnique)
                                        AND Person_Account__c = null]);
    }

    public void execute(Database.BatchableContext BC, List<Contact> scope){
        try {
            List<Account> lstPersonAccountToInsert = new List<Account>();
            Map<String, Contact> mapContact = new Map<String, Contact>();

            List<Contact> lstContactExactDuplicate = new List<Contact>();
            Map<String, String> mapContactIdExactDuplicateWithMasterId = new Map<String, String>();
            Set<Id> setMasterIds = new Set<Id>();

            for(Contact varContact : scope){
                setMasterIds.add(varContact.Id);
                mapContact.put(varContact.Id, varContact);
                lstPersonAccountToInsert.add(buildPersonAccount(varContact));
            }
            
            System.debug('setMasterIds ' + setMasterIds);
            if(!setMasterIds.isEmpty()){
                for(Contact varContact : [SELECT Id, Master_Contact__c FROM Contact WHERE Master_Contact__c  IN :setMasterIds AND Contact_Duplicate_Type__c = :Label.MatchDuplicate AND Contact_Match_Type__c = :Label.MatchExact]){
                    mapContactIdExactDuplicateWithMasterId.put(varContact.Id, varContact.Master_Contact__c);
                    lstContactExactDuplicate.add(varContact);
                }
                System.debug('mapContactIdExactDuplicateWithMasterId > ' + mapContactIdExactDuplicateWithMasterId);
                System.debug('lstContactExactDuplicate > ' + lstContactExactDuplicate);
            }
    
            // contact related by Master Contact field -> master exact, stamp after insert person account
            if(!lstPersonAccountToInsert.isEmpty()){
                createPersonAcctMaster(lstPersonAccountToInsert,mapContact);
            }
            // update duplicate contacts
            if(!lstContactExactDuplicate.isEmpty()){
                updateContactExactDuplicate(lstContactExactDuplicate, mapContactIdExactDuplicateWithMasterId);
            }
            
        } 
        catch (Exception ex) {
            System.debug(ex.getMessage());
            CreateLogMessage.logMessageRecord('execute', 'EA_CreatePersonAcctBatch', ex.getMessage() +'>>Line No.'+ex.getLineNumber(), 'Error');
        }
    }

    public static void createPersonAcctMaster(List<Account> lstPersonAccountToInsert, Map<String, Contact> mapContact){
        List<Contact> lstContactToUpdate = new List<Contact>();
        System.debug('person acct to insert: ' + lstPersonAccountToInsert);
        System.debug('person acct to insert size: ' + lstPersonAccountToInsert.size());
        Database.SaveResult[] srListInsertPersonAcct = Database.insert(lstPersonAccountToInsert, false);
        recordIdLogger(srListInsertPersonAcct, 'createPersonAcctMaster');
    
        for(Account personAcct : lstPersonAccountToInsert){
            Contact contactToUpdate = mapContact.get(personAcct.Master_Contact__pc);
            contactToUpdate.Person_Account__c = personAcct.Id;
            lstContactToUpdate.add(contactToUpdate);
                    
            }
        if(!lstContactToUpdate.isEmpty()){
            System.debug('contact to update: ' + lstContactToUpdate);
            System.debug('contact to update size: ' + lstContactToUpdate.size());
            Database.SaveResult[] srListUpdateContactForPersonAcct =  Database.update(lstContactToUpdate, false);
            recordIdLogger(srListUpdateContactForPersonAcct, 'createPersonAcctMaster');
        }
    }

    public static void updateContactExactDuplicate(List<Contact> lstContactExactDuplicate, Map<String, String> mapContactIdExactDuplicateWithMasterId){
        List<Contact> lstContactToUpdate = new List<Contact>();
        Map<String,String> mapMasterWithPersonAcct = new Map<String,String>();

        for(Contact varContact : [SELECT Id,Person_Account__c,Master_Contact__c FROM Contact WHERE Id IN :mapContactIdExactDuplicateWithMasterId.values() AND Person_Account__c != null]){
            if(mapMasterWithPersonAcct.get(varContact.Id) == null){
                mapMasterWithPersonAcct.put(varContact.Id, varContact.Person_Account__c);
            }
        }
        System.debug('mapMasterWithPersonAcct: ' + mapMasterWithPersonAcct);
        
        for(Contact varContact : lstContactExactDuplicate){
            if(mapMasterWithPersonAcct.get(varContact.Master_Contact__c) != null){
                varContact.Person_Account__c = mapMasterWithPersonAcct.get(varContact.Master_Contact__c);
                lstContactToUpdate.add(varContact);
            }
        }

        System.debug('lstContactToUpdate: ' + lstContactToUpdate);
           
        if(!lstContactToUpdate.isEmpty()){
            System.debug('contact exact duplicate to update: ' + lstContactToUpdate);
            System.debug('contact exact duplicate to update size: ' + lstContactToUpdate.size());
            Database.SaveResult[] srListUpdateContact = Database.update(lstContactToUpdate, false);
            recordIdLogger(srListUpdateContact, 'updateContactExactDuplicate');
        }

    }

    public static Account buildPersonAccount(Contact varContact){
        Account newPersonAccount = new Account();
        Id personAccountRecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person').getRecordTypeId();
        newPersonAccount.FirstName = varContact.FirstName;
        newPersonAccount.Lastname = varContact.Lastname;
        newPersonAccount.Master_Contact__pc = varContact.Id;
        newPersonAccount.RecordTypeId = personAccountRecordTypeId;
        return newPersonAccount;
    }

    public static void recordIdLogger(Database.SaveResult[] srList, String methodName){
        for (Database.SaveResult sr : srList) {
            if (sr.isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                System.debug('Successfully inserted/update: ' + sr.getId());
            }
            else {
                // Operation failed, so get all errors                
                for(Database.Error err : sr.getErrors()) {
                    System.debug('The following error has occurred.');                    
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Fields that affected this error: ' + err.getFields());
                    CreateLogMessage.logMessageRecord(methodName, 'EA_CreatePersonAcctBatch', err.getMessage() + ' recordId: ' + sr.getId(), 'Error');
                }
            }
    }
}

    public void finish(Database.BatchableContext BC){
        System.debug('create person account batch done');
        System.debug('finish BC: ' + BC);
    }
}