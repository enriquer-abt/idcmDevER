/*
* Class Name: CreateComplaintController
* Description: CreateComplaintController is used to pass URL parameters to create a new Complaint from 
Contact detail page.
* Created By: Mayur Jaiswal
* Created Date: Jul 18, 2019
*/
public class CreateComplaintControllerNew {
     public static String prdLot { get; set;}
     public static String prdname { get; set;}
     public static Date dtOfAware { get; set;}
     public static Date dtefOcc { get; set;}
     public static String evtDesc { get; set;}
     public static String usrName { get; set;}
     public static String usrEmail { get; set;}
     public static String usrPhone { get; set;}
     public static String usrCompany { get; set;}
    public static String cmpCompany { get; set;}
    public static String contName { get; set;}
    public static String contEmail { get; set;}
    public static String contPhone { get; set;}
    public static String countryOfOccurance { get; set;}
  
    public CreateComplaintControllerNew(){}
    
    @AuraEnabled
    public static String getContactInfo(String contactId){
        ComplaintParameterWrapper comWrapper = new ComplaintParameterWrapper();
        if(contactId != null){
            Contact tempContact = [Select Id,FirstName, LastName, Email, Phone, Account.Name 
                                   from Contact where Id =: contactId limit 1];
            User tempUser = [Select Id,FirstName, LastName, CompanyName, Email, Phone, Country 
                             from User where Id =: UserInfo.getUserId() limit 1];
            List<TS_Country__mdt> countryLst = [Select Country__c,Region__c, Country_Email__c from TS_Country__mdt];
            system.debug(countryLst);
             system.debug(countryLst.size());
            if(!countryLst.isEmpty()){
                for(TS_Country__mdt c:countryLst){
                    comWrapper.countryLst.add(c.Country__c);
                    system.debug('@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@ '+ c.Country__c + c.Country_Email__c);
                    comWrapper.cMap.put(c.Country__c, c.Country_Email__c);
                }
            }   
          
             
            if(tempContact.FirstName != null){
                comWrapper.conFirstName = tempContact.FirstName;
            }
            if(tempContact.LastName != null){
                comWrapper.conLastName = tempContact.LastName;
            }
            if(tempContact.Email != null){
                comWrapper.conEmail = tempContact.Email;
            }
            if(tempContact.Phone != null){
                comWrapper.conPhone = tempContact.Phone;
            }
            if(tempContact.Account.Name != null){
                comWrapper.conAccountName = tempContact.Account.Name;
            }
            if(tempUser.FirstName != null){
                comWrapper.userFirstName = tempUser.FirstName;
            }
            if(tempUser.LastName != null){
                comWrapper.userLastName = tempUser.LastName;
            }
            if(tempUser.Email != null){
                comWrapper.userEmail = tempUser.Email;
            }
            if(tempUser.Phone != null){
                comWrapper.userPhone = tempUser.Phone;
            }
            if(tempUser.CompanyName != null){
                comWrapper.userCompanyName = tempUser.CompanyName;
            }
            if(tempUser.Country != null){
                comWrapper.userCountry = tempUser.Country;
            }
            comWrapper.url = Label.Complaint_Link;
            
            return System.JSON.serialize(comWrapper);
        }
        else{
            return Label.Error;
        }
    }
    
        
    
    
    @AuraEnabled
    public static String submit(string email, Id contactId, string productLot, String productName, Date dateOfAware,Date dateOfOcc,
                                String eventDesc, String userName, String userPhone, String userCompany, String userEmail, String conAccountName, String conName, 
                                String conEmail, String conPhone, 
                                String pId,  String cntryOfOccurance) {
        
                       
        String templateName = System.Label.Complaint_Form_Email_Template;
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.setTargetObjectId(contactId); 
        message.setSenderDisplayName('Complaint Details'); 
        message.setReplyTo('no-reply@company.com');
        message.setUseSignature(false); 
        message.setBccSender(false); 
        message.setSaveAsActivity(false); 
		message.setTreatTargetObjectAsRecipient(false);
        EmailTemplate emailTemplate = [Select Id,Subject,Description,DeveloperName,Body from EmailTemplate where name =: templateName];
        message.setTemplateID(emailTemplate.Id);
        prdLot = productLot != null ? productLot : '';
        prdName = productName != null ? productName : '';
        dtOfAware = dateOfAware ;
        dtefOcc = dateOfOcc;
        evtDesc = eventDesc != null ? eventDesc : '';
        usrName = userName != null ? userName : '';
        usrPhone = userPhone != null ? userPhone : '';
        usrCompany = userCompany != null ? userCompany : '';
        usrEmail = userEmail != null ? userEmail : '';
        cmpCompany = conAccountName != null ? conAccountName : '';
        contName = conName != null ? conName : '';
        contEmail = conEmail != null ? conEmail : '';
        contPhone = conPhone != null ? conPhone : '';
        countryOfOccurance = cntryOfOccurance != null ? cntryOfOccurance : '';
		             
       message.setToAddresses(new String[] {email});
       Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
           boolean successFlag = false;
            String response; 
			  Task t = new Task();
               Attachment att = new Attachment();
               system.debug(' Task to be updated ' + pId );
              try{ 
               t.Id = pId;
               t.Subject = System.Label.Helix_Task_Subject;
               t.ActivityDate = system.today();
               t.Status = 'Completed';
               t.Priority ='Normal';
               
               String str = '';
               if( productName != null && productName != ''){
                  str = 'Product Name(s)/Reference Number(s) : ' + productName + '\n' ;
               } 
               if( productLot != null && productLot != ''){
                  str = str + ' Product Lot/Serial Number(s) : ' + productLot;
               } 
               t.Description = str;
               List<Contact> accID = [SELECT AccountId FROM Contact WHERE ID = :contactId LIMIT 1 ];
               t.WhatId = accId != null ? accId[0].AccountId :  null;
               system.debug('Contact Id : ' + t.WhoId + ' Account Id : ' + t.WhatId);    
              
               update t; 
               
               List<Attachment> attachments = [select Name, Body from Attachment where ParentId =: t.Id]; 
                  
                  if(null != attachments && attachments.size() > 0){
    				  att = attachments[0];
   				      if(att.body.size() > 0 ){
                       		System.debug('came into attachment...........');
                       		Messaging.EmailFileAttachment attachmentFile = new Messaging.EmailFileAttachment();
                       		attachmentFile.setFileName(att.Name);
                       		attachmentFile.setBody(att.Body);
                       		messages[0].setFileAttachments(new Messaging.EmailFileAttachment[]{attachmentFile});   
                	}
                 }
             
               successFlag = true;
			
               
           } catch (Exception e)  {
                  successFlag = false;
                  System.debug('Exception occured updating task and retrieving the attachment' + e.getMessage());                                        
              }
              finally 
              {
                  if(successFlag) {                 
                          Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                          if (results[0].success) 
                          { 
                            response = 'The email was sent successfully';  
                            System.debug('The email was sent successfully...........................');
                            //Once the email is sent successfully delete the attachment in task  
                            if(null != att && (att.Id != null || att.Id == '')) {
                                  boolean flagAtt = deleteAttachment(att.Id);
                                  if(flagAtt == true) {
                                     System.debug('The attachment is deleted successfully : ' + att.Id);
                                  }
                            }
                          } else   {
                              if(t != null & t.Id != null) {
                                  System.debug('Deleting task since there is failure on email send');
                                  delete t; //delete the task created since there is an errro sending email. 
                          	  }
                            response = 'The email failed to send';  
                            System.debug('The email failed to send: ' +  results[0].errors[0].message);
                        }
                  } else {
                       response = 'The email failed to send';  
                       System.debug('The email failed to send: successFlag : '  + successFlag);
                  } 
                  successFlag = false;
              }
        		return response; 
        }
    
    public static Boolean deleteAttachment(String Id) {
        Attachment a = new Attachment();
        a.Id = [SELECT Id from Attachment where Id =: Id].Id;
        try {
            delete a;
            return true;
        } catch(Exception e) {
            System.debug('Exception while deleting attchemnt  : ' + e.getMessage());
            return false;
        }
        
    }
 
    }