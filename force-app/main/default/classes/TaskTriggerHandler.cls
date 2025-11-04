/*
* Class Name        : TaskTriggerHandler
* Description       : Handler Class for TaskTrigger.
* Created By        : Mayur 
* Created Date      : Jun 28, 2019
* History Version   : Created
*/
public With Sharing class TaskTriggerHandler extends TriggerHandler {
	
    /*******************************************************************************************************
    * @description : All before Insert methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void beforeInsert(){
        validateNewTask(trigger.new);
    }
    
    /*******************************************************************************************************
    * @description : All before Delete methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void beforeDelete(){
        validateDeleteTask(trigger.old);
    }
    
    /*******************************************************************************************************
    * @description : Method for validating Post call
    * @param       : List<Task>
    * @return      : void
    */
    public void validateNewTask(List<Task> taskList){
        Map<Id,Task> accountMap = new Map<Id,Task>();
        Map<Id,Task> oppMap = new Map<Id,Task>();
        Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Post_Call').getRecordTypeId();
        Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Pre_Call').getRecordTypeId();
        String account_prefix = Schema.SObjectType.Account.getKeyPrefix();
        String opp_prefix = Schema.SObjectType.Opportunity.getKeyPrefix();
        for(Task newTask : taskList){
            if(newTask.WhatId != null && newTask.RecordTypeId == taskRTId){
                String whatId = String.valueOf(newTask.WhatId);
                if(whatId.startsWith(account_prefix)){
                    accountMap.put(newTask.WhatId,newTask);
                }
                else if(whatId.startsWith(opp_prefix)){
                    oppMap.put(newTask.WhatId,newTask);
                }
            }
        }
        if(!accountMap.keySet().isEmpty()){
            List<Event> accEventList = [Select Id,WhatId from Event 
                                        where WhatId =: accountMap.keySet() and RecordTypeId =: eventRTId limit 10000];
            if(!accEventList.isEmpty()){
                Map<Id,Event> accEventMap = new Map<Id,Event>();
                for(Event temp : accEventList){
                    accEventMap.put(temp.WhatId,temp);
                }
                for(Id accId : accountMap.keySet()){
                    if(!(accEventMap.containsKey(accId))){
                        Task invalidTask = accountMap.get(accId);
                        invalidTask.addError(Label.Invalid_Post_Call_Task);
                    }
                }
            }
            else{
                for(Task invalidTask : accountMap.values()){
                    invalidTask.addError(Label.Invalid_Post_Call_Task);
                }
            }
        }
        if(!oppMap.keySet().isEmpty()){
            List<Event> oppEventList = [Select Id,WhatId from Event 
                                        where WhatId =: oppMap.keySet() and RecordTypeId =: eventRTId limit 10000];
            if(!oppEventList.isEmpty()){
                Map<Id,Event> oppEventMap = new Map<Id,Event>();
                for(Event temp : oppEventList){
                    oppEventMap.put(temp.WhatId,temp);
                }
                for(Id accId : oppMap.keySet()){
                    if(!(oppEventMap.containsKey(accId))){
                        Task invalidTask = oppMap.get(accId);
                        invalidTask.addError(Label.Invalid_Post_Call_Task);
                    }
                }
            }
            else{
                for(Task invalidTask : oppMap.values()){
                    invalidTask.addError(Label.Invalid_Post_Call_Task);
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Method for validating task delete operation
    * @param       : List<Task>
    * @return      : void
    */
    public void validateDeleteTask(List<Task> taskList){
        Set<Id> assigneeList = new Set<Id>();
        Map<Id,User> userMap;
        Id eurTaskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('EUR_Task').getRecordTypeId();
        Map<Id,Task> deletedUserMap = new Map<Id,Task>();
        for(Task tsk : taskList){
            if(tsk.RecordTypeId == eurTaskRTId){
                deletedUserMap.put(tsk.LastModifiedById,tsk);
            }
        }
        if(!deletedUserMap.isEmpty()){
            List<PermissionSetAssignment> permissionList;
            userMap = new Map<Id,User>([Select Id,Profile.Name from User where id in : deletedUserMap.keySet()]);
            try{
                permissionList = [Select Id,AssigneeId from PermissionSetAssignment where 
                                     PermissionSet.Name  = 'EUR_Delete_Task_Event'];
                for(PermissionSetAssignment assignMent : permissionList){
                    assigneeList.add(assignMent.AssigneeId);
                }
            }catch(Exception e){
                System.debug('++++++++++++Assign Permission Set');
            }
            
        }
        for(Task tsk : deletedUserMap.values()){
            String userProfile = userMap.get(tsk.LastModifiedById).Profile.Name;
            if(!assigneeList.contains(tsk.LastModifiedById) && !userProfile.contains(Label.Admin_Profile)){
                tsk.addError(Label.Cant_Delete_Task_Event);
            }
        }
    }
}