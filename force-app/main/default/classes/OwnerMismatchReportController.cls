public with sharing class OwnerMismatchReportController {
    public List<Case> cases {get;set;}

     public List<Case> lstCase {set;get;}
    public boolean isExport{get; set;}
   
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
    
    public PageReference getExport() {
        isExport= true;
        return null;
    }
 
    
}