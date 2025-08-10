/**
 * @description Trigger handler for Product2 object to monitor stock levels
 * @author RePlastix Innovations
 * @version 1.0
 * @created 2024-01-01
 */
trigger InventoryTrigger on Product2 (before insert, before update, after insert, after update) {
    
    // Handle different trigger events
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            InventoryTriggerHandler.handleBeforeInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            InventoryTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    } else if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            InventoryTriggerHandler.handleAfterInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            InventoryTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
