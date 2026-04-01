public without sharing class SearchCase {
    //Added by Aniruddha for google recaptcha security check 30/3/2023
    private static String recaptchaSecretKey = Label.GOOGLE_KEY;
    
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
                caseStatusLst = [Select Field_1043__c,Field_2420__c,Field_7626__c,Field_1131__c,Field_1024__c,Field_0523__c From CaseStatus__c Where (Field_1043__c = :caseNumber OR Field_9254__c = :caseNumber) And Field_7626__c = :lastName WITH SECURITY_ENFORCED LIMIT 50000];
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
                }else{
                     caseStatusSubStatus.put('caseSubStatus',caseStatusLst[0].Field_0523__c );
                }
                caseStatusSubStatus.put('Field_2420__c',caseStatusLst[0].Field_2420__c);
                caseStatusSubStatus.put('Field_1131__c',caseStatusLst[0].Field_1131__c);
                return JSON.serialize(caseStatusSubStatus);
                 //return JSON.serialize(caseStatusLst[0].Field_2420__c);
                // return JSON.serialize(caseStatusLst);
            }else 
            {
                validate =false;
                return 'We could not verify your recaptcha challenge. Please try again.';
            }
        }
        catch (Exception ex) {
            system.debug('inside exception'+ex);
            return ex.getMessage();            
        }
    }
    
    //Added by Aniruddha for google recaptcha security check 30/3/2023
    private static boolean validateRecaptcha ( String recaptchaResponse){
        
        Boolean recaptchaApproved = false;
        string payload= 'secret=' + recaptchaSecretKey + '&response=' + recaptchaResponse;
        system.debug('payload'+payload);
        String response;
        if (!Test.isRunningTest() ) {
            response =   CommonCallout.callout(payload, 'GOOGLE_API');
        }else{
            response ='{"success": true}';
        }
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response);
        system.debug('result'+result);
        
        if(result.containsKey('success') && result.get('success') == true) {
            recaptchaApproved = true;
        } else {
            recaptchaApproved = false;
        }
        return recaptchaApproved;
    }
}