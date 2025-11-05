/**
 * Schedulable class to run RecurringDonationProcessor batch daily
 * Schedule: Every day at 2:00 AM
 */
public class RecurringDonationScheduler implements Schedulable {

    /**
     * Execute method called by scheduler
     */
    public void execute(SchedulableContext sc) {
        // Execute batch with batch size of 50
        RecurringDonationProcessor batch = new RecurringDonationProcessor();
        Database.executeBatch(batch, 50);
    }

    /**
     * Helper method to schedule the job
     * Usage: RecurringDonationScheduler.scheduleDaily();
     */
    public static String scheduleDaily() {
        // Schedule to run every day at 2:00 AM
        String cronExp = '0 0 2 * * ?';
        String jobName = 'Recurring Donation Processor - Daily';

        return System.schedule(jobName, cronExp, new RecurringDonationScheduler());
    }
}
