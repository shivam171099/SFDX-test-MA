// Class to check object and fields access from schema class
public with sharing class ERAPConvertedCase {
    // method to check object and fields access from schema class
    public static string getCreatableFieldsSOQL(List<String> objectNames, String whereClauseId){
        try{
            String selects = '';
            String query = '';
            String substr = '';
            String fieldName = '';
            if (whereClauseId == null || whereClauseId == ''){ return null; }
            for(String objectName : objectNames)
            {
                // Get a map of field name and field token
                Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
                list<string> selectFields = new list<string>();
                selects = '';
                if (fMap != null){
                    for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                        Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                        fieldName = fd.getName();
                        if (fd.isCreateable() && fMap.get(fieldName).getDescribe().isAccessible()){ // field is creatable
                            selectFields.add(fd.getName());
                        }
                    }
                }
                if (!selectFields.isEmpty()){
                    for (string s:selectFields){
                        selects += s + ',';
                    }
                    if (selects.endsWith(',')){selects = selects.substring(0,selects.lastIndexOf(','));}            
                }
                if(ObjectName.endsWith('__c'))
                {
                    substr = ObjectName.replace('__c','s__r');
                }
                else {
                    substr = ObjectName + 's__r';  
                }
                if(ObjectName == 'Case'){
                    query = 'SELECT Id,Parent.Is_EA_Case__c,' + selects;
                }
                else
                {
                    query = query + ',(SELECT Id, ' + selects + ' FROM ' + substr + ' Limit 50000' + ')';
                }
            }       
            return  query + ' FROM Case' + ' WHERE Id = ' + '\''+ whereClauseId + '\''  + ' WITH SECURITY_ENFORCED' + ' LIMIT 50000';
        }catch(Exception ex){
            CreateLogMessage.logMessageRecord('ERAPConvertedCase', 'getCreatableFieldsSOQL',ex.getMessage() + 'Line No.>>>' + ex.getLineNumber() , 'Error');
            return 'Error';
        }                
    }
    // Method to create Duplicate Payment Extensions
    public static String createDuplicatePaymentExtensions(Id ids,Set<Id> ExpenseIds){
        string returnValue = 'Not Created';
        try
        {        
            List <String> objectList = new List<String>{'Case','Expense_Detail__c'};
                String caseId = String.valueOf(ids);
            String queryResult = ERAPConvertedCase.getCreatableFieldsSOQL(objectList,caseId);
            if(queryResult != 'Error')
            {      
                Case newCase = (Case)Database.query(queryResult); 
                if(newCase.Parent.Is_EA_Case__c){
                    newCase.ParentId = NULL; 
                }
                
                List<Expense_Detail__c> expList = newCase.Expense_Details__r;
                List<Expense_Detail__c> partialExpenseList = new List<Expense_Detail__c>();       
                Attachment[] insertAttList = new Attachment[]{};
                    Map<String,Id> conMapUpdate = new Map<String,Id>();
                Case partialCase = new Case();
                partialCase = newCase.clone(false,false,false,false);
                partialCase.OwnerId = newCase.OwnerId;
                partialCase.Status = newCase.Status;        
                if(newCase.ParentId == null){
                    partialCase.ParentId = newCase.Id;
                }
                else{
                    partialCase.ParentId = newCase.ParentId;
                }
                partialCase.Partial_Payment__c = 'No';
                Schema.DescribeSObjectResult caseObjAccessCheck = Case.sObjectType.getDescribe();
                if(Schema.sObjectType.Case.isCreateable()){
                    insert partialCase; 
                }    
                for(Expense_Detail__c newExpense: expList){
                    if(newExpense.Verification_Status__c == 'Not Verified' && ExpenseIds.contains(newExpense.Id)){
                        Expense_Detail__c partialExpense = new Expense_Detail__c();
                        partialExpense = newExpense.clone(false,false,false,false);
                        /*partialExpense.Contact__c = conMapUpdate.get(String.valueOf(newExpense.Contact__c));*/
                        partialExpense.Case__c = partialCase.Id;
                        newExpense.Verification_Status__c = 'Moved to Another Case';
                        newExpense.Moved_to__c = partialCase.Id;
                        partialExpenseList.add(newExpense);
                        partialExpenseList.add(partialExpense);                
                    }           
                }              
                if(Schema.sObjectType.Expense_Detail__c.isCreateable() && Schema.sObjectType.Expense_Detail__c.isUpdateable() && partialExpenseList.size() > 0)
                {  
                    upsert partialExpenseList;  
                }
                if(Schema.sObjectType.Case.isUpdateable() && newCase.ParentId == null)
                {
                    newCase.Partial_Payment__c = 'Yes';
                }
                update newCase;
                returnValue = string.ValueOf(partialCase.Id);
            }   
            return returnValue;
        }catch(Exception ex){
            CreateLogMessage.logMessageRecord('ERAPConvertedCase', 'createPartialPayment', ex.getMessage()+'>>Line No.'+ex.getLineNumber(),'Error');
            return returnValue;
        }
    }  
}