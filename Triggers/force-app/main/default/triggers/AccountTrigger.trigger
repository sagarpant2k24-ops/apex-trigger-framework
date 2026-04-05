trigger AccountTrigger on Account (before delete, after update) {
    AccountTriggerHandler handler = new AccountTriggerHandler();
    if(Trigger.isBefore && Trigger.isDelete) {
        handler.handleBeforeDelete(Trigger.oldMap);
    }

    if(Trigger.isAfter && Trigger.isUpdate) {
        handler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
}