//This class has two methods getAccessToken() returns a JWT token which is good for one hour. 
//The necessary account and private key values are hard coded in this example. You will need to store these securely.
//
//The sendEnvlelopeFromTemplateWithJWT() method demonstrates using the JWT access token in your header when you make
//a REST API call to send an envelope.
//
//To test call SnowbeardRESTUtility.sendEnvlelopeFromTemplateWithJWT();

public class SnowbeardRESTUtility {
    
    
    //This method will call the SnowbeardJWT class to obtain an access token from DocuSign
    public static String getAccessToken() {
        DocuSign_Key__mdt DocuSignCredential = [SELECT accountid__c, iss__c, privatekey__c, userId__c FROM DocuSign_Key__mdt];
        String accountId = DocuSignCredential.accountId__c;
        System.debug('accountId: ' + accountId);
        String integrationkey = DocuSignCredential.iss__c;
        //String integrationkey = 'ae684ffe-8300-474b-9639-f114f408a1a9';
        System.debug('integrationkey: ' + integrationkey);
        String privatekey = DocuSignCredential.privatekey__c;
        //String privatekey = 'MIIEogIBAAKCAQEAhitD1VHeneDb8YOZakLD6y3u/SCIULKjT41MokloSzGgxnSZAuA8RKFaNc8DcwgdG16YghR9Hh28LfeHHK6WtHi8q1xMsiY8OA1yUcNbdGR49WldKL92wdLYEuGC4xpRUTgQATmTA8NWLjkV0I5oYTm9MVyjgAXitHlQr6aLKD/0/PWoLEbBM2dJ792GaFRjnq+Rzm47lEf31oRsOp6xv8yvne4Usn4RL6rG1wTiDLClm3+5EhtMQ4jUELkLFboBqe1Vwjzm/KnN3FioiKs99KGGIPSfeU/5JfQH+8m7TRAM6LuDQNNopnlQUJtUZ3vuyYRdRsM3XiBI13G+6dlmnQIDAQABAoIBAADWnV5kXBE9efJY4akF0MaT62XegauLajTRi7SJ4+JwZXJIATrA3u+I2JD0ga+C0fe9UBOkACIjimz5GnmF58Ap7vfdJEeKsJ6jCt9S6qvgAtd5uJDMHXhZkmsPyKsVm4N357WyP+Zqnou8ZJQAh8tvumxoCUeAAeohxezLDByMw15zqdvvoPEfQPkVzu8jgOFJYShXmLFdWaWCbbJI7qDgdfFfpTCw9Q135Q/rlwS1JBm8j0qDUhBVd/pMRXpAI1JDGR6Nr8j7/KYKpv0wSNST8Up/vXBnKyrb21xHYhMj5Ms7/Uv7tjSxLM0zd3RYWNhZoamgWWAtvxQzsI6y5eECgYEA7WJOMPF4+lAWISszLHCShc9Efp1bPFf8rOlHA2RD6n3Deu5bE7qdUeSuS22kGp48HQgdMhSWXFCDZWMrvntxfopgiTsemlKnlGCfGQHGiy4DbyFiFg3Y8DyOQOoEqN6U1gpLpySgJpVpvHhbJVPm4QzQbudz1T+j/MTprfDoWPECgYEAkLDTqD3v7I2MfUO1R48VUAglF73jJqT69B5EeFUuIlZMNbolj+r4WcCMP4M6DtNRVRPA6Hf6uwcBfJPD0+87VszEgvpEiOJqOrc9ItmOGlMbM8q6RdBcG/YysMqpqCQbm3A7o90N8XtpSnd/OiJlvFgRYi1KYXn+ev27yrZkCG0CgYB8xn9zGnoMmKwJIzvyz/k0fI30P6IFRfp6qOO61KkeSJzHsSIObLjkot86ppbrpuDSIcG24TtnqqpmUIpdxWUSromvmHOtimSriV4XNue1oKoNb+6uyPiOzkW3uUpZuSVinGbHpGjJ3x+FAX5nUIK7KJEmumIYZSs9YgOyej6nAQKBgFI7DK9rM/XepF90oYwft18aoeoSUwxdavpeUU+KKYP+Q6WtOzfFtItdsNdPvyk509lkNphnx6mPW7rvR7YlGjZEfdJqZZTeCL2B8k7iEa7IWIdgyehveEmz7C8pnq4eh0oZyOth8FCzcK2PqFDjx6n46zg+wS0Q5h4EIjwc2FEpAoGAdqUOgu0T1vrukxfLPyx/wHdQnm/XWe3t0MYDZ96F8mv9IY/oFP4mwfKH9Bq4C8p+wqmHTIldNcfnyLAX6DN7j+mzmYvS6KzOGdclaUesyH8csSoCw+06GFcKdW/DtjphjtpaadJcFcLu4xBJSVwNFIwg4zdXGzTG0u0MjRfItDg=';
        System.debug('privatekey: ' + privatekey);
        String userId = DocuSignCredential.userId__c;
        //String userId = '2e6fc0d2-2232-461c-9d48-b63a8936f22b';
        System.debug('userId: ' + userId);
        String access_token = null;
        
        //Instantiate a request object
        HttpRequest req = new HttpRequest();
        //set the request METHOD
        req.setMethod('POST');
        
        //set the request endpoint
        String authendpoint = 'https://account.docusign.com/oauth/token';  //This is demo. Prod is 'https://account.docusign.com/oauth/token'
        System.Debug(LoggingLevel.INFO, '**RequestAuthEndpoint' + authendpoint);
        req.setEndPoint(authendpoint);

        //set the request headers
        //1. Content -type
        String authRequestContentType = 'application/x-www-form-urlencoded'; 
        System.Debug(LoggingLevel.INFO, '**authRequestContentType ' + authRequestContentType);
        req.setHeader('Content-type', authRequestContentType);

        //2. Host
        String authRequestDomain = 'account.docusign.com'; // For Prod use 'account.docusign.com'
        System.Debug(LoggingLevel.INFO, '**authRequestDomain ' + authRequestDomain);
        req.setHeader('Host', authRequestDomain);

        //Body of the request
        String alg = 'RS256';
        //String userId = userid; //EDIT- This is the DocuSign UserId for the user that authenticates
        //String iss = integrationkey; //EDIT- This is the integrator key
        //The private key must be copied from DocuSign to a text file. The Begin Private key header and the End Private Key footer and all line breaks must be removed.
        //EDIT the pkey
        //string pkey = privatekey;
            
        String scope = 'signature'; 
        SnowbeardJWT jwtObject = new SnowbeardJWT(alg, userId, integrationkey, privatekey, scope, authRequestDomain);
        //Set the request body  
        String requestBodyGrantType = 'grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion='; 
        
        System.debug('Before jwtObject.issue()');
        String requestBody = requestBodyGrantType +  jwtObject.issue();
        System.debug('After .issue()');
        System.Debug(LoggingLevel.INFO, '**RequestAuthBody' + requestBody);
        req.setBody(requestBody);

        //call the service
        Http http = new Http();
        HTTPResponse res = http.send(req);

        System.Debug(LoggingLevel.INFO, '**ResponseAuthBody' + res.getbody());
        System.Debug(LoggingLevel.INFO, '**ResponseAuth' + res);
        
        //Obtain the access token from the Response
        if (res.getStatusCode() == 200) {
            System.JSONParser parser = System.JSON.createParser(res.getBody());
            while (parser.nextToken() != null) {
                if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'access_token')) {
                    parser.nextToken();
                    access_token = parser.getText();
                    System.debug('access token is: ' + access_token);
                    break;
                } else{
                    String error = JSON.createParser(res.getBody()).getText();
                    System.debug('error is: ' + error);
                }
            }
        }

        return access_token;

    }
    
    public static void sendEnvlelopeFromTemplateWithJWT(){
        
        // String account = accountId; //EDIT to your accountId
        DocuSign_Key__mdt DocuSignCredential = [SELECT accountid__c, iss__c, privatekey__c, userId__c FROM DocuSign_Key__mdt];
        String account = DocuSignCredential.accountid__c;
        
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        //EDIT in production the use the base Url in DocuSign Apps And Keys for your prod account.
        req.setEndpoint('https://account.docusign.net/restapi/v2.1/accounts/' + account + '/envelopes/');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept','application/json'); 
        req.setHeader('Content-Type','application/json'); 
        //Get JWT Token
        String access_token = SnowbeardRESTUtility.getAccessToken();
        req.setHeader('Authorization', 'Bearer ' + access_token);
        System.debug(access_token);
        //Edit the request body use a templateId and email and roleName that matches your account and use case.
        req.setBody('{"status": "sent", "emailBlurb": "An envelope needs signing!","emailSubject": "Signing request","templateId": "f2754518-367c-46cd-957c-xxxxxxxxxxxx","templateRoles": [{"name": "Bob","email": "bob@company.com","routingOrder": "1","roleName": "Customer"}]}');
        HttpResponse response = http.send(req);
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
                response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug(response.getBody());
        }
    }
    
  }