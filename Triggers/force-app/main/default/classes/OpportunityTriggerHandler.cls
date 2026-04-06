public with sharing class OpportunityTriggerHandler {
    
    public void handleBeforeInsert(List<Opportunity> opportunityList) {
        /* Requirement: When creating an opportunity, automatically populate the Region field based on the related Account's Region. */
        OpportunityService.populateRegionOnOpportunity(opportunityList);
    }

    public void handleBeforeUpdate(List<Opportunity> opportunityList, Map<Id, Opportunity> opportunityMap) {
        /* Requirement: On every Opportunity Update Stamp the current user's role in LastModifiedByRole__c */
        OpportunityService.stampUserRoleOnOpportunity(opportunityList);
    }

    public void handleAfterUpdate(List<Opportunity> opportunityList, Map<Id, Opportunity> opportunityMap) {
        /* Requirement: Whenever Amount is updated on Opportunity, recalculate the TotalPipelineAmount__c on parent Account. */
        OpportunityService.recalculatePipelineAmount(opportunityList);

        /* Requirement: When opportunity is 'Closed Won' and Amount > 100000 send email to account owner */
        OpportunityService.notifyOwnerOnClosedWon(opportunityList, oldOpportunityMap);
    }

}