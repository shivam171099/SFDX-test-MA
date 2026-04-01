// Batch to update Preferred language for all users.
global class UpdatePreferredLanguageOnContactBatch  implements Database.Batchable<sObject>{
    // Start method to query reocrds.
	global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'select id,name,LanguageLocaleKey,contactid, Contact.Preferred_Language__c,contact.Do_you_operate_as_an_Individual_or_Busin__c  from user where accountid !=NULL and contact.Preferred_Language__c =null ';
        
        return Database.getQueryLocator(query);
    }
    
    //Execute method to handle the logic.
    global void execute(Database.BatchableContext BC, List<User> users) {

        List<Contact> updateContact = new List<Contact>();
        
        for (User user : users) {
            if (user.contactid != null) {
                Contact contactToUpdate = new Contact(Id = user.Contact.Id);
                contactToUpdate.Preferred_Language__c = user.LanguageLocaleKey;
                updateContact.add(contactToUpdate);
            }
        }

        if(!updateContact.isEmpty()){
              update updateContact;
        }      
    }
    
    // Finish method to hangle post executions logic.
    global void finish(Database.BatchableContext BC) {
        // Add any post-processing logic here
    }
}