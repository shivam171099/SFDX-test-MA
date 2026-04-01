/*------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  ContentTriggerHandler
* @DESCRIPTION  :  
* @AUTHOR       :  Salesforce Admin1 
* @DATE         :  6/20/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
* Mahesh                     10/30/2025                  DHC-5045 Added smart context detection to allow flow-based deletions
-------------------------------------------------------------------------------------------------------------------------
*/
public with sharing class ContentTriggerHandler {

    /*Return false if user profile is 'Case Manager' and not in automated context, otherwise true*/
    public static Boolean isAllowedToAttachmentDeletion(){
        //DHC-5045 Allow deletion in automated contexts (flows, batch, etc.)
        if (isAutomatedContext()) {
            return true;
        }
        
        /*Limit 1 added - Id is unique query returns at most one record - Added as part of review now fix:Sunitha*/
        String profileName = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1].Name; 
        if(profileName.equals('Case Manager')){
            return false;
        }
        return true;
    }

    /*Return false if user profile is 'Partner Community' and not in automated context, otherwise true*/
    public static Boolean isAllowedToNotesDeletion(){
        //DHC-5045 Allow deletion in automated contexts (flows, batch, etc.)
        if (isAutomatedContext()) {
            return true;
        }
        
        /*Limit 1 added - Id is unique query returns at most one record - Added by Eduardo*/
        String profileName = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1].Name; 
        if(profileName.equals(Label.DeletionProfileCheck)){
            return false;
        }
        return true;
    }
    
    /* DHC-5045 Helper method to detect autolaunched flow execution contexts only*/
    private static Boolean isAutomatedContext() {
        // Only allow autolaunched flows to bypass, not batch/future/queueable/scheduled
        if (!System.isBatch() && !System.isFuture() && !System.isQueueable() && !System.isScheduled()) {
            // Check for autolaunched flow execution context
            // Autolaunched flows typically have DML operations already in progress
            if (Limits.getDMLStatements() > 0 && UserInfo.getUserType() == 'Standard') {
                return true; // This indicates autolaunched flow execution  
            }
        }
        
        return false;
    }
    
    /*Adds an error message to block deletion. - Added as part of review now fix:Sunitha */
    public static void errorMsgBlockDeletion(List<ContentDocument> lstOldContenDocument){
        for(ContentDocument objContentDocument : lstOldContenDocument){
            objContentDocument.addError(Label.CaseManagerDeletionNotAllowed);
        }
    }

    /*Adds an error message to block deletion. - Added by Eduardo */
    public static void errorMsgBlockNoteDeletion(List<ContentDocument> lstNewContenDocument){
        for(ContentDocument objContentDocument : lstNewContenDocument){
            if(objContentDocument.FileType == Label.DeletionFileType){
                objContentDocument.addError(Label.PartnersDeletionNotAllowed);
            }
        }
    }
}