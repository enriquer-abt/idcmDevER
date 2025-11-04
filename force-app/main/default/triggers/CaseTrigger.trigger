/*
* Trriger name       : CaseTrigger
* Description       : Trigger for Case
* Created By        : Deloitte Team 
* Created Date      : Sep 13rth, 2019
* History Version   : Created
*/
trigger CaseTrigger on Case (before insert, after insert) {

    CaseTriggerHandler caseHandler = new CaseTriggerHandler();
    if (trigger.isBefore && trigger.isInsert){
        caseHandler.handleInsert(trigger.new);
    }
    if (trigger.isAfter && trigger.isInsert){
        caseHandler.handleInsert(trigger.new);
    }
   

}