public inherited sharing class OpportunityService {

    public static void populateRegionOnOpportunity(List<Opportunity> opportunityList) {
        Set<Id> accountIds = new Set<Id>();
            
        for(Opportunity opp : opportunityList) {
            if(opp.AccountId != null) {
                accountIds.add(opp.AccountId);
            }
        }
            
        if(!accountIds.isEmpty()) {
                Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, Region__c FROM Account WHERE Id in :accountIds]);
                for(Opportunity opp : opportunityList) {
                    if(accountMap.containsKey(opp.AccountId)) {
                        opp.Region__c = accountMap.get(opp.AccountId).Region__c;
                    }
                }
        }
    }

    public static void stampUserRoleOnOpportunity(List<Opportunity> opportunityList) {
        Id roleId = UserInfo.getUserRoleId();
        if (roleId != null) {
            UserRole role = [SELECT Name FROM UserRole WHERE Id = :roleId LIMIT 1];
            for(Opportunity currentOpportunity : opportunityList) {
                currentOpportunity.LastModifiedByRole__c = role.Name;
            }
        } 
    }

    public static void recalculatePipelineAmount(List<Opportunity> opportunityList) {
        Set<Id> accountIds = new Set<Id>();
        
        for(Opportunity opp : opportunityList) {
            if(opp.AccountId != null) {
                accountIds.add(opp.AccountId);
            }
        }
        
        if(!accountIds.isEmpty()) {
            List<Account> accountsToUpdate = new List<Account>();
            Map<Id, Account> accountMap = new Map<Id, Account>(
                [SELECT Id, TotalPipelineAmount__c, (SELECT Amount FROM Opportunities) 
                FROM Account WHERE Id IN :accountIds]
            );
            
            for(Account acc : accountMap.values()) {
                Decimal totalAmount = 0;
                for(Opportunity opp : acc.Opportunities) {
                    totalAmount += (opp.Amount != null ? opp.Amount : 0);
                }
                acc.TotalPipelineAmount__c = totalAmount;
                accountsToUpdate.add(acc);
            }
            update accountsToUpdate;
        }
    }

    public static void notifyOwnerOnClosedWon(List<Opportunity> opportunityList, Map<Id, Opportunity> oldOpportunityMap) {
        List<Id> closedWonOpportunityIds = new List<Id>();
        
        for(Opportunity currentOpportunity : opportunityList) {
            Opportunity oldOpportunity = oldOpportunityMap.get(currentOpportunity.Id);
            if(oldOpportunity.StageName != 'Closed Won' && currentOpportunity.StageName == 'Closed Won' && currentOpportunity.Amount > 100000) {
                closedWonOpportunityIds.add(currentOpportunity.Id);
            }
        }

        if(!closedWonOpportunityIds.isEmpty()) {
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            for(Opportunity opp : [SELECT Id, Account.Owner.Email FROM Opportunity WHERE Id IN :closedWonOpportunityIds AND Account.Owner.Email != null]) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[]{ opp.Account.Owner.Email });
                email.setSubject('Opportunity Closed Won Notification');
                email.setPlainTextBody('The opportunity ' + opp.Id + ' has been closed won with an amount greater than 100,000.');
                emailList.add(email);
            }
            if(!emailList.isEmpty()) {
                Messaging.sendEmail(emailList);
            }
        }
    }
}
