public without sharing class DocuSignAPICallClass {   
    // for production use 'www.docusign.net/restapi/v2'
    // for sandbox use 'https://demo.docusign.net/restapi/v2'
    private static final String BASE_URL = 'https://na4.docusign.net/restapi/v2.1/accounts/64856236/envelopes';
    private static final String STATUS_VOID = 'voided';
   
    @future  (callout=true)
    //@InvocableMethod(label='Void an Envelope' description='Calls DocuSign API to void an envelope')
    public static void voidEnvelope(String envelopeId){
        // String endpoint = String.format('{0}/accounts/{1}/envelopes/{2}', new String[]{BASE_URL, ACCOUNT_ID, envelopeId});
        String endpoint = BASE_URL + '/' + envelopeId;
        System.debug('endpoint: ' + endpoint);
        DocusignStatusRequest statusUpdate = new DocusignStatusRequest();
        statusUpdate.status = STATUS_VOID;
        statusUpdate.voidedReason = 'An alternate Quote for this deal has already been signed';
        // initialize the api client for the desired environment
        String bearerToken = 'Bearer ' + SnowbeardRESTUtility.getAccessToken();
        System.debug('bearerToken: ' + bearerToken);
        Http h = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('PUT');
        request.setHeader('Authorization', bearerToken);
        request.setBody(JSON.serialize(statusUpdate));
        HttpResponse response = h.send(request);
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
            response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug(response.getBody());
        }
    }
    public class DocusignStatusRequest{
        public String status {get; set;}
        public String voidedReason {get; set;}
    }
}