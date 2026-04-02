//This Class is used for anonymous case seatch
public with sharing class SearchCase {
    //Added by Aniruddha for google recaptcha security check 30/3/2023
    private static String recaptchaSecretKey = Label.GOOGLE_KEY;
    // This is method which is used for anonymous case search.
    @Auraenabled
    public static String caseSearchGuest(String caseNumber,String lastName, String recaptchaResponse) {
        //Added by Aniruddha for google recaptcha security check 30/3/2023
        try{
            boolean validate = false;
            validate = validateRecaptcha(recaptchaResponse);
            if(validate){
                
                List<CaseStatus__c> caseStatusLst = new List<CaseStatus__c>();
                String casenum = '%' + caseNumber + '%';
                String lName = '%' + lastName + '%';
                caseStatusLst = [Select Field_1043__c,Field_2420__c,Field_7626__c,Field_1131__c,Field_1024__c,Field_0523__c,Field_0406__c From CaseStatus__c Where (Field_1043__c = :caseNumber OR Field_9254__c = :caseNumber) And Field_7626__c = :lastName WITH SECURITY_ENFORCED LIMIT 50000];
                // check field to be returned
                // System.debug(caseStatusLst[0].Field_2420__c);
                if(caseStatusLst.isEmpty()){
                    return JSON.serialize('No Case Found.');
                }
               
                Map<String,String> caseStatusSubStatus = new Map<String,String>();
                
                caseStatusSubStatus.put('caseStaus',caseStatusLst[0].Field_2420__c);
                if(caseStatusLst[0].Field_1024__c != null){
                      String status = caseStatusLst[0].Field_2420__c == 'Under Review' ? caseStatusLst[0].Field_1024__c : '';
                      caseStatusSubStatus.put('caseSubStatus',status); 
                }else if(caseStatusLst[0].Field_0523__c != null){ //DHC-4187 to show EA Case Sub status for Anon Case Search :Pooja Pant
                     caseStatusSubStatus.put('caseSubStatus',caseStatusLst[0].Field_0523__c );
                }
                else if(caseStatusLst[0].Field_0523__c == null){ //DHC-4187.Setting this field null from Flow to not show Case Sub status in UI when case status is Rec Outcome :Pooja Pant
                     caseStatusSubStatus.put('caseSubStatus','');
                }
                caseStatusSubStatus.put('Field_2420__c',caseStatusLst[0].Field_2420__c);
                caseStatusSubStatus.put('Field_1131__c',caseStatusLst[0].Field_1131__c);
                //Added as part of DHC-5167
                caseStatusSubStatus.put('shelterExitDateWithin30Days','false');
                if(caseStatusLst[0].Field_0406__c <> NULL && caseStatusLst[0].Field_0406__c >= Date.today() && caseStatusLst[0].Field_0406__c <= Date.today().addDays(30)){
                    caseStatusSubStatus.put('shelterExitDateWithin30Days','true');
                }
                //ends DHC-5167
                return JSON.serialize(caseStatusSubStatus);
            }else 
            {
                validate =false;
                return 'We could not verify your recaptcha challenge. Please try again.';
            }
        }
        catch (Exception ex) {
            //System.debug(LoggingLevel.ERROR, ex);//Added LoggingLevel enum as parameter with System.debug statement: Review Now fix
            CreateLogMessage.logMessageRecord('SearchCase', 'caseSearchGuest', ex.getMessage() + '>>Line No.' + ex.getLineNumber(), 'ERROR');/*Removed System.debug - Added as part of review now fix:Neha */
            return ex.getMessage();            
        }
    }
    
    //Added by Aniruddha for google recaptcha security check 30/3/2023
    private static boolean validateRecaptcha ( String recaptchaResponse){
        
        Boolean recaptchaApproved = false;
        string payload= 'secret=' + recaptchaSecretKey + '&response=' + recaptchaResponse;

        String response;
        if (!Test.isRunningTest() ) {
            response =   CommonCallout.callout(payload, 'GOOGLE_API');
        }else{
            response ='{"success": true}';
        }
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response);
        // Mahesh : Removed Useless true Condition
        if(result.containsKey('success') && (Boolean)result.get('success')) {
            recaptchaApproved = true;
        } else {
            recaptchaApproved = false;
        }
        return recaptchaApproved;
    }
}