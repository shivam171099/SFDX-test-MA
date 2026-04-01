public With Sharing class partialPaymentsController {
    public static Boolean msg{get;set;}
    public static Boolean err{get;set;}
    public static String errorMessage{get;set;}
    public static String output{get;set;}
    public static String inputLink{get;set;}
    public static ApexPages.StandardSetController setExpense;
   
    public partialPaymentsController(ApexPages.StandardSetController controller){
        setExpense = controller;
    }
    public pageReference genrateExpense(){
        set<id> ids = new set<id>();
        set<id> caseIds = new set<id>();
        errorMessage = '';
        inputLink = '/' + String.valueOf(ApexPages.currentPage().getParameters().get('id'));
        String outputs = 'Not Created';
		
        
        Boolean caseManagerPermissionEnabled = FeatureManagement.checkPermission('Case_Manager');
        Boolean reviewerPermissionEnabled    = FeatureManagement.checkPermission('Reviewer');
        user userData = [select id,Profile.Name,Name from User where id = :Userinfo.getUserId()];
		if( userData.Profile.Name !='System Administrator' && !caseManagerPermissionEnabled && !reviewerPermissionEnabled){
			err = true;
            errorMessage = 'Only Case Managers and Reviewers can move expense to another case.';
            msg = false;
            output = '';
            return null;
		}
        
        for(Integer i=0;i<setExpense.getSelected().size();i++){
            ids.add(setExpense.getSelected()[i].id); 
        }
         if(ids.size() == 0){
            err = true;
            errorMessage = 'Please Select One or More Non-Verified Expenses to Create Partial Payments';
            msg = false;
            output = '';
            return null;
        } 
       
        List<Expense_Detail__c> selectedExpenses =  new  List<Expense_Detail__c>();
         if(!ids.isEmpty()){
        selectedExpenses= [Select Id,Verification_Status__c,Case__c FROM Expense_Detail__c where Id IN:ids WITH SECURITY_ENFORCED];
         }
        if(!selectedExpenses.isEmpty()){
        for(Expense_Detail__c exp:selectedExpenses){
            
            caseIds.add(exp.Case__c);            
            if (!('Not Verified'.equals(exp.Verification_Status__c)))
            {
                err = true;
                errorMessage = 'Only Non-verified Expenses can be moved to another case';
                msg= false;                                                
                return null;
            }
        }
        }
         Case relatedCase=new case();
        if(caseIds.isEmpty())
        {
            err = true;
            errorMessage = 'Only Non-verified Expenses can be moved to another case';
            msg = false;
            return null;            
        }
       else
        {
           relatedCase= [Select Id,Status from Case where Id =:new list<Id>(caseIds)[0]];
        }
        if(relatedCase!=null && (relatedCase.Status != 'Funding Decision' && relatedCase.Status != 'QA/QC Review')){
            err = true;
            errorMessage = 'Payments can be moved only in Case Manager or Reviewer Case Status';
            msg = false;
            return null;
        }
        else{
              if(!ids.isEmpty()){
                outputs = ERAPConvertedCase.createDuplicatePaymentExtensions(new list<Id>(caseIds)[0],ids);
              }
        }
        if(outputs!= 'Not Created')
        {
           output = '/'+outputs;
           msg = true;
           err = false;
        }
        else
        {
            msg = false;
            err = true;
            ErrorMessage = 'Error in Creating Partial Payment Records. Please Contact your System Administrator';
        }
        return null;      
    }   
}