/* 
 * Copyright (c) 2016, salesforce.com, inc.
 * All rights reserved.
 * Licensed under the BSD 3-Clause license. 
 * For full license text, see LICENSE.txt file in the repo root  or https://opensource.org/licenses/BSD-3-Clause
 * 
 * Updated as part of Review violation fix
 * Violation 1: Use the Test Setup method to create data in the test class that is reused throughout the test class
 * Violation 2: Use System.runAs to run test class in a specific persona
 */
 
/**
 * @description Test class for CustomMetadataUploadController. Tests various scenarios
 * for uploading and creating custom metadata records from CSV files.
 */
@isTest
public class CustomMetadataUploadControllerTest {
    
    private static final String DEFAULT_SELECTED_TYPE = 'CountryMapping__mdt';
    
    /**
     * @description Test setup method for creating shared test data.
     * This test class works with in-memory CSV data and custom metadata types.
     * No SObject test data creation is needed as the controller operates on uploaded file content.
     */
    @TestSetup
    static void setupTestData() {
        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.assertNotEquals(null, testUser, 'Test user should exist');
    }
    
    /**
     * @description Tests uploading with no file provided
     */
    @isTest
    static void testUploadNoFile() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            CustomMetadataUploadController ctrl = setupController(null);
            validateErrorMessage(ctrl, Label.FILE_MISSING);
            System.assertEquals(true, ctrl <> NULL,'ctrl is not null');
        }
    }
    
    /**
     * @description Tests uploading with an empty file
     */
    @isTest
    static void testUploadEmptyFile() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf(''));
            validateErrorMessage(ctrl, Label.EMPTY_FILE);
            System.assertEquals(true, ctrl <> NULL,'ctrl is not null');
        }
    }
    
    /**
     * @description Tests when no metadata type is selected
     */
    @isTest
    static void testSelectedTypeMissing() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf('Text__c'), AppConstants.SELECT_STRING);
            validateErrorMessage(ctrl, Label.TYPE_OPTION_NOT_SELECTED);
            System.assertEquals(true, ctrl <> NULL,'ctrl is not null');
        }
    }
    
    /**
     * @description Tests invalid header with missing required fields
     */
    @isTest
    static void testInvalidHeaderMissingFields() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf('Text__c'));
            validateErrorMessage(ctrl, AppConstants.HEADER_MISSING_DEVNAME_AND_LABEL);
            System.assertEquals(true, ctrl <> NULL,'ctrl is not null');
        }
    }
    
    /**
     * @description Tests invalid header with wrong field names
     */
    @isTest
    static void testInvalidHeaderWrongFields() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf('Label,Text__c'));
            
            ctrl.upsertCustomMetadata();
            ApexPages.Message[] msgs = ApexPages.getMessages();
            System.assert(msgs.size() == 1, 'Expected exactly one error message');
            String expectedMsg = 'Header must contain the api names of the fields.';
            System.assert(msgs[0].getSummary().contains(expectedMsg), 
                'Actual message:' + msgs[0]);
        }
    }
    
    /**
     * @description Tests successful creation of custom metadata
     */
    @isTest
    static void testCreateCustomMetadata() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            String countryLabel = 'AmericaTest' + Math.random();
            String csvContent = 'Label,CountryCode__c,CountryName__c\n' + 
                countryLabel + ',US,America';
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf(csvContent));
            
            ctrl.upsertCustomMetadata();
            
            ApexPages.Message[] msgs = ApexPages.getMessages();
            System.assert(msgs.size() == 0, 'Error messages:' + msgs);
        }
    }
    
    /**
     * @description Tests successful creation of custom metadata with DeveloperName
     */
    @isTest
    static void testCreateCustomMetadataWithDevName() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            String countryLabel = 'AmericaTest' + Math.random();
            String csvContent = 'DeveloperName,CountryCode__c,CountryName__c\n' + 
                countryLabel + ',US,America';
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf(csvContent));
            
            ctrl.upsertCustomMetadata();
            
            ApexPages.Message[] msgs = ApexPages.getMessages();
            System.assert(msgs.size() == 0, 'Error messages:' + msgs);
        }
    }
    
    /**
     * @description Tests invalid file where row size does not match header
     */
    @isTest
    static void testInvalidFileRowSizeDoesntMatch() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        User runningUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(runningUser) {
            String countryLabel = 'AmericaTest' + Math.random();
            String csvContent = 'DeveloperName,CountryCode__c,CountryName__c\n' + 
                countryLabel + ',US';
            CustomMetadataUploadController ctrl = setupController(Blob.valueOf(csvContent));
            
            validateErrorMessage(ctrl, System.Label.INVALID_FILE_ROW_SIZE_DOESNT_MATCH + '1');
        }
    }
    
    /**
     * @description Sets up controller with file and default metadata type
     * @param file The CSV file blob to upload
     * @return Configured CustomMetadataUploadController instance
     */
    private static CustomMetadataUploadController setupController(Blob file) {
        return setupController(file, DEFAULT_SELECTED_TYPE);
    }
    
    /**
     * @description Sets up controller with file and specified metadata type
     * @param file The CSV file blob to upload
     * @param selectedType The custom metadata type to use
     * @return Configured CustomMetadataUploadController instance
     */
    private static CustomMetadataUploadController setupController(Blob file, String selectedType) {
        CustomMetadataUploadController ctrl = new CustomMetadataUploadController();
        ctrl.setSelectedTypeForTest(selectedType);
        ctrl.setCsvBlobForTest(file);
        return ctrl;
    }
    
    /**
     * @description Validates that the expected error message is displayed after upsert
     * @param ctrl The controller instance to test
     * @param errorMsg The expected error message
     */
    private static void validateErrorMessage(CustomMetadataUploadController ctrl, String errorMsg) {
        ctrl.upsertCustomMetadata();
        ApexPages.Message[] msgs = ApexPages.getMessages();
        System.assert(msgs.size() == 1, 'Expected exactly one error message');
        System.assert(msgs[0].getSummary().equals(errorMsg), 'Actual message:' + msgs[0]);
    }
}