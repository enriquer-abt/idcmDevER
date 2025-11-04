global class Email_Alert_Handler implements Messaging.InboundEmailHandler {
    //class to associated an email alert to a record as a task

    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope){
        return doWork(email, envelope);
    }
    
    private Messaging.InboundEmailResult doWork(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope){
        // declare the result variable
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        // declare a string variable to catch our custom debugging messages
        String myErr;
        try{
            //parse the body
            String ref_id;
            String txt_body;
            String description;
            
            txt_body=email.plainTextBody;
            ref_id=txt_body.substring(txt_body.indexof('[ref:')+5,txt_body.indexof(':ref]'));
            system.debug('ER- ref_id:'+ref_id);
            
            //build task description
            description='From: '+email.fromAddress+'\n';
            
            if(email.toAddresses.size()>0){
                description+='To: ';
                for(string e:email.toAddresses){
                    description+=e+', ';
                }
                description+='\n';
            }
            if(email.ccAddresses !=null){
                if(email.ccAddresses.size()>0){
                    description+='cc: ';
                    for(string e:email.ccAddresses){
                        description+=e+', ';
                    }
                    description+='\n';
                }
            }   
            description+='\n'+email.plainTextBody;
            system.debug('ER- description: '+description);
            // create new task 
            Date today = date.today();
            Task new_task = new Task();
            new_task.Priority = 'Normal';
            new_task.Status = 'Completed';
            new_task.Subject = 'Email Alert: '+email.subject;
            new_task.IsReminderSet = false;
            new_task.WhatId = ref_id;
            new_task.Description=description;
            new_task.Type='';

            // insert task
            insert new_task;
            // create a new attachment
            //  attachment may be text or binary
            List<Attachment> attachments = new List<Attachment>();
            if (email.binaryAttachments != null){
                for (Messaging.InboundEmail.BinaryAttachment emailAttachment:email.binaryAttachments){
                    Attachment attachment = new Attachment();
                    attachment.parentId = new_task.id;
                    attachment.body = emailAttachment.body;
                    attachment.name = emailAttachment.fileName; 
                    attachments.add(attachment);
                }
            }
            if (email.textAttachments != null){
                for (Messaging.InboundEmail.TextAttachment emailAttachment:email.textAttachments){
                    Attachment attachment = new Attachment();
                    attachment.parentId = new_task.id;
                    attachment.body = blob.valueOf(emailAttachment.body);
                    attachment.name = emailAttachment.fileName; 
                    attachments.add(attachment);
                }
            }
            // insert the attachments
            if (attachments.size() > 0){
                try{
                    insert attachments;
                } catch (DMLException e){
                    system.debug('ER- e:'+e);   
                }    
            }            
        }catch(Exception e){
            system.debug('ER- ERROR: '+e);      
//            String trace = e.getTypeName() + '\n' + e.getCause() + '\n' + e.getMessage() + '\n\nmyErr=' + myErr;
//            String message = e.getTypeName() + '\n' + e.getCause() + '\n' + e.getMessage() + '\n\nmyErr=' + myErr;
       
        }
        return result;        
    }
}