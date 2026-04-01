@isTest
global class MockERAPIdMEController implements HttpCalloutMock{

    HttpResponse response;
    public MockERAPIdMEController(String req){
        this.response = new HttpResponse();
        if(req.equals('POST')){
            this.response.setBody('{"access_token":"59356467b3c1425dacdeebdeacd4869e","token_type":"bearer","expires_in":300,"scope":"http://idmanagement.gov/ns/assurance/ial/2/aal/2","refresh_token":"efa17bb02c094663b619044cf129a6f3","refresh_expires_in":604800}');
            this.response.setStatusCode(200);
        }
        else if(req.equals('GET')){
            this.response.setBody('{"attributes":[{"handle":"city","name":"City","value":"CLEVELAND"},{"handle":"email","name":"Email","value":"eduardoTest@gmail.com"},{"handle":"identifier","name":"External ID","value":"003BZ00000EP58gYAD"},{"handle":"fname","name":"First Name","value":"Eduardo"},{"handle":"lname","name":"Last Name","value":"Marques"},{"handle":"phone","name":"Phone","value":"11234567890"},{"handle":"zip","name":"Postal Code","value":"44105-5331"},{"handle":"state","name":"State","value":"OH"},{"handle":"street","name":"Street","value":"4200 E 111TH ST"},{"handle":"uuid","name":"Unique Identifier","value":"b33cf62ecc98483b9814cffb3a98ba04"}],"status":[{"group":"identity","subgroups":["IAL2"],"verified":true},{"group":"liveness","subgroups":[],"verified":true}]}');
            this.response.setStatusCode(200);
        }
        else{
            this.response.setBody('');
        }
    }

    global HTTPResponse respond(HTTPRequest req) {
        return this.response;
    }
}