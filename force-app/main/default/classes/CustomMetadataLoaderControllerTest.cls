/* 
* Copyright (c) 2016, salesforce.com, inc.
* All rights reserved.
* Licensed under the BSD 3-Clause license. 
* For full license text, see LICENSE.txt file in the repo root  or https://opensource.org/licenses/BSD-3-Clause
*/

@IsTest
public class CustomMetadataLoaderControllerTest {
    @testSetup
    //test method
    static void setupData() {
        //inserted user as part of review now - to run test class in a specific persona
        UserRole adminRole = [Select Id From UserRole Where Name = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', 
                                 Email='standardusr@testorg.com',
                                 UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', 
                                 LastName='Testing', 
                                 LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', 
                                 ProfileId = prof.Id,
                                 DigestFrequency='D',
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName
                                );
        
        insert testUser;
    }
    // This method is to test testCheckMdApiSucceeds()
   /* public static testmethod void testCheckMdApiSucceeds() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr){
        CustomMetadataLoaderController cntlr = setup();
        PageReference result = cntlr.checkMdApi();
        System.assertEquals(Page.CustomMetadataRecordUploader.getUrl(), result.getUrl());
        }
    }*/
    // This method is to test testCheckMdApiFails()
    public static testmethod void testCheckMdApiFails() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr)
        {
            CustomMetadataLoaderController cntlr = setup();
            ApexPages.currentPage().getHeaders().put('Host', 'na1.salesforce.com');
            MetadataUtil.mdApiStatus = MetadataUtil.Status.UNAVAILABLE;
            try {
                PageReference result = cntlr.checkMdApi();
                System.assertEquals(result, null, 'Result should be null when MD API is unavailable');
                System.assertEquals('na1', cntlr.prefixOrLocal, 'Prefix should be na1 for na1.salesforce.com host');
            } finally {
                MetadataUtil.mdApiStatus = MetadataUtil.Status.NOT_CHECKED;
            }
        }
    }
    // This method is to test testDisplayMetadataResponse()
    public static testmethod void testDisplayMetadataResponse() {
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr)
        {
            CustomMetadataLoaderController cntlr = setup();
            cntlr.metadataResponse = '';
            cntlr.displayMetadataResponse();
            System.assert(!cntlr.metadataConnectionWarning, 'Metadata connection warning should be false when response is empty');
            cntlr.metadataResponse = 'Danger, Will Robinson!';
            cntlr.displayMetadataResponse();
            System.assert(cntlr.metadataConnectionWarning, 'Metadata connection warning should be true when response contains error message');
            cntlr.currentPage = 1;
            RAA_Mapping__mdt[] raameta = cntlr.getRecords();
        }
        
    }
    // This method is to test CustomMetadataLoaderController()
    static CustomMetadataLoaderController setup() {
        Test.setMock(WebServiceMock.class, new MDWrapperWebServiceMock());
        return new CustomMetadataLoaderController();
    }
}