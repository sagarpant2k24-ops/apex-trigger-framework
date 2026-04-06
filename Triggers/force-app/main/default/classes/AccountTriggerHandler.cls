public with sharing class AccountTriggerHandler extends TriggerHandler {
    
    private static Boolean running = false;
    
    override protected Boolean isRunning() {
        return running;
    }
    
    override protected void setRunning(Boolean value) {
        running = value;
    }

    override protected void handleBeforeDelete(Map<Id, SObject> oldMap) {
        /* Requirement: Prevent deletion of accounts that have closed won opportunities. */
        AccountService.validateNoDeletionWithClosedWon((Map<Id, Account>) oldMap);
    }

    override protected void handleAfterUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {
        /* Requirement: When an account is deactivated, automatically Close Lost all the Opportunities */
        AccountService.closeLostOpportunitiesForDeactivatedAccounts(
            (List<Account>) newList,
            (Map<Id, Account>) oldMap
        );
    }
}