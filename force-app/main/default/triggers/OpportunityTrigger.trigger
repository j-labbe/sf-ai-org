/**
 * Trigger for Opportunity object to handle donation aggregations
 */
trigger OpportunityTrigger on Opportunity (after insert, after update, after delete, after undelete) {
    OpportunityTriggerHandler handler = new OpportunityTriggerHandler();

    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            handler.afterInsert(Trigger.new);
        }
        else if (Trigger.isUpdate) {
            handler.afterUpdate(Trigger.new, Trigger.oldMap);
        }
        else if (Trigger.isDelete) {
            handler.afterDelete(Trigger.old);
        }
        else if (Trigger.isUndelete) {
            handler.afterUndelete(Trigger.new);
        }
    }
}
