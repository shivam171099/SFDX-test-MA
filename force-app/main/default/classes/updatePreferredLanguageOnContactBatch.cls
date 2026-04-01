global class updatePreferredLanguageOnContactBatch  implements Database.Batchable<sObject>{
	global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'select id,name,LanguageLocaleKey,contactid, Contact.Preferred_Language__c,contact.Do_you_operate_as_an_Individual_or_Busin__c  from user where accountid !=NULL and contact.Preferred_Language__c =null ';
        
        return Database.getQueryLocator(query);
    }
    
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
    
    global void finish(Database.BatchableContext BC) {
        // Add any post-processing logic here
    }
}