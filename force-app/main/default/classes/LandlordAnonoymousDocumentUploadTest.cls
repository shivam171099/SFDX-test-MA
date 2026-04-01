@IsTest
private class LandlordAnonoymousDocumentUploadTest {
    @IsTest
    static void testInvokeMethod() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        options.put('guestcaseId', 'caseId'); 
        // Invoke the method
        Boolean result = new LandlordAnonoymousDocumentUpload().invokeMethod('getLandlordAnonoymousDocumentUpload', input, output, options);
    }
    
    @IsTest
    static void testGetLandlordAnonoymousDocumentUploadApex() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        options.put('guestcaseId', 'caseId'); 
        // Call the method directly
        Test.startTest();
        LandlordAnonoymousDocumentUpload.getLandlordAnonoymousDocumentUploadApex(input, output, options);
        Test.stopTest();
    }
}