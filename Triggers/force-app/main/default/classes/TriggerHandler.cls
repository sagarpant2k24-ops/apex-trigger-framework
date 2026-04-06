public abstract class TriggerHandler {
    
    protected virtual Boolean isRunning() {
        return false;
    }
    
    protected virtual void setRunning(Boolean value) {}
    
    public void run() {
        if(isRunning()) return;
        
        try {
            setRunning(true);
            
            if(Trigger.isBefore && Trigger.isInsert)   handleBeforeInsert(Trigger.new);
            if(Trigger.isBefore && Trigger.isUpdate)   handleBeforeUpdate(Trigger.new, Trigger.oldMap);
            if(Trigger.isBefore && Trigger.isDelete)   handleBeforeDelete(Trigger.oldMap);
            if(Trigger.isAfter && Trigger.isInsert)    handleAfterInsert(Trigger.new);
            if(Trigger.isAfter && Trigger.isUpdate)    handleAfterUpdate(Trigger.new, Trigger.oldMap);
            if(Trigger.isAfter && Trigger.isDelete)    handleAfterDelete(Trigger.oldMap);
            if(Trigger.isAfter && Trigger.isUndelete)  handleAfterUndelete(Trigger.new);
            
        } finally {
            setRunning(false);
        }
    }

    protected virtual void handleBeforeInsert(List<SObject> newList) {}
    protected virtual void handleBeforeUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {}
    protected virtual void handleBeforeDelete(Map<Id, SObject> oldMap) {}
    protected virtual void handleAfterInsert(List<SObject> newList) {}
    protected virtual void handleAfterUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {}
    protected virtual void handleAfterDelete(Map<Id, SObject> oldMap) {}
    protected virtual void handleAfterUndelete(List<SObject> newList) {}
}