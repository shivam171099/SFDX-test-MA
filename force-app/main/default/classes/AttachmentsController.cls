/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  AttachmentsController
* @DESCRIPTION  :  class to fetch User documents associated to Case and Contact
* @AUTHOR       :  
* @DATE         :  
------------------------------------------------------------------------------------------------------------------------------
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Ashwini                     28/08/2025                    class to fetch User documents associated to Case and Contact, DHC-4843
*/

public with sharing class AttachmentsController {
    
    // Constants for better maintainability
    private static final String SYSTEM_ADMIN_PROFILE = 'System Administrator';
    
    /**
     * Context class to reduce parameter passing complexity
    */
    private class AttachmentContext {
        public Id recordIdValue;
        public List<String> relatedFields;
        public Map<Id, Map<String, Object>> contactIdToFieldMap;
        public Map<Id, Id> documentToContactMap;
        public Set<Id> contentDocumentIds;
    }

     /**
     * Field metadata container class
     */
    private class FieldMetadata {
        public List<String> fieldApiList;
        public List<String> labelList;
        public List<String> typeList;
        public List<String> editableList;
        public Map<String, List<String>> labelToPerms;
    }
       
    /**
     * Helper context class for passing ContentVersion-related data between methods.
    */
    private class ContentVersionContext {
        public ContentVersion cv;
        public Map<String, Object> contactFields;
        public Set<String> contentFields;
        public List<String> fieldApiList;
    }
    
        /**
     * Related record query information container
     */
    private class RelatedRecordQuery {
        public String objectName;
        public String filterField;
        public String relatedField;
        public List<String> validatedFields;
    }

     /**
     * Content version query data container
     */
    private class ContentVersionQueryData {
        public List<String> validatedContentFields;
        public List<String> fieldApiList;
        public Set<String> contentVersionFieldSet;
    }
    /**
     * @param recordId The Id of the source record
     * @param type The type of attachment metadata to use
     * @param title The title of the attachment metadata to use
     * @return Wrapper containing column metadata and content version data
     * @throws AuraHandledException when invalid parameters or data access issues occur
     */
    @AuraEnabled(cacheable=true)
    public static Wrapper getAttachmentRecords(String recordId, String type, String title) {
        try {     
            Attachment_Data_Column__mdt dataTableCol = getAttachmentMetadata(type, title);
            List<Map<String, Object>> dataColList = buildDataColList(dataTableCol);
            
            AttachmentContext context = buildAttachmentContext(dataTableCol, recordId);
            List<ContentVersionDynamicWrapper> result = processContentVersions(dataTableCol, context);

            return new Wrapper(dataColList, result);
            
        } catch (Exception e) {
            handleError('Error in getAttachmentRecords', e);
            return null;
        }
    }
    
    
    /**
     * Builds attachment context with all necessary data
     */
    private static AttachmentContext buildAttachmentContext(Attachment_Data_Column__mdt dataTableCol, String recordId) {
        AttachmentContext context = new AttachmentContext();
        
        context.recordIdValue = getParentRecordId(dataTableCol, recordId);
        context.relatedFields = getRelatedFields(dataTableCol);
        context.contactIdToFieldMap = getRelatedRecords(dataTableCol, context.recordIdValue, context.relatedFields);
        context.documentToContactMap = new Map<Id, Id>();
        context.contentDocumentIds = getDocumentLinks(context.contactIdToFieldMap, context.recordIdValue, context.documentToContactMap);
        
        return context;
    }
    
    /**
     * Processes ContentVersions with simplified logic
     */
    private static List<ContentVersionDynamicWrapper> processContentVersions(Attachment_Data_Column__mdt dataTableCol, AttachmentContext context) {
        return getContentVersions(dataTableCol, context.contentDocumentIds, context.documentToContactMap, context.contactIdToFieldMap);
    }
    
    /**
     * Centralized error handling
     */
    private static void handleError(String operation, Exception e) {
        throw new AuraHandledException(operation + ': ' + e.getMessage());
    }
    
    // --- Helper Methods ---

    /**
     * Retrieves the attachment metadata configuration from custom metadata.
     */
    private static Attachment_Data_Column__mdt getAttachmentMetadata(String type, String title) {
        List<Attachment_Data_Column__mdt> attachmentMetadata = [
            SELECT Id, DeveloperName, Editable__c, Field_APIs__c, Field_Labels__c, Field_Type__c, Object_Name__c,
                   Parent_Lookup_API__c, Content_Version_Fields__c, Related_Object__c, Filter__c, Related_Field__c, Editable_By__c
            FROM Attachment_Data_Column__mdt
            WHERE Title__c = :title AND type__c = :type 
            LIMIT 1
        ];
        
        return attachmentMetadata[0];
    }



    /**
     * Parses the colon-separated label:permissions string into a map
     */
    private static Map<String, List<String>> parseEditableByMetadata(String editableByRaw) {
        if (String.isBlank(editableByRaw)) {
            return new Map<String, List<String>>();
        }
        
        Map<String, List<String>> labelToPerms = new Map<String, List<String>>();
        List<String> labelPermPairs = editableByRaw.split('\n');
        
        for (String pair : labelPermPairs) {
            processPermissionPair(pair, labelToPerms);
        }
        
        return labelToPerms;
    }
    
    /**
     * Processes a single permission pair
     */
    private static void processPermissionPair(String pair, Map<String, List<String>> labelToPerms) {
        List<String> parts = pair.split(':');
        if (parts.size() != 2){
            return;
        } 
        
        String label = parts[0].trim();
        List<String> permissions = parsePermissions(parts[1]);
        labelToPerms.put(label, permissions);
    }
    
    /**
     * Parses permissions from comma-separated string
     */
    private static List<String> parsePermissions(String permissionsString) {
        List<String> permissions = new List<String>();
        for (String perm : permissionsString.split(',')) {
            permissions.add(perm.trim());
        }
        return permissions;
    }

    // Permission check helper
    private static Boolean hasEditPermission(List<String> allowedPermissions, String userProfileName) {
        if (userProfileName == SYSTEM_ADMIN_PROFILE){
            return true;
        } 
        for (String perm : allowedPermissions) {
            if (FeatureManagement.checkPermission(perm)){
                return true;
            } 
        }
        return false;
    }

    /**
     * Builds data column list with reduced complexity
     */
    private static List<Map<String, Object>> buildDataColList(Attachment_Data_Column__mdt dataTableCol) {
        User currentUserDetails = getCurrentUser();
        FieldMetadata fieldMeta = parseFieldMetadata(dataTableCol);
        
        List<Map<String, Object>> dataColList = new List<Map<String, Object>>();
        
        for (Integer i = 0; i < fieldMeta.fieldApiList.size(); i++) {
            Map<String, Object> columnData = buildSingleColumn(fieldMeta, currentUserDetails, i);
            dataColList.add(columnData);
        }
        
        return dataColList;
    }
    
    /**
     * Gets current user details
     */
    private static User getCurrentUser() {
        return [
            SELECT Id, Name, Profile.Name 
            FROM User 
            WHERE Id = :UserInfo.getUserId() 
            WITH SECURITY_ENFORCED 
            LIMIT 1
        ];
    }
    
    /**
     * Parses field metadata from custom metadata
     */
    private static FieldMetadata parseFieldMetadata(Attachment_Data_Column__mdt dataTableCol) {
        FieldMetadata fieldMeta = new FieldMetadata();
        
        fieldMeta.fieldApiList = dataTableCol.Field_APIs__c.split(',');
        fieldMeta.labelList = dataTableCol.Field_Labels__c.split(',');
        fieldMeta.typeList = dataTableCol.Field_Type__c.split(',');
        fieldMeta.editableList = dataTableCol.Editable__c.split(',');
        fieldMeta.labelToPerms = parseEditableByMetadata(dataTableCol.Editable_By__c);
        
        return fieldMeta;
    }
    
    /**
     * Builds a single column configuration
     */
    private static Map<String, Object> buildSingleColumn(FieldMetadata fieldMeta, User currentUser, Integer index) {
        Map<String, Object> columnData = new Map<String, Object>();
        
        String label = getFieldLabel(fieldMeta.labelList, index);
        columnData.put('fieldName', fieldMeta.fieldApiList[index].trim());
        columnData.put('label', label);
        columnData.put('type', getFieldType(fieldMeta.typeList, index));
        columnData.put('editable', isFieldEditable(fieldMeta, currentUser, label, index));
        
        return columnData;
    }
    
    /**
     * Gets field label safely
     */
    private static String getFieldLabel(List<String> labelList, Integer index) {
        return labelList.size() > index ? labelList[index].trim() : '';
    }
    
    /**
     * Gets field type safely
     */
    private static String getFieldType(List<String> typeList, Integer index) {
        return typeList.size() > index ? typeList[index].trim() : '';
    }
    
    /**
     * Determines if field is editable with simplified logic
     */
    private static Boolean isFieldEditable(FieldMetadata fieldMeta, User currentUser, String label, Integer index) {
        if (!fieldMeta.labelToPerms.containsKey(label)) {
            return isEditableByDefault(fieldMeta.editableList, index);
        }
        
        return hasPermissionAndEditable(fieldMeta, currentUser, label, index);
    }
    
    /**
     * Checks if field is editable by default
     */
    private static Boolean isEditableByDefault(List<String> editableList, Integer index) {
        return editableList.size() > index && editableList[index].trim().equalsIgnoreCase('true');
    }
    
    /**
     * Checks if user has permission and field is editable
     */
    private static Boolean hasPermissionAndEditable(FieldMetadata fieldMeta, User currentUser, String label, Integer index) {
        List<String> allowedPermissions = fieldMeta.labelToPerms.get(label);
        Boolean hasPermission = hasEditPermission(allowedPermissions, currentUser.Profile.Name);
        Boolean isEditable = isEditableByDefault(fieldMeta.editableList, index);
        
        return hasPermission && isEditable;
    }

    /**
     * Retrieves the parent record Id (e.g., Case, Account, Contact) for filtering document links.
     */
    private static Id getParentRecordId(Attachment_Data_Column__mdt dataTableCol, String recordId) {
        String sourceObjectName = String.escapeSingleQuotes(dataTableCol.Object_Name__c);
        String fieldName = String.escapeSingleQuotes(dataTableCol.Parent_Lookup_API__c);
        
        // Validate object and field names to prevent injection
        if (!isValidSObjectName(sourceObjectName) || !isValidFieldName(fieldName)) {
            throw new AuraHandledException('Invalid object or field name in metadata');
        }
        
        // Use Database.queryWithBinds for safer dynamic query execution
        String caseQuery = 'SELECT {0} FROM {1} WHERE Id = :recordId LIMIT 1';
        caseQuery = String.format(caseQuery, new List<String>{
            fieldName,
            sourceObjectName
        });
        
        try {
            Map<String, Object> bindVars = new Map<String, Object>{
                'recordId' => recordId
            };
            List<SObject> recordList = Database.queryWithBinds(caseQuery, bindVars, AccessLevel.USER_MODE);
            if (recordList.isEmpty()) {
                throw new AuraHandledException('No record found for given Id');
            }
            return (Id)recordList[0].get(fieldName);
        } catch (QueryException e) {
            throw new AuraHandledException('Error querying parent record: ' + e.getMessage());
        }
    }
    
    /**
     * Validates SObject name to prevent injection attacks
     */
    private static Boolean isValidSObjectName(String objectName) {
        return String.isNotBlank(objectName) && 
               Pattern.matches('[a-zA-Z][a-zA-Z0-9_]*(__c)?', objectName);
    }
    
    /**
     * Validates field name to prevent injection attacks
     */
    private static Boolean isValidFieldName(String fieldName) {
        return String.isNotBlank(fieldName) && 
               Pattern.matches('[a-zA-Z][a-zA-Z0-9_]*(__c|__r)?(\\.([a-zA-Z][a-zA-Z0-9_]*(__c|__r)?))*', fieldName);
    }

    /**
     * Parses related fields from metadata for querying related records.
     */
    private static List<String> getRelatedFields(Attachment_Data_Column__mdt dataTableCol) {
        if (String.isNotBlank(dataTableCol.Related_Object__c)) {
            List<String> relatedObjectList = dataTableCol.Related_Object__c.split(':');
            String fieldsPart = relatedObjectList.size() > 1 ? relatedObjectList[1] : '';
            List<String> fieldList = fieldsPart.split(',');
            return fieldList;
        }
        return new List<String>();
    }

    /**
     * Queries related records and builds a map of their fields for later use.
     */
    private static Map<Id, Map<String, Object>> getRelatedRecords(
        Attachment_Data_Column__mdt dataTableCol, Id recordIdValue, List<String> fieldList
    ) {
        if (fieldList == null || fieldList.isEmpty()) {
            return new Map<Id, Map<String, Object>>();
        }
        
        RelatedRecordQuery queryInfo = buildRelatedRecordQuery(dataTableCol, fieldList);
        List<SObject> results = executeRelatedRecordQuery(queryInfo, recordIdValue);
        
        return processRelatedRecordResults(results, queryInfo);
    }
        
    /**
     * Builds related record query information
     */
    private static RelatedRecordQuery buildRelatedRecordQuery(Attachment_Data_Column__mdt dataTableCol, List<String> fieldList) {
        RelatedRecordQuery queryInfo = new RelatedRecordQuery();
        
        List<String> relatedObjectList = dataTableCol.Related_Object__c.split(':');
        queryInfo.objectName = String.escapeSingleQuotes(relatedObjectList[0]);
        queryInfo.filterField = String.escapeSingleQuotes(dataTableCol.Filter__c);
        queryInfo.relatedField = String.escapeSingleQuotes(dataTableCol.Related_Field__c);
        queryInfo.validatedFields = validateFieldList(fieldList);
        
        return queryInfo;
    }
    
    /**
     * Validates field list for security
     */
    private static List<String> validateFieldList(List<String> fieldList) {
        List<String> validatedFields = new List<String>();
        
        for (String field : fieldList) {
            String cleanField = String.escapeSingleQuotes(field.trim());
            validatedFields.add(cleanField);
        }
        
        return validatedFields;
    }
    
    /**
     * Executes related record query
     */
    private static List<SObject> executeRelatedRecordQuery(RelatedRecordQuery queryInfo, Id recordIdValue) {
        String queryString = 'SELECT {0} FROM {1} WHERE {2} = :recordIdValue LIMIT 50000';
        queryString = String.format(queryString, new List<String>{
            String.join(queryInfo.validatedFields, ','),
            queryInfo.objectName,
            queryInfo.filterField
        });
        
        try {
            Map<String, Object> bindVars = new Map<String, Object>{'recordIdValue' => recordIdValue};
            return Database.queryWithBinds(queryString, bindVars, AccessLevel.USER_MODE);
        } catch (QueryException e) {
            handleError('Error querying related records', e);
            return new List<SObject>(); // Never reached
        }
    }
    
    /**
     * Processes related record query results
     */
    private static Map<Id, Map<String, Object>> processRelatedRecordResults(List<SObject> results, RelatedRecordQuery queryInfo) {
        Map<Id, Map<String, Object>> contactIdToFieldMap = new Map<Id, Map<String, Object>>();
        
        for (SObject record : results) {
            Id contactId = (Id)record?.get(queryInfo.relatedField);
            if (contactId != null) {
                Map<String, Object> fieldMap = buildFieldMap(record, queryInfo.validatedFields);
                contactIdToFieldMap.put(contactId, fieldMap);
            }
        }
        
        return contactIdToFieldMap;
    }
    
    /**
     * Builds field map for a single record
     */
    private static Map<String, Object> buildFieldMap(SObject record, List<String> validatedFields) {
        Map<String, Object> fieldMap = new Map<String, Object>();
        
        for (String field : validatedFields) {
            fieldMap.put(field, getFieldValue(record, field));
        }
        
        return fieldMap;
    }


    /**
     * Retrieves all ContentDocumentIds linked to the provided entity Ids.
     */
    private static Set<Id> getDocumentLinks(Map<Id, Map<String, Object>> contactIdToFieldMap, Id recordIdValue, Map<Id, Id> documentToContactMap) {
        Set<Id> linkedEntityIds = getLinkedEntityIds(contactIdToFieldMap, recordIdValue);
        List<ContentDocumentLink> documentLinkList = queryDocumentLinks(linkedEntityIds);
        
        return processDocumentLinks(documentLinkList, documentToContactMap);
    }
    
    /**
     * Gets linked entity IDs for document query
     */
    private static Set<Id> getLinkedEntityIds(Map<Id, Map<String, Object>> contactIdToFieldMap, Id recordIdValue) {
        return !contactIdToFieldMap.isEmpty() ? contactIdToFieldMap.keySet() : new Set<Id>{recordIdValue};
    }
    
    /**
     * Queries document links for given entity IDs
     */
    private static List<ContentDocumentLink> queryDocumentLinks(Set<Id> linkedEntityIds) {
        return [
            SELECT Id, LinkedEntityId, ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :linkedEntityIds WITH SECURITY_ENFORCED LIMIT 50000
        ];
    }
    
    /**
     * Processes document links and builds maps
     */
    private static Set<Id> processDocumentLinks(List<ContentDocumentLink> documentLinkList, Map<Id, Id> documentToContactMap) {
        Set<Id> contentDocumentIds = new Set<Id>();
        
        for (ContentDocumentLink cdl : documentLinkList) {
            documentToContactMap.put(cdl.ContentDocumentId, cdl.LinkedEntityId);
            contentDocumentIds.add(cdl.ContentDocumentId);
        }
        
        return contentDocumentIds;
    }

    /**
     * Retrieves ContentVersion records and wraps their data for UI consumption.
     */
    private static List<ContentVersionDynamicWrapper> getContentVersions(
        Attachment_Data_Column__mdt dataTableCol,
        Set<Id> contentDocumentIds,
        Map<Id, Id> documentToContactMap,
        Map<Id, Map<String, Object>> contactIdToFieldMap
    ) {
        if (contentDocumentIds.isEmpty()) {
            return new List<ContentVersionDynamicWrapper>();
        }
        
        ContentVersionQueryData queryData = prepareContentVersionQuery(dataTableCol);
        List<ContentVersion> contentVersionList = executeContentVersionQuery(queryData, contentDocumentIds);
        
        return buildContentVersionWrappers(contentVersionList, queryData, documentToContactMap, contactIdToFieldMap);
    }
    
    /**
     * Prepares content version query data
     */
    private static ContentVersionQueryData prepareContentVersionQuery(Attachment_Data_Column__mdt dataTableCol) {
        ContentVersionQueryData queryData = new ContentVersionQueryData();
        
        List<String> contentVersionFields = dataTableCol.Content_Version_Fields__c.split(',');
        queryData.fieldApiList = dataTableCol.Field_APIs__c.split(',');
        queryData.fieldApiList.add('Id');
        queryData.fieldApiList.add('ContentDocumentId');
        
        queryData.validatedContentFields = validateContentVersionFields(contentVersionFields);
        queryData.contentVersionFieldSet = new Set<String>(queryData.validatedContentFields);
        
        return queryData;
    }
    
    /**
     * Validates content version fields
     */
    private static List<String> validateContentVersionFields(List<String> contentVersionFields) {
        List<String> validatedFields = new List<String>();
        
        for (String field : contentVersionFields) {
            String cleanField = String.escapeSingleQuotes(field.trim());
            validatedFields.add(cleanField);
        }
        
        return validatedFields;
    }
    
    /**
     * Executes content version query
     */
    private static List<ContentVersion> executeContentVersionQuery(ContentVersionQueryData queryData, Set<Id> contentDocumentIds) {
        try {
            String contentVersionQuery = 'SELECT {0} FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds ORDER BY Verified__c DESC LIMIT 50000';
            contentVersionQuery = String.format(contentVersionQuery, new List<String>{
                String.join(queryData.validatedContentFields, ',')
            });
            
            Map<String, Object> bindVars = new Map<String, Object>{
                'contentDocumentIds' => contentDocumentIds
            };
            
            return Database.queryWithBinds(contentVersionQuery, bindVars, AccessLevel.USER_MODE);
            
        } catch (QueryException e) {
            handleError('Error querying ContentVersion records', e);
            return new List<ContentVersion>(); // Never reached
        }
    }
    
    /**
     * Builds content version wrappers
     */
    private static List<ContentVersionDynamicWrapper> buildContentVersionWrappers(
        List<ContentVersion> contentVersionList,
        ContentVersionQueryData queryData,
        Map<Id, Id> documentToContactMap,
        Map<Id, Map<String, Object>> contactIdToFieldMap
    ) {
        List<ContentVersionDynamicWrapper> result = new List<ContentVersionDynamicWrapper>();
        
        for (ContentVersion cv : contentVersionList) {
            ContentVersionDynamicWrapper wrapper = createContentVersionWrapper(cv, queryData, documentToContactMap, contactIdToFieldMap);
            result.add(wrapper);
        }
        
        return result;
    }
    
    /**
     * Creates a single content version wrapper
     */
    private static ContentVersionDynamicWrapper createContentVersionWrapper(
        ContentVersion cv,
        ContentVersionQueryData queryData,
        Map<Id, Id> documentToContactMap,
        Map<Id, Map<String, Object>> contactIdToFieldMap
    ) {
        Id contactId = documentToContactMap.get(cv.ContentDocumentId);
        Map<String, Object> contactFields = contactId != null ? contactIdToFieldMap.get(contactId) : null;
        
        ContentVersionContext ctx = new ContentVersionContext();
        ctx.cv = cv;
        ctx.contactFields = contactFields;
        ctx.contentFields = queryData.contentVersionFieldSet;
        ctx.fieldApiList = queryData.fieldApiList;

        ContentVersionDynamicWrapper wrapper = new ContentVersionDynamicWrapper();
        populateWrapperValues(wrapper, ctx);
        
        return wrapper;
    }


    /**
     * Populates a ContentVersionDynamicWrapper with values from ContentVersion and related entity fields.
     */
    private static void populateWrapperValues(
        ContentVersionDynamicWrapper wrapper,
        ContentVersionContext ctx
    ) {
        for (String name : ctx.fieldApiList) {
            if (ctx.contentFields.contains(name)) {
                wrapper.values.put(name, ctx.cv.get(name));
            } else if (ctx.contactFields != null && ctx.contactFields.containsKey(name)) {
                wrapper.values.put(name, ctx.contactFields.get(name));
            }
        }
    }

    /**
     * Utility to retrieve nested field values from an SObject using dot notation.
     */
    public static Object getFieldValue(SObject record, String fieldPath) {
        //if (record == null || String.isBlank(fieldPath)) return null;
        
        List<String> parts = fieldPath.split('\\.');
        if (parts.size() == 1) {
            return record.get(fieldPath);
        }
        
        return getNestedFieldValue(record, parts);
    }
    
    /**
     * Gets nested field value by traversing relationship path
     */
    private static Object getNestedFieldValue(SObject record, List<String> parts) {
        SObject current = record;
        
        for (Integer i = 0; i < parts.size() - 1; i++) {
            current = getRelatedRecord(current, parts[i]);
        }
        
        return current.get(parts[parts.size() - 1]);
    }
    
    /**
     * Gets related record safely
     */
    private static SObject getRelatedRecord(SObject record, String relationshipName) {
        return record != null ? record.getSObject(relationshipName) : null;
    }

    /**
     * Wrapper class for returning both column metadata and data rows to the UI.
     */
    public class Wrapper {
        @AuraEnabled public List<Map<String, Object>> dataColList { get; set; }
        @AuraEnabled public List<ContentVersionDynamicWrapper> dataList { get; set; }
        
        /**
         * Default constructor
         */
        public Wrapper() {
            this.dataColList = new List<Map<String, Object>>();
            this.dataList = new List<ContentVersionDynamicWrapper>();
        }
        
        /**
         * Constructor with parameters
         */
        public Wrapper(List<Map<String, Object>> dataColList, List<ContentVersionDynamicWrapper> dataList) {
            this.dataColList = dataColList != null ? dataColList : new List<Map<String, Object>>();
            this.dataList = dataList != null ? dataList : new List<ContentVersionDynamicWrapper>();
        }
    }

    /**
     * Wrapper for dynamic ContentVersion data, used for UI display.
     */
    public class ContentVersionDynamicWrapper {
        @AuraEnabled public Map<String, Object> values { get; set; }
        //Constructor
        public ContentVersionDynamicWrapper() {
            values = new Map<String, Object>();
        }
    }
}