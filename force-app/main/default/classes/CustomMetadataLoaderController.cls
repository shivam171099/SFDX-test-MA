/* 
 * Copyright (c) 2016, salesforce.com, inc.
 * All rights reserved.
 * Licensed under the BSD 3-Clause license. 
 * For full license text, see LICENSE.txt file in the repo root  or https://opensource.org/licenses/BSD-3-Clause
 */
 
public class CustomMetadataLoaderController {
    public String host {get; set;}
    public String metadataResponse {get; set;}
    public Boolean metadataConnectionWarning {get; set;}
    public String prefixOrLocal {get; set;}
    public Integer currentPage { get; set; }
    public Integer totalPages { get; set; }
    
    /** 
      * Get RAA_Mapping__mdt metadata records
      * @return metadata records 
   	*/
    public List<RAA_Mapping__mdt> getRecords() {
    Integer pageSize = 10; // change this to the desired page size
    Integer start = (currentPage - 1) * pageSize;
    List<RAA_Mapping__mdt> records = [SELECT Id FROM RAA_Mapping__mdt  ];
    Integer totalRecords = [SELECT COUNT() FROM RAA_Mapping__mdt ];
    totalPages = (totalRecords + pageSize - 1) / pageSize;
    return records;
}
    /**
     * Checks the connection to the Salesforce Metadata API.
     * 
     * If the connection is successful, navigates the user to the Custom Metadata Record Uploader page.
     * If the connection fails, sets a warning flag, retrieves the host and namespace prefix,
     * and displays error messages instructing the user to create a Remote Site Setting.
     *
     * @return PageReference to the uploader page if successful, otherwise null.
     */
    public PageReference checkMdApi() {
        
        if (MetadataUtil.checkMetadataAPIConnection()) {
            return continueToUploader();
        }
        // Get Host Domain
        host = ApexPages.currentPage().getHeaders().get('Host');
        // Get namespace prefix for picklist package or placeholder for pre-packaging
        prefixOrLocal = host.substringBefore('.').replaceAll('-', '_');
        metadataConnectionWarning = true;
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Unable to connect to the Salesforce Metadata API.'));
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'A Remote Site Setting must be created in your org before you can use this tool.'));
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Press the Create Remote Site Setting button to perform this step or refer to the post install step below to perform this manually.'));
        return null;
    }
    
    /** 
      * Navigates the user to the Custom Metadata Record Uploader Visualforce page.
   	*/
    public PageReference continueToUploader() {
        return Page.CustomMetadataRecordUploader;
    }
    
    /** 
      * Display the response from the client side Metadata API callout
   	*/
    public PageReference displayMetadataResponse()
    {
        // Display the response from the client side Metadata API callout
        if(metadataResponse.length()==0){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Info, 'Remote Site Setting dlrs_mdapi has been created.' ));
            metadataConnectionWarning = false;
        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, metadataResponse));
            metadataConnectionWarning = true;
        }
        return null;
    }
}