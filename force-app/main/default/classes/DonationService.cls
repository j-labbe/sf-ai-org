/**
 * Service class for managing donation processing
 * Orchestrates payment processing, opportunity creation, and related record management
 */
public with sharing class DonationService {

    private PaymentGatewayService paymentGateway;

    /**
     * Constructor - initializes payment gateway
     */
    public DonationService() {
        // TODO: Make gateway selection configurable
        this.paymentGateway = new StripeGatewayService();
    }

    /**
     * Process a one-time donation
     * @param donorContactId Contact ID of donor
     * @param amount Donation amount
     * @param campaignId Optional Campaign ID
     * @param participantId Optional Campaign Participant ID
     * @param paymentMethodToken Payment method token from frontend
     * @param isAnonymous Whether donation should be anonymous
     * @return Opportunity ID of created donation
     */
    public Id processOneTimeDonation(
        Id donorContactId,
        Decimal amount,
        Id campaignId,
        Id participantId,
        String paymentMethodToken,
        Boolean isAnonymous
    ) {
        Payment_Transaction__c paymentTxn;

        try {
            // Build payment request
            PaymentRequest paymentReq = new PaymentRequest(amount, paymentMethodToken);
            paymentReq.description = 'One-time donation';
            paymentReq.metadata.put('donor_contact_id', donorContactId);
            if (campaignId != null) {
                paymentReq.metadata.put('campaign_id', campaignId);
            }

            // Process payment
            PaymentResponse paymentResp = paymentGateway.processPayment(paymentReq);

            // Create Opportunity
            Opportunity donation = new Opportunity();
            donation.Name = 'Donation from ' + getDonorName(donorContactId);
            donation.ContactId = donorContactId;
            donation.Amount = amount;
            donation.StageName = paymentResp.success ? 'Closed Won' : 'Closed Lost';
            donation.CloseDate = Date.today();
            donation.CampaignId = campaignId;
            donation.Donation_Type__c = 'One-Time';
            donation.Is_Anonymous__c = isAnonymous;
            donation.Campaign_Participant__c = participantId;
            donation.Payment_Method__c = 'Credit Card';
            donation.Payment_Gateway_ID__c = paymentResp.transactionId;
            donation.RecordTypeId = getRecordTypeId('One_Time_Donation');

            insert donation;

            // Create payment transaction record
            paymentTxn = createPaymentTransaction(donation.Id, null, paymentResp);
            insert paymentTxn;

            if (!paymentResp.success) {
                throw new DonationException('Payment failed: ' + paymentResp.errorMessage);
            }

            return donation.Id;

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'One-time donation failed: ' + e.getMessage());
            throw new DonationException('Failed to process donation: ' + e.getMessage());
        }
    }

    /**
     * Create a recurring donation subscription
     */
    public Id createRecurringDonation(
        Id donorContactId,
        Decimal amount,
        String frequency,
        Id campaignId,
        String paymentMethodToken,
        Date startDate,
        Date endDate
    ) {
        try {
            // Create payment method for recurring use
            String customerId = paymentGateway.createCustomer(
                getContactEmail(donorContactId),
                getDonorName(donorContactId)
            );

            // Create recurring donation record
            Recurring_Donation__c recurringDonation = new Recurring_Donation__c();
            recurringDonation.Donor__c = donorContactId;
            recurringDonation.Amount__c = amount;
            recurringDonation.Frequency__c = frequency;
            recurringDonation.Status__c = 'Active';
            recurringDonation.Start_Date__c = startDate != null ? startDate : Date.today();
            recurringDonation.Next_Payment_Date__c = calculateNextPaymentDate(startDate, frequency);
            recurringDonation.End_Date__c = endDate;
            recurringDonation.Payment_Method_Token__c = paymentMethodToken;
            recurringDonation.Payment_Gateway__c = 'Stripe';
            recurringDonation.Campaign__c = campaignId;
            recurringDonation.Successful_Payment_Count__c = 0;
            recurringDonation.Failed_Payment_Count__c = 0;
            recurringDonation.Total_Paid_Amount__c = 0;

            insert recurringDonation;

            return recurringDonation.Id;

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Recurring donation creation failed: ' + e.getMessage());
            throw new DonationException('Failed to create recurring donation: ' + e.getMessage());
        }
    }

    /**
     * Process a recurring donation payment (called by batch job)
     */
    public void processRecurringPayment(Recurring_Donation__c recurringDonation) {
        Payment_Transaction__c paymentTxn;

        try {
            // Build payment request
            PaymentRequest paymentReq = new PaymentRequest(
                recurringDonation.Amount__c,
                recurringDonation.Payment_Method_Token__c
            );
            paymentReq.description = 'Recurring donation - ' + recurringDonation.Frequency__c;
            paymentReq.metadata.put('recurring_donation_id', recurringDonation.Id);

            // Process payment
            PaymentResponse paymentResp = paymentGateway.processPayment(paymentReq);

            // Create Opportunity for this payment
            Opportunity donation = new Opportunity();
            donation.Name = 'Recurring Donation from ' + getDonorName(recurringDonation.Donor__c);
            donation.ContactId = recurringDonation.Donor__c;
            donation.Amount = recurringDonation.Amount__c;
            donation.StageName = paymentResp.success ? 'Closed Won' : 'Closed Lost';
            donation.CloseDate = Date.today();
            donation.CampaignId = recurringDonation.Campaign__c;
            donation.Donation_Type__c = 'Recurring';
            donation.Recurring_Donation__c = recurringDonation.Id;
            donation.Payment_Gateway_ID__c = paymentResp.transactionId;
            donation.RecordTypeId = getRecordTypeId('Recurring_Donation');

            insert donation;

            // Create transaction record
            paymentTxn = createPaymentTransaction(donation.Id, recurringDonation.Id, paymentResp);
            insert paymentTxn;

            // Update recurring donation record
            if (paymentResp.success) {
                recurringDonation.Successful_Payment_Count__c = (recurringDonation.Successful_Payment_Count__c != null ? recurringDonation.Successful_Payment_Count__c : 0) + 1;
                recurringDonation.Total_Paid_Amount__c = (recurringDonation.Total_Paid_Amount__c != null ? recurringDonation.Total_Paid_Amount__c : 0) + recurringDonation.Amount__c;
                recurringDonation.Last_Payment_Date__c = Date.today();
                recurringDonation.Next_Payment_Date__c = calculateNextPaymentDate(Date.today(), recurringDonation.Frequency__c);
                recurringDonation.Failed_Payment_Count__c = 0; // Reset failure count on success
            } else {
                recurringDonation.Failed_Payment_Count__c = (recurringDonation.Failed_Payment_Count__c != null ? recurringDonation.Failed_Payment_Count__c : 0) + 1;

                // Pause after 3 consecutive failures
                if (recurringDonation.Failed_Payment_Count__c >= 3) {
                    recurringDonation.Status__c = 'Failed';
                }
            }

            update recurringDonation;

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Recurring payment failed: ' + e.getMessage());

            // Update failure count
            recurringDonation.Failed_Payment_Count__c = (recurringDonation.Failed_Payment_Count__c != null ? recurringDonation.Failed_Payment_Count__c : 0) + 1;
            if (recurringDonation.Failed_Payment_Count__c >= 3) {
                recurringDonation.Status__c = 'Failed';
            }
            update recurringDonation;

            throw new DonationException('Failed to process recurring payment: ' + e.getMessage());
        }
    }

    /**
     * Helper: Get donor name from Contact
     */
    private String getDonorName(Id contactId) {
        Contact donor = [SELECT Name FROM Contact WHERE Id = :contactId LIMIT 1];
        return donor.Name;
    }

    /**
     * Helper: Get contact email
     */
    private String getContactEmail(Id contactId) {
        Contact contact = [SELECT Email FROM Contact WHERE Id = :contactId LIMIT 1];
        return contact.Email;
    }

    /**
     * Helper: Get Record Type ID
     */
    private Id getRecordTypeId(String developerName) {
        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Opportunity'
            AND DeveloperName = :developerName
            LIMIT 1
        ];
        return rt.Id;
    }

    /**
     * Helper: Calculate next payment date based on frequency
     */
    private Date calculateNextPaymentDate(Date currentDate, String frequency) {
        Date baseDate = currentDate != null ? currentDate : Date.today();

        if (frequency == 'Monthly') {
            return baseDate.addMonths(1);
        } else if (frequency == 'Quarterly') {
            return baseDate.addMonths(3);
        } else if (frequency == 'Annually') {
            return baseDate.addYears(1);
        }

        return baseDate.addMonths(1); // Default to monthly
    }

    /**
     * Helper: Create Payment Transaction audit record
     */
    private Payment_Transaction__c createPaymentTransaction(
        Id opportunityId,
        Id recurringDonationId,
        PaymentResponse response
    ) {
        Payment_Transaction__c paymentTxn = new Payment_Transaction__c();
        paymentTxn.Transaction_ID__c = response.transactionId;
        paymentTxn.Donation__c = opportunityId;
        paymentTxn.Recurring_Donation__c = recurringDonationId;
        paymentTxn.Amount__c = response.amount;
        paymentTxn.Status__c = response.success ? 'Succeeded' : 'Failed';
        paymentTxn.Payment_Gateway__c = 'Stripe';
        paymentTxn.Gateway_Response__c = response.rawResponse;
        paymentTxn.Transaction_Date__c = System.now();
        paymentTxn.Error_Message__c = response.errorMessage;

        return paymentTxn;
    }

    /**
     * Custom exception for donation errors
     */
    public class DonationException extends Exception {}
}
