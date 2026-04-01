public with sharing class ContentTriggerHandler {

    public static Boolean isAllowedToAttachmentDeletion(){
        String profileName = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId()].Name;
        if(profileName.equals('Case Manager')){
            return false;
        }
        return true;
    }

    public static void errorMsgBlockDeletion(List<ContentDocument> lstOldContenDocument){
        for(ContentDocument objContentDocument : lstOldContenDocument){
            objContentDocument.addError(Label.CaseManagerDeletionNotAllowed);
        }
    }
}