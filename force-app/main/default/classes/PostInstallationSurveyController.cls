/*
* Class Name: PostInstallationSurveyController
* Description: PostInstallationSurveyController class is linked with PostInstallationSurvey Lightning Component.
				This class sends the email to Primary contact of Field Support Request.
* Created By: Sumanta Das, Deloitte
*/
public class PostInstallationSurveyController {
    /* Description: This method is called from lightning component to send the survey email.
     * Parameters: ID
     * Return Type: retResponseWrapper
     */
    @AuraEnabled
    public static retResponseWrapper sendPostInstallationSurvey(String fsrID){
        
        boolean bolResponse;
        EmailTemplate emailTemp = new EmailTemplate(); 
        //get the Field Support Request with recordTypeId
        Field_Support_Request__c fsrRec = [SELECT id,name,Primary_Contact_Email__c,Primary_Account_Contact__c, RecordTypeId From Field_Support_Request__c Where Id =: fsrID];
        //get the Recordtype Ids from schema
        ID cmSupport = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('CM_Support_Request').getRecordTypeId();
        ID idSupport = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('ID_Support_Request').getRecordTypeId();
        String fsrType = '';
        
        //based on record type get the email template
        if(cmSupport == fsrRec.RecordTypeId){
            fsrType = 'Post Installation Survey - CM';
        }
        if(idSupport == fsrRec.RecordTypeId){
            fsrType = 'Post Installation Survey - ID';
        }
        emailTemp = [SELECT Id,Name,Subject FROM EmailTemplate WHERE Name =: fsrType];
        /*try{
            String primaryContactEmail = fsrRec.Primary_Contact_Email__c;
            primaryContactEmail.toLowerCase();
        }catch (Exception e){
            System.debug('Exception ocurred');
            throw new AuraHandledException('Primary Contact Email is not available.');
        }*/
        
        if(fsrRec.Primary_Contact_Email__c == null){
            return new retResponseWrapper (false,'Primary Contact Email is not available.');
        }
        
        bolResponse = sendEmail(emailTemp,fsrRec); // call the sendEmail class to send the email
        if(bolResponse){
            return new retResponseWrapper (true,'Success! ');
        } else{
            return new retResponseWrapper (false,'Failure! System error occured.');
        }
    }
    
    /* Description: This method is called to send the email to primary contact.
     * Parameters: EmailTemplate, Field_Support_Request__c
     * Return Type: boolean
     */
    public static boolean sendEmail(EmailTemplate emailTemp, Field_Support_Request__c fsrRec){
        
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        List<String> sendTo = new List<String>();
        sendTo.add(fsrRec.Primary_Contact_Email__c);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(sendTo);
        mail.setTemplateId(emailTemp.Id);
        mail.setTargetObjectId(fsrRec.Primary_Account_Contact__c);
        mail.saveAsActivity=true;
        mail.setWhatId(fsrRec.Id);
        mails.add(mail);
        
        
        if(mails.size() > 0){
            try{
                Messaging.sendEmail(mails);
                return true;
            } catch(Exception e){
                return false;
            }
        }
        return false;
    }
    
    
    /* Description: This is a wrapper class used the set the values returned to lightning component.*/
    public class retResponseWrapper {
        
        @AuraEnabled public boolean isSuccess;
        @AuraEnabled public string errMessage;
        
        public retResponseWrapper(boolean isSuccess, string errMessage){
            this.isSuccess = isSuccess;
            this.errMessage = errMessage;
        }
        
    }
}