trigger ContentDocumentTrigger on ContentDocument (before delete) {
    if(Trigger.isDelete){
        if(Trigger.isBefore){
            if(!ContentTriggerHandler.isAllowedToAttachmentDeletion()){
                ContentTriggerHandler.errorMsgBlockDeletion(Trigger.old);
            }
            if(!ContentTriggerHandler.isAllowedToNotesDeletion()){
                ContentTriggerHandler.errorMsgBlockNoteDeletion(Trigger.old);
            }
        }
    }
}