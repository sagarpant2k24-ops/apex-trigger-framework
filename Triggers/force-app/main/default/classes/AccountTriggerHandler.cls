public with sharing class AccountTriggerHandler {
   
    public void handleBeforeDelete(Map<Id, Account> accountMap) {
        /* Requirement: Prevent deletion of accounts that have closed won opportunities. */
        if(TriggerHelper.isAccountTriggerRunning) return;
        try {
            TriggerHelper.isAccountTriggerRunning = true;
            AccountService.validateNoDeletionWithClosedWon(accountMap);
        } finally {
            TriggerHelper.isAccountTriggerRunning = false;
        }
    }

    public void handleAfterUpdate(List<Account> accountList, Map<Id,Account> accountMap) {
        /* Requirement: When an account is deactivated, automatically Close Lost all the Opportunities */
        if(TriggerHelper.isAccountTriggerRunning) return;
        try {
            TriggerHelper.isAccountTriggerRunning = true;
            AccountService.closeLostOpportunitiesForDeactivatedAccounts(accountList, accountMap);
        } finally {
            TriggerHelper.isAccountTriggerRunning = false;
        }
    }
}