/**
 * Test class for RecurringDonationProcessor batch class
 */
@isTest
private class RecurringDonationProcessor_Test {

    @TestSetup
    static void setupTestData() {
        // Create test Contact
        Contact donor = new Contact(
            FirstName = 'Test',
            LastName = 'Donor',
            Email = 'recurring@example.com'
        );
        insert donor;

        // Create test Campaign
        Campaign campaign = new Campaign(
            Name = 'Recurring Test Campaign',
            IsActive = true
        );
        insert campaign;

        // Create active recurring donation due for payment
        Recurring_Donation__c recurring = new Recurring_Donation__c(
            Donor__c = donor.Id,
            Amount__c = 25.00,
            Frequency__c = 'Monthly',
            Status__c = 'Active',
            Start_Date__c = Date.today().addMonths(-1),
            Next_Payment_Date__c = Date.today(),
            Payment_Method_Token__c = 'pm_test_recurring',
            Payment_Gateway__c = 'Stripe',
            Campaign__c = campaign.Id,
            Successful_Payment_Count__c = 0,
            Failed_Payment_Count__c = 0,
            Total_Paid_Amount__c = 0
        );
        insert recurring;
    }

    @isTest
    static void testBatchProcessing_Success() {
        // Set mock for successful payment
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulPayment());

        Test.startTest();
        RecurringDonationProcessor batch = new RecurringDonationProcessor();
        Database.executeBatch(batch, 50);
        Test.stopTest();

        // Verify recurring donation updated
        Recurring_Donation__c recurring = [
            SELECT Successful_Payment_Count__c, Total_Paid_Amount__c, Next_Payment_Date__c
            FROM Recurring_Donation__c
            LIMIT 1
        ];

        System.assertEquals(1, recurring.Successful_Payment_Count__c, 'Success count should increment');
        System.assertEquals(25.00, recurring.Total_Paid_Amount__c, 'Total paid should be updated');
        System.assert(recurring.Next_Payment_Date__c > Date.today(), 'Next payment date should be in future');

        // Verify Opportunity created
        List<Opportunity> donations = [SELECT Id, Donation_Type__c FROM Opportunity];
        System.assertEquals(1, donations.size(), 'One donation should be created');
        System.assertEquals('Recurring', donations[0].Donation_Type__c, 'Should be Recurring type');
    }

    @isTest
    static void testBatchProcessing_FailureHandling() {
        // Set mock for failed payment
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.failedPayment());

        Test.startTest();
        RecurringDonationProcessor batch = new RecurringDonationProcessor();
        Database.executeBatch(batch, 50);
        Test.stopTest();

        // Verify failure count incremented
        Recurring_Donation__c recurring = [
            SELECT Failed_Payment_Count__c, Status__c
            FROM Recurring_Donation__c
            LIMIT 1
        ];

        System.assertEquals(1, recurring.Failed_Payment_Count__c, 'Failure count should increment');
    }

    @isTest
    static void testScheduler() {
        Test.startTest();
        String jobId = RecurringDonationScheduler.scheduleDaily();
        Test.stopTest();

        // Verify job scheduled
        List<CronTrigger> scheduledJobs = [
            SELECT Id, CronExpression
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(1, scheduledJobs.size(), 'Job should be scheduled');
    }
}
