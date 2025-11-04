@isTest
public class SnowbeardRESTTEST {
    static testMethod void testGetAccessToken(){
        Test.setMock(HttpCalloutMock.class, new SnowbeardMock());
        String accessToken = SnowbeardRESTUtility.getAccessToken();
    }
    
    static testMethod void sendVoidEnvelope(){
        DocuSign_Key__mdt DocuSignCredential = new DocuSign_Key__mdt(userId__c = 'useridxyz', iss__c = 'integrationkey', accountId__c = '123456', privatekey__c = 'privatekey');
        Test.setMock(HttpCalloutMock.class, new SnowbeardMock());
        SnowbeardRESTUtility.sendEnvlelopeFromTemplateWithJWT();
    }
    
    static testMethod void testDocuSignAPICall(){
        // List<String> DocuSignParametersList = new List<String>{'envelopeId', 'void reason'};
        Test.setMock(HttpCalloutMock.class, new SnowbeardMock());
        DocuSignAPICallClass.voidEnvelope('envelopeId');
    }
}