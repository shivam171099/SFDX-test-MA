/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  OwnerMismatchReportController
* @DESCRIPTION  :  This class is the controller of OwnerMismatchReport VF Page which generates the report
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
*/
public with sharing class OwnerMismatchReportController {
    public List<Case> cases {get;set;}

     public List<Case> lstCase {set;get;}
    public boolean isExport{get; set;}
   
    /*
     * This method give list of cases where case is not routed to correct owner.
	*/
    public OwnerMismatchReportController(){
        isExport= false;
        lstCase = [SELECT Id, Status, CaseNumber, OwnerId, Owner.Name, RAA__c, RecordType.Name,LastModifiedDate, LastModifiedBy.Name
                        FROM Case 
                        WHERE Owner.Name <> 'Awaiting Assignment' 
                        AND Status IN ('Application Review','QA/QC Review','Funding Decision','Appeals Reviewer') 
                        AND Id NOT IN (SELECT WorkItemId FROM AgentWork WHERE Status IN ('Assigned','Opened'))  
                        AND RecordType.Name <> 'Landlord Application' WITH SECURITY_ENFORCED  
                        ORDER BY CreatedDate, LastModifiedDate , LastModifiedById  DESC LIMIT 50000];   
    }
    
    /*
     * This method activates export mode by setting a flag and triggers the export logic.
    */
    public PageReference getExport() {
        isExport= true;
        return null;
    }
 
    
}