# Quick Start Guide

## For Decision Makers

### What is This?
A complete peer-to-peer donation management solution for Salesforce that enables:
- Online donation processing
- Recurring donation management
- Peer-to-peer fundraising campaigns
- Campaign tracking and reporting
- Public donation portals

### Investment Required
- **Timeline**: 15 weeks to production launch
- **Resources**: 1-2 Salesforce developers, 1 project manager
- **Infrastructure**: Experience Cloud license, Payment gateway account (Stripe)
- **Budget**: Primarily internal resources + payment gateway fees (typically 2.9% + $0.30 per transaction)

### ROI Expectations
- Reduce donation processing overhead by 70%
- Enable 24/7 online donations
- Increase recurring donations by 40-60% (industry average)
- Reduce manual data entry by 90%
- Comprehensive donor insights and reporting

---

## For Administrators

### Before You Start
1. **Review Documentation**
   - [Architecture Overview](architecture-overview.md) - Complete system design
   - [Data Model Details](data-model-detail.md) - All objects and fields
   - [Implementation Guide](implementation-guide.md) - Step-by-step instructions

2. **Check Prerequisites**
   - Salesforce org with API access
   - Experience Cloud license (for public portal)
   - System Administrator access
   - Payment gateway account (Stripe recommended)

3. **Plan Your Timeline**
   - Review the 15-week implementation roadmap
   - Allocate resources for each phase
   - Schedule stakeholder reviews

### Quick Setup (Minimal Viable Product)

If you need to get started quickly, here's a 4-week minimum viable product approach:

#### Week 1: Core Data Model
1. Create custom fields on Contact (donor tracking)
2. Create custom fields on Opportunity (donation details)
3. Create custom fields on Campaign (goals and stats)
4. Configure Organization-Wide Defaults (security)

#### Week 2: Payment Integration
1. Set up Stripe account
2. Deploy PaymentGatewayService and StripeGatewayService classes
3. Configure Remote Site Settings
4. Test payment processing in Sandbox

#### Week 3: Donation Logic
1. Deploy DonationService Apex class
2. Deploy OpportunityTrigger and handler
3. Configure email templates
4. Test end-to-end donation flow

#### Week 4: Simple Portal
1. Create basic Lightning Web Component for donations
2. Set up Experience Cloud site
3. Configure guest user access
4. Test public donation submission

**Note**: This MVP approach skips recurring donations, P2P functionality, and advanced reporting. Add these in subsequent phases.

---

## For Developers

### Development Environment Setup

```bash
# 1. Clone repository
git clone https://github.com/j-labbe/sf-ai-org.git
cd sf-ai-org

# 2. Install Salesforce CLI (if not already installed)
# Download from: https://developer.salesforce.com/tools/salesforcecli

# 3. Authenticate to org
sf org login web --alias ai-dev --set-default

# 4. Verify connection
sf org display --target-org ai-dev

# 5. Create scratch org for development (optional)
sf org create scratch --definition-file config/project-scratch-def.json --alias donation-dev --set-default
```

### Development Workflow

```bash
# 1. Create feature branch
git checkout -b feature/donation-form

# 2. Develop locally
# - Write Apex classes in force-app/main/default/classes
# - Create LWC components in force-app/main/default/lwc
# - Add metadata in appropriate folders

# 3. Deploy to scratch org or sandbox
sf project deploy start --source-dir force-app --target-org donation-dev

# 4. Run tests
sf apex run test --test-level RunLocalTests --target-org donation-dev --result-format human

# 5. Retrieve changes (if needed)
sf project retrieve start --source-dir force-app --target-org donation-dev

# 6. Commit changes
git add .
git commit -m "Add donation form component"

# 7. Push to GitHub
git push origin feature/donation-form
```

### Key Apex Classes to Implement

1. **DonationService.cls** - Core donation processing
   - `createDonation(DonationRequest)` - Main entry point
   - `processPayment()` - Payment gateway integration
   - `createOrUpdateContact()` - Donor management

2. **PaymentGatewayService.cls** - Payment gateway interface
   - `processPayment(PaymentRequest)` - Process single payment
   - `tokenizePaymentMethod()` - Tokenize payment info
   - `refundPayment()` - Process refunds

3. **StripeGatewayService.cls** - Stripe implementation
   - Implements PaymentGatewayService interface
   - HTTP callouts to Stripe API
   - Error handling and logging

4. **RecurringDonationProcessor.cls** - Batch processing
   - Implements Database.Batchable
   - Processes recurring donations daily
   - Handles payment failures

5. **CampaignStatsAggregator.cls** - Real-time stats
   - `updateCampaignStats(campaignIds)` - Update campaign rollups
   - `updateParticipantStats(participantIds)` - Update P2P stats
   - `getTopDonors()` - Leaderboard queries

6. **OpportunityTriggerHandler.cls** - Event processing
   - After insert: Create campaign members, update stats
   - After update: Handle stage changes, update rollups

### Key Lightning Web Components

1. **donationForm** - Public donation submission
   - Properties: campaignId, participantId, suggestedAmounts
   - Features: Payment tokenization, validation, error handling

2. **campaignProgress** - Campaign statistics
   - Properties: campaignId, refreshInterval
   - Features: Progress bar, real-time stats

3. **donorList** - Recent donors display
   - Properties: campaignId, limit, showAmounts
   - Features: Pagination, privacy filtering

4. **leaderboard** - Top donors/participants
   - Properties: campaignId, type (donors/participants)
   - Features: Rankings, progress bars

5. **participantProfile** - P2P fundraiser page
   - Properties: participantId
   - Features: Personal message, photo, donation form

### Testing Guidelines

```apex
// Example test class structure
@isTest
public class DonationServiceTest {

    @TestSetup
    static void setupTestData() {
        // Create test contacts, campaigns, etc.
        TestDataFactory.createTestDonationData();
    }

    @isTest
    static void testCreateOneTimeDonation() {
        // Setup
        DonationService.DonationRequest request = new DonationService.DonationRequest();
        request.firstName = 'Test';
        request.lastName = 'Donor';
        request.email = 'test@example.com';
        request.amount = 100.00;
        // ... set other properties

        // Execute
        Test.startTest();
        DonationService.DonationResult result = DonationService.createDonation(request);
        Test.stopTest();

        // Assert
        System.assert(result.success, 'Donation should succeed');
        System.assertNotEquals(null, result.opportunityId, 'Opportunity should be created');

        // Verify database state
        Opportunity opp = [SELECT Id, Amount, StageName FROM Opportunity WHERE Id = :result.opportunityId];
        System.assertEquals(100.00, opp.Amount);
        System.assertEquals('Received', opp.StageName);
    }

    @isTest
    static void testFailedPayment() {
        // Test payment failure scenario
    }

    @isTest
    static void testRecurringDonation() {
        // Test recurring donation creation
    }
}
```

---

## For Business Analysts

### User Stories Implemented

#### Donor Personas

**One-Time Donor**
- As a one-time donor, I want to submit a donation in less than 2 minutes
- As a donor, I want to specify if my donation is in honor/memory of someone
- As a donor, I want to receive an immediate email confirmation
- As a donor, I want the option to remain anonymous

**Recurring Donor**
- As a recurring donor, I want to set up monthly donations easily
- As a recurring donor, I want to manage my recurring schedule
- As a recurring donor, I want to be notified of payment failures
- As a recurring donor, I want to update my payment method

**P2P Fundraiser**
- As a fundraiser, I want to create my personal fundraising page
- As a fundraiser, I want to see my progress toward my goal
- As a fundraiser, I want to see who has donated to my page
- As a fundraiser, I want to share my page on social media

#### Staff Personas

**Campaign Manager**
- As a campaign manager, I want to create and launch campaigns
- As a campaign manager, I want to see real-time campaign statistics
- As a campaign manager, I want to view donor lists and export data
- As a campaign manager, I want to manage P2P participants

**Fundraising Director**
- As a director, I want to see all campaigns at a glance
- As a director, I want to track progress toward annual goals
- As a director, I want to identify major donors
- As a director, I want comprehensive fundraising reports

**Finance Manager**
- As a finance manager, I want accurate payment transaction records
- As a finance manager, I want to reconcile daily donations
- As a finance manager, I want to track refunds and failed payments
- As a finance manager, I want to export data for accounting system

### Key Reports Available

1. **Donation Summary Report**
   - Total raised by time period
   - Donation count and average amount
   - Breakdown by campaign
   - Breakdown by payment method

2. **Donor Engagement Report**
   - Lifetime donors by tier (major, mid-level, annual fund)
   - First-time vs. repeat donors
   - Donor retention rates
   - Lapsed donor identification

3. **Campaign Performance Report**
   - Progress to goal by campaign
   - Donation velocity (donations per day)
   - Top performing campaigns
   - Campaign ROI analysis

4. **P2P Campaign Report**
   - Participant leaderboard
   - Average raised per participant
   - Participant engagement metrics
   - P2P vs. direct donations

5. **Payment Processing Report**
   - Payment success rate
   - Failed payment analysis
   - Payment method distribution
   - Processing fees analysis

### Dashboard Components

**Executive Dashboard**
- YTD revenue vs. goal
- Monthly donation trend
- Active campaigns count
- Donor acquisition rate

**Campaign Manager Dashboard**
- Active campaign progress bars
- Recent donations feed
- Top donors list
- P2P participant leaderboard

**Finance Dashboard**
- Daily revenue
- Pending payment count
- Failed payment alerts
- Reconciliation status

---

## For End Users

### How to Donate

#### Public Donation Portal
1. Visit campaign page URL (provided by organization)
2. Click "Donate Now" button
3. Enter donation amount
4. Fill in your information (name, email, address)
5. Enter payment information (securely processed)
6. Click "Submit Donation"
7. Receive email confirmation

#### Recurring Donation Setup
1. Follow steps 1-4 above
2. Check "Make this a recurring donation" box
3. Select frequency (Monthly, Quarterly, Annual)
4. Your card will be charged automatically on the scheduled date
5. You can update or cancel anytime

#### P2P Fundraising
1. Register as a fundraiser from campaign page
2. Set your personal fundraising goal
3. Write your personal message (why you're fundraising)
4. Upload a photo (optional)
5. Share your personal fundraising page URL
6. Track your progress on your dashboard

### Donor Privacy

**Your Information is Protected**
- Your payment information is never stored in Salesforce
- You can choose to donate anonymously
- Your data is used only for donation processing and tax receipts
- You can request to see or delete your data anytime

**Anonymous Donations**
- Your name won't appear on public donor lists
- Your donation still counts toward campaign totals
- You'll still receive tax receipts (if requested)

### Tax Receipts

- Email receipts sent automatically for all donations
- Year-end tax summary available on request
- Recurring donation receipts sent for each installment
- All receipts include donation amount, date, and tax ID

---

## Common Questions

### Technical Questions

**Q: Why not use Nonprofit Success Pack (NPSP)?**
A: This org doesn't have NPSP installed, but the architecture follows NPSP principles, making future migration easier if needed.

**Q: Can we use a different payment gateway?**
A: Yes, the PaymentGatewayService interface is designed to support multiple gateways. You'd need to implement a new class (e.g., PayPalGatewayService).

**Q: How are recurring donations processed?**
A: A scheduled Apex batch job runs daily, processing due recurring donations and creating new Opportunity records.

**Q: What happens if a recurring payment fails?**
A: The system retries up to 3 times, then notifies the donor and pauses the schedule after multiple failures.

### Business Questions

**Q: What are the payment processing fees?**
A: Stripe charges 2.9% + $0.30 per transaction. Other gateways have similar fees.

**Q: Can donors manage their own recurring donations?**
A: Yes, with the optional Donor Community (authenticated portal), donors can update payment methods and manage schedules.

**Q: How quickly are campaign statistics updated?**
A: Campaign stats update in near real-time (within seconds of donation submission).

**Q: Can we have multiple concurrent campaigns?**
A: Yes, unlimited campaigns are supported.

---

## Next Steps

1. **Review Architecture**: Read [architecture-overview.md](architecture-overview.md)
2. **Plan Implementation**: Use the 15-week roadmap or 4-week MVP approach
3. **Allocate Resources**: Assign developers, admins, and project manager
4. **Set Up Accounts**: Stripe account, Experience Cloud license
5. **Begin Phase 1**: Start with data model foundation

---

## Getting Help

### Documentation
- **Architecture Overview**: Complete system design
- **Data Model Details**: Field-by-field specifications
- **Implementation Guide**: Step-by-step instructions

### Support Resources
- Salesforce Trailblazer Community
- Stripe Support Documentation
- Internal project team

---

**Document Version**: 1.0
**Last Updated**: 2025-11-05
