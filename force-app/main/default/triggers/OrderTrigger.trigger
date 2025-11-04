/*
* Trigger Name        : OrderTrigger
* Description       : Trigger for Order object
* Created By        : Deloitte Team
* Created Date      : Oct 09, 2019
* History Version   : Created
*/
trigger OrderTrigger on Order (before insert) {

     if(Trigger.isInsert & Trigger.isBefore){
            OrderTriggerHandler.defaultPriceBook(Trigger.new);
        }
}