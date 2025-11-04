/**
 * Apex implementation of "Opportunity Product - Dynamic Schedules" Flow
 * Handles dynamic scheduling for Opportunity Product line items
 * Based on ARID-9535, 10039, 10103, 10161, 10263
 */
trigger OpportunityProductDynamicScheduleTrigger on OpportunityLineItem (after insert, after update) {
    // Trigger bypass using custom setting
    TriggerCustomSetting__c cs = TriggerCustomSetting__c.getInstance();

    if (!cs.Disable_All_Triggers__c && !cs.Disable_Opportunity_Product_Trigger__c) {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();

         if (Trigger.isBefore) {
            if (Trigger.isUpdate) {
                System.debug('OpportunityProductDynamicScheduleTrigger: Before Update');
                handler.handleBeforeSave(Trigger.new, Trigger.oldMap);
            }
        }
        if (Trigger.isAfter) {
            if (Trigger.isInsert || Trigger.isUpdate) {
                handler.handleAfterSave(Trigger.new, Trigger.oldMap);
            }
        }
    }
}