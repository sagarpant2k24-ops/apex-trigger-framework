public with sharing class OpportunityTriggerHandler {
    
    public void handleBeforeInsert(List<Opportunity> opportunityList) {
        /* Requirement: When creating an opportunity, automatically populate the Region field based on the related Account's Region. */
        if(TriggerHelper.isOpportunityTriggerRunning) return;
        try {
            TriggerHelper.isOpportunityTriggerRunning = true;
            OpportunityService.populateRegionOnOpportunity(opportunityList);
        } finally {
            TriggerHelper.isOpportunityTriggerRunning = false;
        }
    }

    public void handleBeforeUpdate(List<Opportunity> opportunityList, Map<Id, Opportunity> opportunityMap) {
        /* Requirement: On every Opportunity Update Stamp the current user's role in LastModifiedByRole__c */
        if(TriggerHelper.isOpportunityTriggerRunning) return;
        try {
            TriggerHelper.isOpportunityTriggerRunning = true;
            OpportunityService.stampUserRoleOnOpportunity(opportunityList);
        } finally {
            TriggerHelper.isOpportunityTriggerRunning = false;
        }
    }

    public void handleAfterUpdate(List<Opportunity> opportunityList, Map<Id, Opportunity> opportunityMap) {
        /* Requirement: Whenever Amount is updated on Opportunity, recalculate the TotalPipelineAmount__c on parent Account. */
        /* Requirement: When opportunity is 'Closed Won' and Amount > 100000 send email to account owner */
        if(TriggerHelper.isOpportunityTriggerRunning) return;
        try {
            TriggerHelper.isOpportunityTriggerRunning = true;
            OpportunityService.recalculatePipelineAmount(opportunityList);
            OpportunityService.notifyOwnerOnClosedWon(opportunityList, opportunityMap);
        } finally {
            TriggerHelper.isOpportunityTriggerRunning = false;
        }
    }

}