@isTest
global class CommonCalloutMock implements HttpCalloutMock {
    global static HTTPResponse respond(HTTPRequest request) {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setBody('{"success":true}');
        response.setStatusCode(200);
        
        return response; 
    }
}