/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ContactTriggerHandler
* @DESCRIPTION  :  Class to update Other address on contact
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/

public with sharing class ContactTriggerHandler {
    /**
     * This method updates MailingAddress to the OtherAddress on Contact if MailingAddress is present
     * Else updates OtherState to 'MA'
     **/
    public static void populateOtherAddress(Map<Id,Contact> mapOldContact, List<Contact> lstNewContact){
        for(Contact varContact : lstNewContact){
            if(varContact.OtherState == null && (varContact.Contact_Type__c == 'Household' || varContact.Contact_Type__c == '')){
                if(varContact.MailingState != null){
                    varContact.OtherState = varContact.MailingState;
                    varContact.OtherCity = varContact.MailingCity;
                    varContact.OtherCountry = varContact.MailingCountry;
                    varContact.OtherPostalCode = varContact.MailingPostalCode;
                    varContact.OtherStreet = varContact.MailingStreet;
                } else {
                    varContact.OtherState = 'MA';
                }
            }
        }
   }
}