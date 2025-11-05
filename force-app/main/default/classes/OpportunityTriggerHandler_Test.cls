/**
 * Test class for OpportunityTriggerHandler
 */
@isTest
private class OpportunityTriggerHandler_Test {

    @TestSetup
    static void setupTestData() {
        // Create test Contact
        Contact donor = new Contact(
            FirstName = 'Test',
            LastName = 'Donor',
            Email = 'test@example.com'
        );
        insert donor;

        // Create test Account
        Account household = new Account(
            Name = 'Test Household',
            Account_Type__c = 'Household'
        );
        insert household;

        // Create test Campaign
        Campaign campaign = new Campaign(
            Name = 'Test Campaign',
            IsActive = true,
            Goal_Amount__c = 10000
        );
        insert campaign;

        // Create Campaign Participant
        Campaign_Participant__c participant = new Campaign_Participant__c(
            Participant__c = donor.Id,
            Campaign__c = campaign.Id,
            Goal_Amount__c = 1000,
            Status__c = 'Active'
        );
        insert participant;
    }

    @isTest
    static void testAfterInsert_ParticipantAggregations() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign campaign = [SELECT Id FROM Campaign LIMIT 1];
        Campaign_Participant__c participant = [SELECT Id FROM Campaign_Participant__c LIMIT 1];

        Test.startTest();

        // Create donation linked to participant
        Opportunity donation = new Opportunity(
            Name = 'Test Donation',
            ContactId = donor.Id,
            Amount = 100.00,
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            CampaignId = campaign.Id,
            Campaign_Participant__c = participant.Id
        );
        insert donation;

        Test.stopTest();

        // Verify participant aggregations updated
        Campaign_Participant__c updatedParticipant = [
            SELECT Amount_Raised__c, Donation_Count__c
            FROM Campaign_Participant__c
            WHERE Id = :participant.Id
        ];

        System.assertEquals(100.00, updatedParticipant.Amount_Raised__c, 'Amount raised should be updated');
        System.assertEquals(1, updatedParticipant.Donation_Count__c, 'Donation count should be 1');
    }

    @isTest
    static void testAfterUpdate_RecalculateAggregations() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign_Participant__c participant = [SELECT Id FROM Campaign_Participant__c LIMIT 1];

        // Create initial donation
        Opportunity donation = new Opportunity(
            Name = 'Test Donation',
            ContactId = donor.Id,
            Amount = 100.00,
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            Campaign_Participant__c = participant.Id
        );
        insert donation;

        Test.startTest();

        // Update amount
        donation.Amount = 200.00;
        update donation;

        Test.stopTest();

        // Verify aggregations recalculated
        Campaign_Participant__c updatedParticipant = [
            SELECT Amount_Raised__c
            FROM Campaign_Participant__c
            WHERE Id = :participant.Id
        ];

        System.assertEquals(200.00, updatedParticipant.Amount_Raised__c, 'Amount should be recalculated');
    }

    @isTest
    static void testAfterDelete_RecalculateAggregations() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign_Participant__c participant = [SELECT Id FROM Campaign_Participant__c LIMIT 1];

        // Create donation
        Opportunity donation = new Opportunity(
            Name = 'Test Donation',
            ContactId = donor.Id,
            Amount = 100.00,
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            Campaign_Participant__c = participant.Id
        );
        insert donation;

        Test.startTest();

        // Delete donation
        delete donation;

        Test.stopTest();

        // Verify aggregations reset
        Campaign_Participant__c updatedParticipant = [
            SELECT Amount_Raised__c, Donation_Count__c
            FROM Campaign_Participant__c
            WHERE Id = :participant.Id
        ];

        System.assertEquals(0, updatedParticipant.Amount_Raised__c, 'Amount should be reset');
        System.assertEquals(0, updatedParticipant.Donation_Count__c, 'Count should be reset');
    }

    @isTest
    static void testBulkOperations() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign_Participant__c participant = [SELECT Id FROM Campaign_Participant__c LIMIT 1];

        List<Opportunity> donations = new List<Opportunity>();

        Test.startTest();

        // Create 200 donations (bulk test)
        for (Integer i = 0; i < 200; i++) {
            donations.add(new Opportunity(
                Name = 'Bulk Test Donation ' + i,
                ContactId = donor.Id,
                Amount = 10.00,
                StageName = 'Closed Won',
                CloseDate = Date.today(),
                Campaign_Participant__c = participant.Id
            ));
        }

        insert donations;

        Test.stopTest();

        // Verify aggregations
        Campaign_Participant__c updatedParticipant = [
            SELECT Amount_Raised__c, Donation_Count__c
            FROM Campaign_Participant__c
            WHERE Id = :participant.Id
        ];

        System.assertEquals(2000.00, updatedParticipant.Amount_Raised__c, 'Amount should be sum of all donations');
        System.assertEquals(200, updatedParticipant.Donation_Count__c, 'Count should be 200');
    }
}
