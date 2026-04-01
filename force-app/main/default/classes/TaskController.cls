// Class to controll task information, assign owner, update information
public with sharing class TaskController {
    // method to get task details.
    @AuraEnabled
    public static List<TaskWrapper> getFromUserTasks(String fromUserId){
        try {
            List<TaskWrapper> lstTaskWrapper = new List<TaskWrapper>();
            for(Task varTask : [SELECT Id, Owner.Name, Subject, What.Name, ActivityDate, OwnerId FROM Task WHERE OwnerId =:fromUserId AND (IsClosed = false) ORDER BY What.Name LIMIT 100]){
                TaskWrapper varTaskWapper = new TaskWrapper();
                varTaskWapper.name = varTask.What.Name;
                varTaskWapper.subject = varTask.Subject;
                varTaskWapper.dueDate = varTask.ActivityDate;
                varTaskWapper.id = varTask.Id;
                varTaskWapper.ownerId = varTask.OwnerId;
                varTaskWapper.ownerName = varTask.Owner.Name;
                lstTaskWrapper.add(varTaskWapper);
            }
            return lstTaskWrapper;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

	// method to update Change Task Owner
    @AuraEnabled
    public static String updateChangeTaskOwner(String moveTaskFromUser,String taskToUser){
        try {

            User moveTaskFromUserParsed = (User)JSON.deserialize(moveTaskFromUser, User.class);
            User taskToUserParsed = (User)JSON.deserialize(taskToUser, User.class);
            List<Task> lstTaskToUpdate = new List<Task>();
             /*Limit of 49999 added -  Added as part of review now fix:Sunitha*/
            for(Task varTask : [SELECT Id,OwnerId FROM Task WHERE OwnerId =:moveTaskFromUserParsed.Id WITH SECURITY_ENFORCED LIMIT 49999]){
                varTask.OwnerId = taskToUserParsed.Id;
                lstTaskToUpdate.add(varTask);
            }

            Schema.DescribeSObjectResult taskObjAccessCheck = Task.sObjectType.getDescribe();

            if(taskObjAccessCheck.isUpdateable()){
                update lstTaskToUpdate;
                return 'All Tasks from ' + moveTaskFromUserParsed.Name + ' were reassigned to ' + taskToUserParsed.Name + ' successfully.';
            } else{
                return 'User does not have access to update the Task.';
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }



	// Method to update Change Selected Task Owner
    @AuraEnabled
    public static String updateChangeSelectedTaskOwner(List<String> taskIds, String taskToUser){
        try {

            User taskToUserParsed = (User)JSON.deserialize(taskToUser, User.class);
            List<Task> lstTaskToUpdate = new List<Task>();
            String nameMoveTaskFromUser = '';
             /*LIMIT of 49999 added - Added as part of review now fix:Sunitha*/
            for(Task varTask : [SELECT Id,OwnerId, Owner.Name FROM Task WHERE Id IN :(taskIds) LIMIT 49999]){
                varTask.OwnerId = taskToUserParsed.Id;
                lstTaskToUpdate.add(varTask);
            }

            Schema.DescribeSObjectResult taskObjAccessCheck = Task.sObjectType.getDescribe();

            if(!lstTaskToUpdate.isEmpty()){
                if(taskObjAccessCheck.isUpdateable()){
                    nameMoveTaskFromUser = lstTaskToUpdate[0].Owner.Name;
                    update lstTaskToUpdate;
                    return 'Selected Tasks from ' + nameMoveTaskFromUser + ' were reassigned to ' + taskToUserParsed.Name + ' successfully.';
                } else{
                    return 'User does not have access to update the Task.';
                }
            } else {
                return 'User does not have any Task related to.';
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
	// method to fetch Records
    @AuraEnabled
    public static List<ResultWrapper> fetchRecords(SearchWrapper inputWrapper) {
        try {
            if(inputWrapper != null){
                String fieldsToQuery = 'SELECT Id, ';
                if(string.isNotBlank(inputWrapper.fieldApiName)){
                    fieldsToQuery = fieldsToQuery + inputWrapper.fieldApiName;
                }
                if(string.isNotBlank(inputWrapper.otherFieldApiName)){
                    fieldsToQuery = fieldsToQuery + ', ' + inputWrapper.otherFieldApiName;
                }
                String query = fieldsToQuery + ' FROM '+ inputWrapper.objectApiName;
                String filterCriteria = inputWrapper.fieldApiName + ' LIKE ' + '\'' + String.escapeSingleQuotes(inputWrapper.searchString.trim()) + '%\' LIMIT 1';
                if(String.isNotBlank(inputWrapper.selectedRecordId)) {
                    query += ' WHERE Id = \''+ inputWrapper.selectedRecordId + '\'';
                }else if(String.isNotBlank(inputWrapper.parentFieldApiName) && String.isNotBlank(inputWrapper.parentRecordId)){
                    query += ' WHERE '+ inputWrapper.parentFieldApiName+ ' = \''+ inputWrapper.parentRecordId + '\'';
                    query += ' AND ' + filterCriteria;
                } 
                else {
                    query += ' WHERE '+ filterCriteria;
                }
                List<ResultWrapper> returnWrapperList = new List<ResultWrapper>();
                for(SObject s : Database.query(query)) {
                    ResultWrapper wrap = new ResultWrapper();
                    wrap.mainField = (String)s.get(inputWrapper.fieldApiName);
                    wrap.subField = (String)s.get(inputWrapper.otherFieldApiName);
                    wrap.id = (String)s.get('id');
                    returnWrapperList.add(wrap);
                }
                return returnWrapperList;
            }
            return null;
        } catch (Exception err) {
            throw new AuraHandledException(err.getMessage());
        }
    }


	// method to check Allow To Change Owner List View
    @AuraEnabled
    public static Boolean isAllowToChangeOwnerListView(){
        try{
        Id sysAdminId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id;
         /*LIMIT of 49999 added - Added as part of review now fix:Sunitha*/
        List<PermissionSetAssignment> lstPermissionsetCuerrentUser = [SELECT PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId =:UserInfo.getUserId() AND PermissionSet.Name IN ('Business_Administrator', 'Supervisor') LIMIT 49999];
    
        if(UserInfo.getProfileId() == sysAdminId){
            return true;
        }
        if(lstPermissionsetCuerrentUser != null  && lstPermissionsetCuerrentUser.size() > 0){
            return true;
        }
        return false;
        }catch (Exception e) {/*No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('TaskController', 'isAllowToChangeOwnerListView', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return false;
        }
    }
	// Wrapper Class
    public class ResultWrapper{
        @AuraEnabled public String mainField{get;set;}
        @AuraEnabled public String subField{get;set;}
        @AuraEnabled public String id{get;set;}
    }
	// Wrapper Class
    public class SearchWrapper {
        @AuraEnabled public String objectApiName{get;set;}
        @AuraEnabled public String fieldApiName{get;set;}
        @AuraEnabled public String otherFieldApiName{get;set;}
        @AuraEnabled public String searchString{get;set;}
        @AuraEnabled public String selectedRecordId{get;set;}
        @AuraEnabled public String parentRecordId{get;set;}
        @AuraEnabled public String parentFieldApiName{get;set;}
    }

	// Wrapper Class
    public class TaskWrapper{
        @AuraEnabled public String name{get;set;}
        @AuraEnabled public String subject{get;set;}
        @AuraEnabled public Date dueDate{get;set;}
        @AuraEnabled public String id{get;set;}
        @AuraEnabled public String ownerId{get;set;}
        @AuraEnabled public String ownerName{get;set;}
    }
}