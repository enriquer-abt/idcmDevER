trigger AttachmentSaver on Attachment (after delete, after update) {
    // Get the current user's profile name
    String profile_id = UserInfo.getProfileId();
    
    // Get default custom settings
    Hierarchy_Setting__c default_cs = Hierarchy_Setting__c.getOrgDefaults();
    Hierarchy_Setting__c profile_cs = Hierarchy_Setting__c.getInstance(profile_id);
    
    // Set flags
    Boolean delete_att = false;
    if(profile_cs !=null){
        delete_att = profile_cs.Able_Delete_Attachments__c;
    }else{
        delete_att = default_cs.Able_Delete_Attachments__c;
    }
    system.debug('ER- Able Delete Attachments: '+delete_att);
    
    // Main Logic
    if (!delete_att){ 
        if(trigger.isDelete){   
            for (Attachment a : Trigger.old) {
                a.addError('You are not authorized to delete attachments. Please contact your System Administrator.');
                System.debug('ER-- on Delete');             
            }
        }
        if(trigger.isUpdate){
            for(Attachment a: trigger.new){
                if(a.Name != trigger.oldMap.get(a.id).Name || a.IsPrivate != trigger.oldMap.get(a.id).IsPrivate){
                    a.addError('You are not authorized to edit attachments. Please contact your System Administrator.');
                    System.debug('ER-- on update');             
                }
            }
        }       
            
    }
}