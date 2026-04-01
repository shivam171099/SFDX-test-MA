/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_BatchTimeoutCases 
* @DESCRIPTION  :  This class updates case status to denied if case is in draft for 45 days or 45 days in Pending with Missing Documents substtaus or Presumptive sub status.
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  1/8/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION 
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
--------------
/* This class updates case status to denied if case is in draft for 45 days or 45 days in Pending with Missing Documents substtaus or Presumptive sub status.      
*/
public with sharing class EA_BatchTimeoutCases implements Database.Batchable<sObject>{
     /*returns the records to process - Added as part of review now fix:Sunitha */
    public Database.QueryLocator start(Database.BatchableContext batchContext){   
        return Database.getQueryLocator([select id, status, Timeout_Reason__c, EA_Draft_Timeouts__c, EA_Pending_Missing_Docs_Timeouts__c, EA_Presumptive_Timeouts__c, EA_Family_Placed_Presumptive_Timeout__c from Case where EA_Draft_Timeouts__c = true or EA_Pending_Missing_Docs_Timeouts__c = true or EA_Presumptive_Timeouts__c = true or EA_Family_Placed_Presumptive_Timeout__c = true WITH SECURITY_ENFORCED]);   
    }
   /*updates case status  - Added as part of review now fix:Sunitha */
     public void execute(Database.BatchableContext batchContext, List<Case> scope){
        List<Case> caseToUpdate = new List<Case>();
        for(Case varCase : scope){ 
            // Mahesh : Removed Useless True Condition   
            if(varCase.EA_Draft_Timeouts__c){
                varCase.Timeout_Reason__c = '45 days in draft';
                varCase.Status = 'Application Denied';
                 varCase.EA_Reason_for_Denial__c = 'You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).';
            }
             // Mahesh : Removed Useless True Condition  
            else if(varCase.EA_Pending_Missing_Docs_Timeouts__c){
                varCase.Timeout_Reason__c = '45 days in pending missing docs';
                varCase.Status = 'Application Denied';
                 varCase.EA_Reason_for_Denial__c = 'You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).';
                
            }
             // Mahesh : Removed Useless True Condition  
            else if(varCase.EA_Presumptive_Timeouts__c){
                varCase.Status = 'Application Denied';
                varCase.EA_Case_Sub_Status__c = 'Denied';
                varCase.EA_Reason_for_Denial__c = 'You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).';
                varCase.Timeout_Reason__c = '45 days in presumptive';
            }
            else if(varCase.EA_Family_Placed_Presumptive_Timeout__c){
                varCase.EA_Case_Sub_Status__c = 'Denied';
                 varCase.EA_Reason_for_Denial__c = 'You did not complete required verifications within 30 days of EA placement. 760 CMR 67.06(1)(c).';
                varCase.Timeout_Reason__c = '45 days in presumptive';
            }
            CaseToUpdate.add(varCase); 
        }
        if(CaseToUpdate.size() > 0 && Schema.sObjectType.Case.isUpdateable()){
             update CaseToUpdate;
         }                     
      }
     /*finsih method  - Added as part of review now fix:Sunitha */
     public void finish(Database.BatchableContext batchContext){
        
     }
}