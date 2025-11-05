/**
 * Test class for DonationService
 */
@isTest
private class DonationService_Test {

    @TestSetup
    static void setupTestData() {
        // Create test Contact
        Contact donor = new Contact(
            FirstName = 'Test',
            LastName = 'Donor',
            Email = 'test.donor@example.com'
        );
        insert donor;

        // Create test Campaign
        Campaign campaign = new Campaign(
            Name = 'Test Campaign',
            IsActive = true,
            Goal_Amount__c = 10000
        );
        insert campaign;

        // Create test Campaign Participant
        Campaign_Participant__c participant = new Campaign_Participant__c(
            Participant__c = donor.Id,
            Campaign__c = campaign.Id,
            Goal_Amount__c = 1000,
            Status__c = 'Active'
        );
        insert participant;
    }

    @isTest
    static void testProcessOneTimeDonation_Success() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign campaign = [SELECT Id FROM Campaign LIMIT 1];

        // Set mock for successful payment
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulPayment());

        Test.startTest();
        DonationService service = new DonationService();
        Id donationId = service.processOneTimeDonation(
            donor.Id,
            100.00,
            campaign.Id,
            null,
            'pm_test_123',
            false
        );
        Test.stopTest();

        // Verify Opportunity created
        Opportunity donation = [
            SELECT Id, Amount, StageName, Donation_Type__c, ContactId
            FROM Opportunity
            WHERE Id = :donationId
        ];

        System.assertNotEquals(null, donation, 'Donation should be created');
        System.assertEquals(100.00, donation.Amount, 'Amount should match');
        System.assertEquals('Closed Won', donation.StageName, 'Should be Closed Won');
        System.assertEquals('One-Time', donation.Donation_Type__c, 'Should be One-Time donation');

        // Verify Payment Transaction created
        Payment_Transaction__c paymentTxn = [
            SELECT Id, Status__c, Amount__c
            FROM Payment_Transaction__c
            WHERE Donation__c = :donationId
            LIMIT 1
        ];

        System.assertEquals('Succeeded', paymentTxn.Status__c, 'Transaction should succeed');
        System.assertEquals(100.00, paymentTxn.Amount__c, 'Transaction amount should match');
    }

    @isTest
    static void testCreateRecurringDonation_Success() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign campaign = [SELECT Id FROM Campaign LIMIT 1];

        // Set mock for successful customer creation
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulCustomer());

        Test.startTest();
        DonationService service = new DonationService();
        Id recurringId = service.createRecurringDonation(
            donor.Id,
            50.00,
            'Monthly',
            campaign.Id,
            'pm_test_123',
            Date.today(),
            null
        );
        Test.stopTest();

        // Verify Recurring Donation created
        Recurring_Donation__c recurring = [
            SELECT Id, Amount__c, Frequency__c, Status__c, Donor__c
            FROM Recurring_Donation__c
            WHERE Id = :recurringId
        ];

        System.assertNotEquals(null, recurring, 'Recurring donation should be created');
        System.assertEquals(50.00, recurring.Amount__c, 'Amount should match');
        System.assertEquals('Monthly', recurring.Frequency__c, 'Frequency should be Monthly');
        System.assertEquals('Active', recurring.Status__c, 'Should be Active');
    }

    @isTest
    static void testProcessOneTimeDonation_AnonymousDonation() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulPayment());

        Test.startTest();
        DonationService service = new DonationService();
        Id donationId = service.processOneTimeDonation(
            donor.Id,
            100.00,
            null,
            null,
            'pm_test_123',
            true
        );
        Test.stopTest();

        Opportunity donation = [SELECT Id, Is_Anonymous__c FROM Opportunity WHERE Id = :donationId];
        System.assertEquals(true, donation.Is_Anonymous__c, 'Donation should be anonymous');
    }

    @isTest
    static void testProcessOneTimeDonation_WithParticipant() {
        Contact donor = [SELECT Id FROM Contact LIMIT 1];
        Campaign campaign = [SELECT Id FROM Campaign LIMIT 1];
        Campaign_Participant__c participant = [SELECT Id FROM Campaign_Participant__c LIMIT 1];

        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulPayment());

        Test.startTest();
        DonationService service = new DonationService();
        Id donationId = service.processOneTimeDonation(
            donor.Id,
            100.00,
            campaign.Id,
            participant.Id,
            'pm_test_123',
            false
        );
        Test.stopTest();

        Opportunity donation = [
            SELECT Id, Campaign_Participant__c
            FROM Opportunity
            WHERE Id = :donationId
        ];

        System.assertEquals(participant.Id, donation.Campaign_Participant__c, 'Should link to participant');
    }
}
