global with sharing class ContactMatcher implements omnistudio.VlocityOpenInterface ,Callable {
    public static String  classname ='ContactMatcher';
    public static String errorType ='Error';
    
    Public Object call(String action, Map<String, Object> args) {

    Map<String, Object> input = (Map<String, Object>)args.get('input');
    Map<String, Object> output = (Map<String, Object>)args.get('output');
    Map<String, Object> options = (Map<String, Object>)args.get('options');

    return invokeMethod(action, input, output, options);
    }
    
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> options) {
        if(methodName.equals('matchContact')) { 
            try{
                matchContact(input,output,options);
            }Catch(Exception ex){
                CreateLogMessage.logMessageRecord('matchContact', classname, ex.getMessage() +'>>Line No.'+ex.getLineNumber(), errorType);
            }
        } 
        return true;
    }
    public static void matchContact(Map<String,Object> input, Map<String,Object> output, Map<String,Object> options){
        String fNameUpper = String.valueof(input.get('FNameUpper'));
        String mNameUpper = String.valueof(input.get('MNameUpper'));
        String lNameUpper = String.valueof(input.get('LNameUpper'));
        String sufUpper = String.valueof(input.get('SufUpper'));
        String accountId = String.valueof(input.get('AccountId'));
        String isBusiness = String.valueof(input.get('isBusiness'));
        String legalNameUpper = String.valueof(input.get('LegalNameUpper'));
        String currentConId = String.valueof(input.get('currentConId')) != null ? String.valueof(input.get('currentConId')) : null;
        
        //(String fNameUpper, String mNameUpper, String lNameUpper, String sufUpper, Id AccountId) 
        String conName = '';
        Boolean isMatch = false;
        if(isBusiness.equals('false')){
            System.debug('Inside if');
            if (!String.isBlank(mNameUpper) && !String.isBlank(sufUpper)) {
                conName = fNameUpper + ' ' + MNameUpper + ' ' + lNameUpper + ' ' + sufUpper;
            } else if (String.isBlank(mNameUpper) && String.isBlank(sufUpper)) {
                conName = fNameUpper + ' ' + lNameUpper;
            } else if (String.isBlank(mNameUpper) && !String.isBlank(sufUpper)) {
                conName = fNameUpper + ' ' + lNameUpper + ' ' + sufUpper;
            } else if (!String.isBlank(mNameUpper) && String.isBlank(sufUpper)) {
                conName = fNameUpper + ' ' + mNameUpper + ' ' + lNameUpper;
            }
        }
        else{
            System.debug('inside else');
            conName=LegalNameUpper;  
        }
        System.debug('conName'+conName);
        List<Contact> contacts = [SELECT Id, Name FROM Contact WHERE Account.ParentId = :accountId AND IsPrimary__c = false AND Id != :currentConId WITH SECURITY_ENFORCED];
        System.debug('Size'+contacts.size());
        
        if (!contacts.isEmpty()){
            for (Contact contact : contacts) {
                if (conName.equals(contact.Name.toUpperCase())) {
                    isMatch=true;
                }
                
            }
            
        }
        Output.put('isMatch',isMatch);
               System.debug('isMatch'+isMatch);
    }
}