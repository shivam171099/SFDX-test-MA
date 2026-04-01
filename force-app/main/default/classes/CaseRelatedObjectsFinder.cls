// Class to find related object
public class CaseRelatedObjectsFinder {
    // Method to call helper methods
    public static void findAllRelatedObjects() {
        // Set to store unique related object names
        Set<String> relatedObjects = new Set<String>();
        
        // Part 1: Find objects that reference Case through lookup/master-detail fields
        findObjectsReferencingCase(relatedObjects);
        
        // Part 2: Get child relationships from Case object
        findChildRelationships(relatedObjects);
        
        // Part 3: Print all related objects in alphabetical order
        printRelatedObjects(relatedObjects);
    }
	// Part 1: Find objects that reference Case through lookup/master-detail fields
    private static void findObjectsReferencingCase(Set<String> relatedObjects) {
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        
        for(String objectName : globalDescribe.keySet()) {
            Schema.DescribeSObjectResult objDescribe = globalDescribe.get(objectName).getDescribe();
            // Skip certain system objects that could cause governor limit issues
            if(objectName.startsWith('SBQQ') || objectName.startsWithIgnoreCase('Flow') || 
               objectName.endsWithIgnoreCase('Share') || objectName.endsWithIgnoreCase('History') ||
               objectName.endsWithIgnoreCase('Feed') || objectName.containsIgnoreCase('__hd')) {
                continue;
            }
            
            try {
                Map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
                
                for(Schema.SObjectField field : fieldMap.values()) {
                    Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                    List<Schema.sObjectType> references = fieldDescribe.getReferenceTo();
                    
                    for(Schema.sObjectType reference : references) {
                        if(reference == Schema.Case.SObjectType) {
                            String relationshipInfo = objDescribe.getName() + ' (via ' + fieldDescribe.getName() + ')';
                            relatedObjects.add(objDescribe.getName());
                            break;
                        }
                    }
                }
            } catch(Exception e) {
               // Skip objects that may cause issues when describing
              CreateLogMessage.logMessageRecord('CaseRelatedObjectsFinder', 'findObjectsReferencingCase', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');/*Added Logging - as part of review now fix:Neha*/
            }
        }
    }
        // Part 2: Get child relationships from Case object
    private static void findChildRelationships(Set<String> relatedObjects) {
        Schema.DescribeSObjectResult caseDescribe = Schema.SObjectType.Case;
        List<Schema.ChildRelationship> childRelationships = caseDescribe.getChildRelationships();
        
        for(Schema.ChildRelationship relationship : childRelationships) {
            Schema.SObjectType childObject = relationship.getChildSObject();
            Schema.SObjectField field = relationship.getField();
            String childObjectName = childObject.getDescribe().getName();
            String relationshipInfo = childObjectName + ' (via ' + field.getDescribe().getName() + ')';
            relatedObjects.add(childObjectName);
        }
    }
    // Part 3: Print all related objects in alphabetical order
    private static void printRelatedObjects(Set<String> relatedObjects) {
        List<String> sortedObjects = new List<String>(relatedObjects);
        sortedObjects.sort();
        
        // List standard objects first, then custom objects
        List<String> standardObjects = new List<String>();
        List<String> customObjects = new List<String>();
        
        for(String obj : sortedObjects) {
            if(obj.endsWith('__c') || obj.endsWith('__mdt') || obj.endsWith('__b') || obj.endsWith('__e')) {
                customObjects.add(obj);
            } else {
                standardObjects.add(obj);
            }
        }
        
        // Create comma-separated lists
        String standardObjectsCSV = String.join(standardObjects, ', ');
        String customObjectsCSV = String.join(customObjects, ', ');
        String allObjectsCSV = String.join(sortedObjects, ', ');
    }
    
    // Optional: Method to find common junction objects between Case and another object
    public static void findJunctionObjects(String otherObjectName) {
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        List<String> junctionObjects = new List<String>();
        
        Schema.SObjectType otherObjectType = globalDescribe.get(otherObjectName);
        if(otherObjectType == null) {
            return;
        }
        
        for(String objectName : globalDescribe.keySet()) {
            Schema.DescribeSObjectResult objDescribe = globalDescribe.get(objectName).getDescribe();
            // Skip certain system objects
            if(objectName.startsWith('SBQQ') || objectName.startsWithIgnoreCase('Flow')) {
                continue;
            }
            
            try {
                Map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
                Boolean hasCaseRef = false;
                Boolean hasOtherRef = false;
                
                for(Schema.SObjectField field : fieldMap.values()) {
                    Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                    List<Schema.sObjectType> references = fieldDescribe.getReferenceTo();
                    
                    for(Schema.sObjectType reference : references) {
                        if(reference == Schema.Case.SObjectType) {
                            hasCaseRef = true;
                        }
                        if(reference == otherObjectType) {
                            hasOtherRef = true;
                        }
                    }
                }
                
                if(hasCaseRef && hasOtherRef) {
                    junctionObjects.add(objDescribe.getName());
                }
            } catch(Exception e) {
                // Skip objects that may cause issues
                continue;
            }
        }
    }
}