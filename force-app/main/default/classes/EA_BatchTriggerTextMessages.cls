/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchTriggerTextMessages 
* @DESCRIPTION  :  This class updates EA_Send_Text_Message__c to true if case is in 45 days in Pending with Missing Documents Substatus or Waitlist with Presumptive sub status.Updation of EA_Send_Text_Message__c field invokes EA Text Messages flow to send text messages.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/24/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
/* This class updates EA_Send_Text_Message__c to true if case is in 40 days in Pending with Missing Documents Substatus or Waitlist with Presumptive sub status.Updation of EA_Send_Text_Message__c field invokes EA Text Messages flow to send text messages.     
*/
public with sharing class EA_BatchTriggerTextMessages implements Database.Batchable<sObject>{
   
    //get case records which are eligible to send text message
	 public Database.QueryLocator start(Database.BatchableContext batchContext){   
        return Database.getQueryLocator([SELECT Id,Status,EA_Send_Text_Message__c,EA_Eligible_To_Send_Text_Message__c FROM Case WHERE EA_Eligible_To_Send_Text_Message__c = true WITH SECURITY_ENFORCED LIMIT 50000 ]);  
    }
  
    //Update EA_Send_Text_Message__c true
     public void execute(Database.BatchableContext batchContext, List<Case> scope){
        List<Case> caseToUpdate = new List<Case>();
        for(Case varCase : scope){    
            // Review Now: Removed Usless true block
            if(varCase.EA_Eligible_To_Send_Text_Message__c){
                varCase.EA_Send_Text_Message__c = true;
			}
          
            CaseToUpdate.add(varCase); 
        }
         if(CaseToUpdate.size() > 0 && Schema.sObjectType.Case.isUpdateable()){
             update CaseToUpdate;
         }
                            
      }
    
    //Post processing logic
     public void finish(Database.BatchableContext batchContext){
        
     }
}