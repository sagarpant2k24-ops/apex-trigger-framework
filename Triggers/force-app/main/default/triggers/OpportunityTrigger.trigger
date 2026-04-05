trigger OpportunityTrigger on Opportunity (before insert, before update, after update) {
    
    /* Requirement: When creating an opportunity, automatically populate the Region field based on the related Account's Region. */
    if(Trigger.isBefore && Trigger.isInsert) {
        Set<Id> accountIds = new Set<Id>();
    
        for(Opportunity opp : Trigger.new) {
           if(opp.AccountId != null) {
               accountIds.add(opp.AccountId);
           }
        }
    
        if(!accountIds.isEmpty()) {
            Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, Region__c FROM Account WHERE Id in :accountIds]);
            for(Opportunity opp : Trigger.new) {
                if(accountMap.containsKey(opp.AccountId)) {
                    opp.Region__c = accountMap.get(opp.AccountId).Region__c;
                }
            }
        }
    }

    /* Requirement: On every Opportunity Update Stamp the current user's role in LastModifiedByRole__c */
    if(Trigger.isBefore && Trigger.isUpdate) {
        Id roleId = UserInfo.getUserRoleId();
        if (roleId != null) {
            UserRole role = [SELECT Name FROM UserRole WHERE Id = :roleId LIMIT 1];
            for(Opportunity currentOpportunity : Trigger.new) {
                currentOpportunity.LastModifiedByRole__c = role.Name;
            }
        } 
    }

    if(Trigger.isAfter && Trigger.isUpdate) {
        /* Requirement: Whenever Amount is updated on Opportunity, recalculate the TotalPipelineAmount__c on parent Account. */
        Set<Id> accountIds = new Set<Id>();
        
        for(Opportunity opp : Trigger.new) {
            if(opp.AccountId != null) {
                accountIds.add(opp.AccountId);
            }
        }
        
        if(!accountIds.isEmpty()) {
            List<Account> accountsToUpdate = new List<Account>();
            Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, TotalPipelineAmount__c, (SELECT Amount FROM Opportunities) FROM Account WHERE Id in :accountIds]);
            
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
        
        /* Requirement: When opportunity is 'Closed Won' and Amount > 100000 send email to account owner */
        List<Id> closedWonOpportunityIds = new List<Id>();
        for(Opportunity currentOpportunity : Trigger.new) {
            Opportunity oldOpportunity = Trigger.oldMap.get(currentOpportunity.Id);
            if(oldOpportunity.StageName != 'Closed Won' && currentOpportunity.StageName == 'Closed Won' && currentOpportunity.Amount > 100000) {
                closedWonOpportunityIds.add(currentOpportunity.Id);
            }
        }

        if(!closedWonOpportunityIds.isEmpty()) {
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            for(Opportunity opp : [SELECT Id, Account.Owner.Email FROM Opportunity WHERE Id IN :closedWonOpportunityIds AND Account.Owner.Email != null]) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                String[] toAddresses = new String[]{opp.Account.Owner.Email};
                email.setToAddresses(toAddresses);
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