public with sharing class OpportunityTriggerHandler extends TriggerHandler {
    
    private static Boolean running = false;
    
    override protected Boolean isRunning() {
        return running;
    }
    
    override protected void setRunning(Boolean value) {
        running = value;
    }

    override protected void handleBeforeInsert(List<SObject> newList) {
        /* Requirement: When creating an opportunity, automatically populate the Region field based on the related Account's Region. */
        OpportunityService.populateRegionOnOpportunity((List<Opportunity>) newList);
    }

    override protected void handleBeforeUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {
        /* Requirement: On every Opportunity Update Stamp the current user's role in LastModifiedByRole__c */
        OpportunityService.stampUserRoleOnOpportunity((List<Opportunity>) newList);
    }

    override protected void handleAfterUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {
        /* Requirement: Whenever Amount is updated on Opportunity, recalculate the TotalPipelineAmount__c on parent Account. */
        /* Requirement: When opportunity is 'Closed Won' and Amount > 100000 send email to account owner */
        OpportunityService.recalculatePipelineAmount((List<Opportunity>) newList);
        OpportunityService.notifyOwnerOnClosedWon((List<Opportunity>) newList, (Map<Id, Opportunity>) oldMap);
    }
}