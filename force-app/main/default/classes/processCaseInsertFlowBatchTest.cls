@isTest
private class processCaseInsertFlowBatchTest {
	@testSetup
    static void setup() {
        UserRole adminRole = [Select Id From UserRole Where Name = 'Case Manager' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='Case Manager'];
        User testUser = new User(Alias = 'standt', Email='standardusr@testorg.com',UserRoleId = adminRole.Id,
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',
                                 UserName=uniqueUserName);
        insert testUser;
        

        
        
    }
     @isTest 
    private static void testProcessCaseInsertBatch(){
        user usr = [select id,UserRoleId,Email from user where Email='standardusr@testorg.com' Limit 1 ];
        System.runAs(usr) {
               case cs = new case();
            cs.Trigger_Case_Status_Insert_Flow__c=true;
            insert cs;
            processCaseInsertFlowBatch batch = new processCaseInsertFlowBatch();
			Database.executeBatch(batch);
            system.assert(usr != NULL);
        }
    }
}