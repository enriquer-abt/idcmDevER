global class FieldSupportRequestCallout {
    public static Boolean isFirstTime = true;
    @future (callout=true)
    public static void frIntegrationupdate(id frid) {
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
            String fieldsList = system.Label.Navica_Outbound_SOQL;
            fieldsList = fieldsList.normalizeSpace().removeEnd(',');
            queryString = 'SELECT '+fieldsList+' FROM Field_Support_Request__c WHERE id = :frid';
            system.debug('### queryString: '+queryString);
            Field_Support_Request__c fr = Database.query(queryString);
            system.debug('fieldsupportrequest'+fr);
            String[] strs = new String[]{};
      for(String str :  fr.Connect_Access__c.split(';')){
          strs.add(str);
         }
            
            //Constructing Json matching to the endpoint
               genCS.writeStartObject();
                genCS.writeFieldName('organization');
                genCS.writeStartObject();
               if(fr.Account__r.Name==null){
                 genCS.writeStringField('name', '');
               }else{
                genCS.writeStringField('name', fr.Account__r.Name);
               }
                if(fr.Account__r.BillingStreet==null){
                genCS.writeStringField('address', '');
                    }else{
                genCS.writeStringField('address', fr.Account__r.BillingStreet);
                    }
                if(fr.Account__r.BillingCity==null){
                 genCS.writeStringField('city', '');
                   }else {
                 genCS.writeStringField('city',fr.Account__r.BillingCity);
                 }
                if(fr.Account__r.BillingState==null){
                 genCS.writeStringField('state', '');
                  }else {
                 genCS.writeStringField('state',fr.Account__r.BillingState);
                 }
                 if(fr.Account__r.BillingPostalCode==null){
                 genCS.writeStringField('zipcode', '');
                  }else {
                 genCS.writeStringField('zipcode',fr.Account__r.BillingPostalCode);
                 }
                 if(fr.Account__r.WebSite==null){
                 genCS.writeStringField('website', '');
                  } else {
                 genCS.writeStringField('website',fr.Account__r.WebSite);
                 }
                  if(fr.Account__r.Account_Type__c==null){
                   genCS.writeStringField('type', '');
                  } else {
                 genCS.writeStringField('type', fr.Account__r.Account_Type__c);
                  }
                  if(strs == null) {
                 genCS.writeObjectField('permissions', '');
                  }else {
                  genCS.writeObjectField('permissions', strs);
                }
                genCS.writeEndObject();
                genCS.writeFieldName('user');
                genCS.writeStartObject();
                 if(fr.Primary_Account_Contact__r.FirstName==null){
                 genCS.writeStringField('firstName', '');
                 }else{
                genCS.writeStringField('firstName', fr.Primary_Account_Contact__r.FirstName);
                 }
                 if(fr.Primary_Account_Contact__r.LastName==null){
                  genCS.writeStringField('lastName', '');
                 }else{
                genCS.writeStringField('lastName', fr.Primary_Account_Contact__r.LastName);
                 }
                  if(fr.Primary_Account_Contact__r.Email==null){
                  genCS.writeStringField('email', '');
                 }else{
                 genCS.writeStringField('email', fr.Primary_Account_Contact__r.Email);
                   }
                  if(fr.Primary_Account_Contact__r.Phone==null){
                  genCS.writeStringField('phone', '');
                  }else{
                 genCS.writeStringField('phone', fr.Primary_Account_Contact__r.Phone);
                     }
                if(fr.Initial_User_Reference_ID__c==null) {
                genCS.writeStringField('referenceId', '');
                 }else{
                  genCS.writeStringField('referenceId', fr.Initial_User_Reference_ID__c);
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
            String endpoint = system.Label.Navica_EndPoint;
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
            
        Field_Support_Request__c updatefsr = [Select Id, Navica_Status__c from Field_Support_Request__c where id =:fr.id]; 
                if (objResp.getStatus() == 'Created' ) {
                    updatefsr(fr.id, objResp.getStatus());
                    postToChatter(fr.id, 'Integration Status : ' + objResp.getStatus());
                } else {
                    string jsonS = objResp.getBody();
                    Map<String,Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonS);
                    if (updatefsr.Navica_Status__c != 'Created') { 
                        updatefsr(fr.id, 'Integration Error');
                    } 
                    postToChatter(fr.id, 'Integration Error : ' + objResp.getStatus() + ' ' + objResp.getBody());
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
    public static void updatefsr(id frid, string message) {
        Field_Support_Request__c updatefsr = [Select Id, Navica_Status__c from Field_Support_Request__c where id =:frid]; 
        updatefsr.Navica_Status__c  = message;
        FieldSupportRequestCallout.isFirstTime = false;
        update updatefsr;
    }
    // Method to create Chatter post from Json response
    public static void postToChatter(id frid, string message) {
        FeedItem post = new FeedItem();
        post.ParentId = frid;
        post.Body = message;
        insert post;    
    }
}