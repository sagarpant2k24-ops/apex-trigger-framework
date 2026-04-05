public with sharing class AccountTriggerHandler {
   
    public void handleBeforeDelete(Map<Id, Account> accountMap) {
         /* Requirement: Prevent deletion of accounts that have closed won opportunities. */
        List<Account> accountWithClosedOpportunities = [SELECT Id, (SELECT Id, StageName FROM Opportunities WHERE StageName = 'Closed Won') FROM Account WHERE Id IN :accountMap.keySet()];
        for(Account acc : accountWithClosedOpportunities) {
            if(!acc.Opportunities.isEmpty()) {
                acc.addError('Cannot delete account with closed won opportunities.');
            }
        }
    }

    public void handleAfterUpdate(List<Account> accountList, Map<Id,Account> accountMap) {
        /* Requirement: When an account is deactivated, automatically Close Lost all the Opportunities */
        List<Id> accountIdList = new List<Id>();
        for(Account newAccount : accountList) {
            Account oldAccount = accountMap.get(newAccount.Id);
            if(oldAccount.Active__c == true && newAccount.Active__c == false) {
                accountIdList.add(newAccount.Id);
            }
        }
        if(!accountIdList.isEmpty()) {
            List<Opportunity> opportunityList = [SELECT Id, StageName, AccountId FROM Opportunity WHERE AccountId IN :accountIdList AND StageName NOT IN ('Closed Won', 'Closed Lost')];
            for(Opportunity currentOpp : opportunityList) {
                currentOpp.StageName = 'Closed Lost';
            }
            update opportunityList;
        }
    }

}