public with sharing class AccountTriggerHandler {
   
    public void handleBeforeDelete(Map<Id, Account> accountMap) {
         /* Requirement: Prevent deletion of accounts that have closed won opportunities. */
        AccountService.validateNoDeletionWithClosedWon(accountMap);
    }

    public void handleAfterUpdate(List<Account> accountList, Map<Id,Account> accountMap) {
        /* Requirement: When an account is deactivated, automatically Close Lost all the Opportunities */
        AccountService.closeLostOpportunitiesForDeactivatedAccounts(accountList, accountMap);

}