/**
 * Handler class for OpportunityTrigger
 * Calculates donation aggregations for Contact, Account, Campaign, and Campaign_Participant
 * Replaces rollup summary fields with bulkified Apex logic
 */
public class OpportunityTriggerHandler {

    // Prevent recursive trigger execution
    private static Boolean isExecuting = false;

    /**
     * After Insert handler
     */
    public void afterInsert(List<Opportunity> newOpportunities) {
        if (!isExecuting) {
            isExecuting = true;
            updateAggregations(newOpportunities, null);
            isExecuting = false;
        }
    }

    /**
     * After Update handler
     */
    public void afterUpdate(List<Opportunity> newOpportunities, Map<Id, Opportunity> oldMap) {
        if (!isExecuting) {
            isExecuting = true;

            // Check if relevant fields changed
            List<Opportunity> oppsToProcess = new List<Opportunity>();
            for (Opportunity opp : newOpportunities) {
                Opportunity oldOpp = oldMap.get(opp.Id);
                if (hasRelevantChanges(opp, oldOpp)) {
                    oppsToProcess.add(opp);
                }
            }

            if (!oppsToProcess.isEmpty()) {
                updateAggregations(oppsToProcess, oldMap);
            }

            isExecuting = false;
        }
    }

    /**
     * After Delete handler
     */
    public void afterDelete(List<Opportunity> oldOpportunities) {
        if (!isExecuting) {
            isExecuting = true;
            updateAggregations(oldOpportunities, null);
            isExecuting = false;
        }
    }

    /**
     * After Undelete handler
     */
    public void afterUndelete(List<Opportunity> newOpportunities) {
        if (!isExecuting) {
            isExecuting = true;
            updateAggregations(newOpportunities, null);
            isExecuting = false;
        }
    }

    /**
     * Check if relevant fields changed (amount, stage, relationships)
     */
    private Boolean hasRelevantChanges(Opportunity newOpp, Opportunity oldOpp) {
        return newOpp.Amount != oldOpp.Amount
            || newOpp.StageName != oldOpp.StageName
            || newOpp.ContactId != oldOpp.ContactId
            || newOpp.AccountId != oldOpp.AccountId
            || newOpp.CampaignId != oldOpp.CampaignId
            || newOpp.Campaign_Participant__c != oldOpp.Campaign_Participant__c;
    }

    /**
     * Main method to update all aggregations
     */
    private void updateAggregations(List<Opportunity> opportunities, Map<Id, Opportunity> oldMap) {
        // Collect all related record IDs
        Set<Id> contactIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> campaignIds = new Set<Id>();
        Set<Id> participantIds = new Set<Id>();

        for (Opportunity opp : opportunities) {
            if (opp.ContactId != null) {
                contactIds.add(opp.ContactId);
            }
            if (opp.AccountId != null) {
                accountIds.add(opp.AccountId);
            }
            if (opp.CampaignId != null) {
                campaignIds.add(opp.CampaignId);
            }
            if (opp.Campaign_Participant__c != null) {
                participantIds.add(opp.Campaign_Participant__c);
            }

            // Also check old values if this is an update
            if (oldMap != null) {
                Opportunity oldOpp = oldMap.get(opp.Id);
                if (oldOpp.ContactId != null && oldOpp.ContactId != opp.ContactId) {
                    contactIds.add(oldOpp.ContactId);
                }
                if (oldOpp.AccountId != null && oldOpp.AccountId != opp.AccountId) {
                    accountIds.add(oldOpp.AccountId);
                }
                if (oldOpp.CampaignId != null && oldOpp.CampaignId != opp.CampaignId) {
                    campaignIds.add(oldOpp.CampaignId);
                }
                if (oldOpp.Campaign_Participant__c != null && oldOpp.Campaign_Participant__c != opp.Campaign_Participant__c) {
                    participantIds.add(oldOpp.Campaign_Participant__c);
                }
            }
        }

        // Update aggregations for each entity type
        if (!contactIds.isEmpty()) {
            updateContactAggregations(contactIds);
        }
        if (!accountIds.isEmpty()) {
            updateAccountAggregations(accountIds);
        }
        if (!campaignIds.isEmpty()) {
            updateCampaignAggregations(campaignIds);
        }
        if (!participantIds.isEmpty()) {
            updateParticipantAggregations(participantIds);
        }
    }

    /**
     * Update Contact aggregation fields
     * Note: These fields need to be created as regular Currency/Number/Date fields
     */
    private void updateContactAggregations(Set<Id> contactIds) {
        // Query aggregated data
        List<AggregateResult> results = [
            SELECT ContactId,
                   SUM(Amount) totalAmount,
                   COUNT(Id) donationCount,
                   MIN(CloseDate) firstDonation,
                   MAX(CloseDate) lastDonation
            FROM Opportunity
            WHERE ContactId IN :contactIds
            AND StageName = 'Closed Won'
            GROUP BY ContactId
        ];

        // Build map of aggregations
        Map<Id, Contact> contactsToUpdate = new Map<Id, Contact>();

        for (AggregateResult ar : results) {
            Id contactId = (Id)ar.get('ContactId');
            Contact c = new Contact(Id = contactId);

            // Note: These fields would need to be created as regular fields, not rollup summary
            // For now, commenting out until fields are created
            // c.Lifetime_Giving_Amount__c = (Decimal)ar.get('totalAmount');
            // c.Total_Donation_Count__c = (Decimal)ar.get('donationCount');
            // c.First_Donation_Date__c = (Date)ar.get('firstDonation');
            // c.Last_Donation_Date__c = (Date)ar.get('lastDonation');

            contactsToUpdate.put(contactId, c);
        }

        // Reset to zero for contacts with no donations
        for (Id contactId : contactIds) {
            if (!contactsToUpdate.containsKey(contactId)) {
                Contact c = new Contact(Id = contactId);
                // c.Lifetime_Giving_Amount__c = 0;
                // c.Total_Donation_Count__c = 0;
                contactsToUpdate.put(contactId, c);
            }
        }

        if (!contactsToUpdate.isEmpty()) {
            // Uncomment when fields are created
            // update contactsToUpdate.values();
        }
    }

    /**
     * Update Account aggregation fields
     */
    private void updateAccountAggregations(Set<Id> accountIds) {
        // Query aggregated data
        List<AggregateResult> results = [
            SELECT AccountId,
                   SUM(Amount) totalAmount,
                   COUNT(Id) donationCount
            FROM Opportunity
            WHERE AccountId IN :accountIds
            AND StageName = 'Closed Won'
            GROUP BY AccountId
        ];

        Map<Id, Account> accountsToUpdate = new Map<Id, Account>();

        for (AggregateResult ar : results) {
            Id accountId = (Id)ar.get('AccountId');
            Account a = new Account(Id = accountId);

            // Note: These fields need to be created as regular fields
            // a.Lifetime_Giving_Amount__c = (Decimal)ar.get('totalAmount');
            // a.Total_Donation_Count__c = (Decimal)ar.get('donationCount');

            accountsToUpdate.put(accountId, a);
        }

        // Reset for accounts with no donations
        for (Id accountId : accountIds) {
            if (!accountsToUpdate.containsKey(accountId)) {
                Account a = new Account(Id = accountId);
                // a.Lifetime_Giving_Amount__c = 0;
                // a.Total_Donation_Count__c = 0;
                accountsToUpdate.put(accountId, a);
            }
        }

        if (!accountsToUpdate.isEmpty()) {
            // Uncomment when fields are created
            // update accountsToUpdate.values();
        }
    }

    /**
     * Update Campaign aggregation fields
     */
    private void updateCampaignAggregations(Set<Id> campaignIds) {
        // Query aggregated data
        List<AggregateResult> results = [
            SELECT CampaignId,
                   SUM(Amount) totalAmount,
                   COUNT(Id) donationCount
            FROM Opportunity
            WHERE CampaignId IN :campaignIds
            AND StageName = 'Closed Won'
            GROUP BY CampaignId
        ];

        Map<Id, Campaign> campaignsToUpdate = new Map<Id, Campaign>();

        for (AggregateResult ar : results) {
            Id campaignId = (Id)ar.get('CampaignId');
            Campaign c = new Campaign(Id = campaignId);

            // Note: These fields need to be created as regular Currency/Number fields
            // c.Amount_Raised__c = (Decimal)ar.get('totalAmount');
            // c.Donation_Count__c = (Decimal)ar.get('donationCount');

            campaignsToUpdate.put(campaignId, c);
        }

        // Reset for campaigns with no donations
        for (Id campaignId : campaignIds) {
            if (!campaignsToUpdate.containsKey(campaignId)) {
                Campaign c = new Campaign(Id = campaignId);
                // c.Amount_Raised__c = 0;
                // c.Donation_Count__c = 0;
                campaignsToUpdate.put(campaignId, c);
            }
        }

        if (!campaignsToUpdate.isEmpty()) {
            // Uncomment when fields are created
            // update campaignsToUpdate.values();
        }
    }

    /**
     * Update Campaign Participant aggregation fields
     */
    private void updateParticipantAggregations(Set<Id> participantIds) {
        // Query aggregated data
        List<AggregateResult> results = [
            SELECT Campaign_Participant__c,
                   SUM(Amount) totalAmount,
                   COUNT(Id) donationCount
            FROM Opportunity
            WHERE Campaign_Participant__c IN :participantIds
            AND StageName = 'Closed Won'
            GROUP BY Campaign_Participant__c
        ];

        Map<Id, Campaign_Participant__c> participantsToUpdate = new Map<Id, Campaign_Participant__c>();

        for (AggregateResult ar : results) {
            Id participantId = (Id)ar.get('Campaign_Participant__c');
            Campaign_Participant__c p = new Campaign_Participant__c(Id = participantId);

            p.Amount_Raised__c = (Decimal)ar.get('totalAmount');
            p.Donation_Count__c = (Decimal)ar.get('donationCount');

            participantsToUpdate.put(participantId, p);
        }

        // Reset for participants with no donations
        for (Id participantId : participantIds) {
            if (!participantsToUpdate.containsKey(participantId)) {
                Campaign_Participant__c p = new Campaign_Participant__c(Id = participantId);
                p.Amount_Raised__c = 0;
                p.Donation_Count__c = 0;
                participantsToUpdate.put(participantId, p);
            }
        }

        if (!participantsToUpdate.isEmpty()) {
            update participantsToUpdate.values();
        }
    }
}
