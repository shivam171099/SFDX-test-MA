/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_FetchUserDetails
* @DESCRIPTION  :  Class to fetch User details for EA_CaseFlexCard Flexcard
* @AUTHOR       :  Anshul Goel
* @DATE         :  06/01/2025
------------------------------------------------------------------------------------------------------------------------------
*/
global With sharing  class EA_FetchUserDetails implements OmniStudio.VlocityOpenInterface {
    global Boolean invokeMethod(String methodName, Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options) {
        Boolean result = true;
        try {
            if ('getUserDetails'.equalsIgnoreCase(methodName)) {
              getUserDetails(inputMap,outMap,options);
            } 
            else{
                result = false;
            }
        } catch (Exception e) {
            system.debug('Error >> '+e.getMessage()+ ' Line Number > '+e.getLineNumber());
            result = false;
        }
        return result;
    }
    public void getUserDetails(Map < String, Object > inputMap, Map < String, Object > outMap, Map < String, Object > options){
        String UserId = (string)inputMap.get('UserId');
        User userdetail = [Select Id,Profile.Name  From User where Id =: UserId];
        outMap.put('UserProfile',userdetail.Profile.Name);
    }
}