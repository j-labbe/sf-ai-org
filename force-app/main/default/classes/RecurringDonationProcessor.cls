/**
 * Batch class to process recurring donations on a scheduled basis
 * Runs daily to charge recurring donation subscriptions
 */
public class RecurringDonationProcessor implements Database.Batchable<sObject>, Database.AllowsCallouts {

    /**
     * Start method - query all active recurring donations due for payment
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Donor__c, Amount__c, Frequency__c, Status__c,
                   Next_Payment_Date__c, End_Date__c, Payment_Method_Token__c,
                   Payment_Gateway__c, Campaign__c, Successful_Payment_Count__c,
                   Failed_Payment_Count__c, Total_Paid_Amount__c, Last_Payment_Date__c
            FROM Recurring_Donation__c
            WHERE Status__c = 'Active'
            AND Next_Payment_Date__c <= TODAY
            AND (End_Date__c = null OR End_Date__c >= TODAY)
        ]);
    }

    /**
     * Execute method - process batch of recurring donations
     */
    public void execute(Database.BatchableContext bc, List<Recurring_Donation__c> recurringDonations) {
        DonationService donationService = new DonationService();

        for (Recurring_Donation__c rd : recurringDonations) {
            try {
                // Process the recurring payment
                donationService.processRecurringPayment(rd);

                System.debug('Successfully processed recurring donation: ' + rd.Id);

            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Failed to process recurring donation ' + rd.Id + ': ' + e.getMessage());
                // Error handling is done in DonationService.processRecurringPayment
                // Continue processing other donations
            }
        }
    }

    /**
     * Finish method - send summary email
     */
    public void finish(Database.BatchableContext bc) {
        // Query batch stats
        AsyncApexJob job = [
            SELECT Id, Status, NumberOfErrors, JobItemsProcessed,
                   TotalJobItems, CreatedDate, CompletedDate
            FROM AsyncApexJob
            WHERE Id = :bc.getJobId()
        ];

        System.debug('Recurring Donation Processor completed');
        System.debug('Total processed: ' + job.TotalJobItems);
        System.debug('Errors: ' + job.NumberOfErrors);

        // TODO: Send summary email to administrators
    }
}
