/*
 * Copyright (c) 2016, salesforce.com, inc.
 * All rights reserved.
 * Licensed under the BSD 3-Clause license.
 * For full license text, see LICENSE.txt file in the repo root  or https://opensource.org/licenses/BSD-3-Clause
 */

public with sharing class MetadataMappingInfo {

  private final Set<String> standardFields = new Set<String>();
  private String customSettingName;
  private String customMetadadataTypeName;

  private List<String> srcFieldNames;
  private List<sObject> recordList;
  private Map<String, Schema.DescribeFieldResult> srcFieldResultMap;

  private Map<String, String> csToMDT_fieldMapping = new Map<String, String>();

 //Constructor initializes the standardFields set with default field names.
  public MetadataMappingInfo() {
    standardFields.add(AppConstants.DEV_NAME_ATTRIBUTE);
    standardFields.add(AppConstants.LABEL_ATTRIBUTE);
    standardFields.add(AppConstants.DESC_ATTRIBUTE);
  }

  //Returns the set of standard field names.
  public Set<String> getStandardFields() {
    return standardFields;
  }

  //Returns the list of source field names.
  public List<String> getSrcFieldNames() {
    return srcFieldNames;
  }

  //Returns the list of sObject records.
  public List<sObject> getRecordList() {
    return recordList;
  }

  //Sets the list of source field names.
  public void setSrcFieldNames(List<String> names) {
    this.srcFieldNames = names;
  }

  //Sets the list of sObject records.
  public void setRecordList(List<sObject> records) {
    this.recordList = records;
  }
 
  //Returns the mapping from Custom Setting fields to Metadata Type fields.
  public Map<String, String> getCSToMDT_fieldMapping() {
    return this.csToMDT_fieldMapping;
  }

  //Sets the mapping from Custom Setting fields to Metadata Type fields.
  public void setCSToMDT_fieldMapping(Map<String, String> csToMDT_fieldMapping) {
    this.csToMDT_fieldMapping = csToMDT_fieldMapping;
  }

  //Returns the name of the custom setting.
  public String getCustomSettingName() {
    return this.customSettingName;
  }

  //Sets the name of the custom setting.
  public void setCustomSettingName(String customSettingName) {
    this.customSettingName = customSettingName;
  }

  //Returns the name of the custom metadata type.
  public String getCustomMetadadataTypeName() {
    return this.customMetadadataTypeName;
  }

  //Sets the name of the custom metadata type.
  public void setCustomMetadadataTypeName(String customMetadadataTypeName) {
    this.customMetadadataTypeName = customMetadadataTypeName;
  }

  // Returns the map of source field names to their DescribeFieldResult.
  public Map<String, Schema.DescribeFieldResult> getSrcFieldResultMap() {
    return this.srcFieldResultMap;
  }

  //Sets the map of source field names to their DescribeFieldResult.
  public void setSrcFieldResultMap(Map<String, Schema.DescribeFieldResult> fieldResult) {
    this.srcFieldResultMap = fieldResult;
  }

}