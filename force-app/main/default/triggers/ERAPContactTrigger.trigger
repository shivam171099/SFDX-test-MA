trigger ERAPContactTrigger on Contact (before delete, before insert, before update, after insert, after update) {
    
    // ===================== BEFORE DELETE =====================
    if (Trigger.isDelete) {
        ERAPApplicationController.DeleteValidation(Trigger.old);
    }
    
    // ===================== BEFORE INSERT / UPDATE =====================
    if (Trigger.isBefore) {
        if (Trigger.isInsert || Trigger.isUpdate) {
            ContactTriggerHandler.populateOtherAddress(Trigger.oldMap, Trigger.new);
        }
    }
    
  
    // ===================== AFTER UPDATE =====================
    // DHC-5482: Read the trigger-specific metadata switch to determine whether this trigger should run.
    // DHC-5482: Continue only when the bypass flag is not explicitly set to true.
    if (Trigger.isAfter && Trigger.isUpdate) {
        if (!(URF_Setting__mdt.getInstance('UpdateReferralFamilyInfoOnContact')?.Byp__c == true)) {
            UpdRefFamInfoContactTrigHandler handler = new UpdRefFamInfoContactTrigHandler();
            handler.handleAfterUpdate(Trigger.new);
        }
    }
                    
     // Skip trigger execution for Housing Help MA Site Guest User to prevent permission issues
     // After trigger logic for duplicate detection and account creation
        
     if (UserInfo.getName() == 'Apply Housing Help MA Site Guest User') { return;}
        
     else if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate) && !Test.isRunningTest()){
     // Call duplicate detection with field change filtering and recursion prevention
     ERAPLoginController.fetchDulplicateContacts(Trigger.new, Trigger.oldMap);
     }
      
}