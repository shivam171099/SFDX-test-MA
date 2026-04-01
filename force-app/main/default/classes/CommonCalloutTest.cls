@isTest 
private class CommonCalloutTest{
    static testMethod void testPostCallout() {
        Test.setMock(HttpCalloutMock.class, new CommonCalloutMock());  
        String strResp = CommonCallout.callout('Test','GOOGLE_API');
    }
}