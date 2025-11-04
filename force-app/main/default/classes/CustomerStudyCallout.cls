/*
* Class Name        : CustomerStudyCallout
* Description       : Class is called from CustomerStudyTriggerHandlerthat sends the outbound message to http end point from Customer Study. ARID-4835. 
* Created By        : Geetha Katta
* Created Date      : Nov 19th, 2020
* History Version   : Created
* History Version   : Updated to include Chatter Notification and Navica status field from Response.
*/
global class CustomerStudyCallout{
 public static Boolean isFirstTime = true;
    @future (callout=true)
    public static void csIntegrationupdate(id csid) {
    JSONGenerator genCS = JSON.createGenerator(true);
       String clientId = '';
       String clientSecret = '';
       String scope= '';
       String bearerToken = ''; 
        try{
          Navica_End_Point_Authentication_Keys__mdt[] navkeys = [SELECT Label, Client_ID__c,Client_Secret__c, Scope__c from Navica_End_Point_Authentication_Keys__mdt where Label = 'Navica Authorization'];
            if( navkeys.size() > 0 ) {
            clientId = navkeys[0].Client_ID__c;
            clientSecret = navkeys[0].Client_Secret__c;
            scope = navkeys[0].Scope__c;
              }
            String reqbody = '&client_id='+clientId+'&client_secret='+clientSecret+'&scope='+scope+'&grant_type=client_credentials';
            system.debug('##resp1'+reqbody);
            //Http callout Method to get the token for authentication
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            String authendpoint = system.Label.Navica_Authorization_End_Point;
            req.setEndpoint(authendpoint);
            req.setBody(reqbody);
            if(!Test.isRunningTest()){
            HttpResponse res = h.send(req);
                system.debug('##res'+res);
            //Deserializing Json to retrieve access token from the response
            deserializeResponse resp1 = (deserializeResponse)JSON.deserialize(res.getbody(),DeserializeResponse.class);
             system.debug('##resp1'+resp1);
            bearerToken = resp1.access_token;
             system.debug('##bearerToken'+bearerToken);
            }else {	
                bearerToken = 'ssr4wt5hxgshgsdgshs';	
            }	
               
            //Query the fields into a string 
           String queryString;
            String fieldsList = system.Label.Customer_Study_SOQL;
            fieldsList = fieldsList.normalizeSpace().removeEnd(',');
            queryString = 'SELECT '+fieldsList+' FROM Customer_Study__c WHERE id = :csid';
            system.debug('### queryString: '+queryString);
            Customer_Study__c cs = Database.query(queryString);
            system.debug('customerstudy'+cs);
            String[] strs = new String[]{};
      for(String str :  cs.Connect_Access__c.split(';')){
          strs.add(str);
         }
            
            //Constructing Json matching to the endpoint
               genCS.writeStartObject();
                genCS.writeFieldName('organization');
                genCS.writeStartObject();
               if(cs.Account__r.Name==null){
                 genCS.writeStringField('name', '');
               }else{
                genCS.writeStringField('name', cs.Account__r.Name);
               }
                if(cs.Account__r.BillingStreet==null){
                genCS.writeStringField('address', '');
                    }else{
                genCS.writeStringField('address', cs.Account__r.BillingStreet);
                    }
                if(cs.Account__r.BillingCity==null){
                 genCS.writeStringField('city', '');
                   }else {
                 genCS.writeStringField('city',cs.Account__r.BillingCity);
                 }
                if(cs.Account__r.BillingState==null){
                 genCS.writeStringField('state', '');
                  }else {
                 genCS.writeStringField('state',cs.Account__r.BillingState);
                 }
                 if(cs.Account__r.BillingPostalCode==null){
                 genCS.writeStringField('zipcode', '');
                  }else {
                 genCS.writeStringField('zipcode',cs.Account__r.BillingPostalCode);
                 }
                 if(cs.Account__r.WebSite==null){
                 genCS.writeStringField('website', '');
                  } else {
                 genCS.writeStringField('website',cs.Account__r.WebSite);
                 }
                  if(cs.Account__r.Account_Type__c==null){
                   genCS.writeStringField('type', '');
                  } else {
                 genCS.writeStringField('type', cs.Account__r.Account_Type__c);
                  }
                  if(strs == null) {
                 genCS.writeObjectField('permissions', '');
                  }else {
                  genCS.writeObjectField('permissions', strs);
                }
                genCS.writeEndObject();
                genCS.writeFieldName('user');
                genCS.writeStartObject();
                 if(cs.Contact__r.FirstName==null){
                 genCS.writeStringField('firstName', '');
                 }else{
                genCS.writeStringField('firstName', cs.Contact__r.FirstName);
                 }
                 if(cs.Contact__r.LastName==null){
                  genCS.writeStringField('lastName', '');
                 }else{
                genCS.writeStringField('lastName', cs.Contact__r.LastName);
                 }
                  if(cs.Contact__r.Email==null){
                  genCS.writeStringField('email', '');
                 }else{
                 genCS.writeStringField('email', cs.Contact__r.Email);
                   }
                  if(cs.Contact__r.Phone==null){
                  genCS.writeStringField('phone', '');
                  }else{
                 genCS.writeStringField('phone', cs.Contact__r.Phone);
                     }
                if(cs.Initial_User_Reference_ID__c==null) {
                genCS.writeStringField('referenceId', '');
                 }else{
                  genCS.writeStringField('referenceId', cs.Initial_User_Reference_ID__c);
                 }
                genCS.writeEndObject();
                genCS.writeEndObject();
            
             // Get the JSON string.
        String jsonbody = genCS.getAsString();
           
            //Construct HTTP request
            //Http request method,Endpoint and setBody with retrieved access token
            Http objHttp = new Http();
            HttpRequest req1 = new HttpRequest();
            req1.setHeader('Content-Type','application/json' );
           // string apimkey = System.Label.APIM_Subscription_Key;
            req1.setHeader('Apim-Subscription-Key',Label.APIM_Subscription_Key);
            req1.setHeader('Authorization', 'Bearer '+bearerToken);
            String endpoint = system.Label.Customer_Study_Navica_EndPoint;
            system.debug('####'+endpoint);
            req1.setMethod('POST');
            req1.setEndpoint(endpoint);
            req1.setBody(jsonbody);
            system.debug('jsonbody'+jsonbody);
            system.debug('##req1'+req1);
            HttpResponse objResp = new HttpResponse();
            if(!Test.isRunningTest()){
              objResp = objHttp.send(req1);
            }else {
                objResp = new HttpResponse();
                objResp.setHeader('Content-Type', 'application/json');
                objResp.setBody('{"example":"test"}');
                objResp.setStatusCode(200);
                objResp.setStatus('Created');
            }
            
        Customer_Study__c updateCustStudy = [Select Id, Navica_Status__c from Customer_Study__c where id =: cs.id]; 
                if (objResp.getStatus() == 'Created' ) {
                    updateCustomerStudy(cs.id, objResp.getStatus());
                    postToChatter(cs.id, 'Integration Status : ' + objResp.getStatus());
                } else {
                    string jsonS = objResp.getBody();
                    Map<String,Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonS);
                    if (updateCustStudy.Navica_Status__c != 'Created') { 
                        updateCustomerStudy(cs.id, 'Integration Error');
                    } 
                    postToChatter(cs.id, 'Integration Error : ' + objResp.getStatus() + ' ' + objResp.getBody());
                }
                
                system.debug('jsonresponse'+objResp.getBody());
                }
                    
        catch(Exception pObjExc){
            system.debug('### pObjExc.message: '+pObjExc.getMessage());
            system.debug('### pObjExc.stack: '+pObjExc.getStackTraceString());
            notifySysAdmins(pObjExc,genCS.getAsString());
        }
    }
    // Error handling to notify system admin
    @TestVisible
    private static void notifySysAdmins(Exception pObjExc,String pStrReqBody){
        String strMailBody;
        List<String> listToAddresses = new List<String>();
        Messaging.SingleEmailMessage objMail = new Messaging.SingleEmailMessage();
        
        objMail.setSubject('Customer Study Callout Exception');
        strMailBody = 'Hello,<br/><br/>An exception occurred while making callout to the endpoint: '+system.Label.Customer_Study_Navica_EndPoint+'<br/>';
        strMailBody += 'Exception Message: '+pObjExc.getMessage()+'<br/>';
        strMailBody += 'Exception Stack Trace: '+pObjExc.getStackTraceString()+'<br/><br/>';
        strMailBody += 'Below is the request body:<br/>'+pStrReqBody;
        objMail.setHtmlBody(strMailBody);
        for(User objSysAdminUser : [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = True]){
            listToAddresses.add(objSysAdminUser.Id);
        }
        objMail.setToAddresses(listToAddresses);
        Messaging.sendEmail(new Messaging.Email[] { objMail } , false);
    }
    // Method to update Json Response on customer Study object
    public static void updateCustomerStudy(id csid, string message) {
        Customer_Study__c updateCustStudy = [Select Id, Navica_Status__c from Customer_Study__c where id =: csid]; 
        updateCustStudy.Navica_Status__c  = message;
        CustomerStudyCallout.isFirstTime = false;
        update updateCustStudy;
    }
    // Method to create Chatter post from Json response
    public static void postToChatter(id csid, string message) {
        FeedItem post = new FeedItem();
        post.ParentId = csid;
        post.Body = message;
        insert post;    
    }
}