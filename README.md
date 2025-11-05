# Salesforce Peer-to-Peer Donation Management Solution

## Overview

This repository contains the complete architecture and implementation for a peer-to-peer donation management solution built on Salesforce, following Education Cloud Advancement best practices.

## Project Information

- **Org**: ai-dev (eigenx29-dev-ed.develop.my.salesforce.com)
- **API Version**: 65.0 (Winter '25)
- **Repository**: j-labbe/sf-ai-org

## Features

### Core Functionality
- **Public Donation Portal**: Lightning Web Component-based public portal for accepting donations
- **One-Time Donations**: Single donation submission with payment processing
- **Recurring Donations**: Automated recurring donation processing (monthly, quarterly, annual)
- **Peer-to-Peer Campaigns**: Individual fundraiser pages with personal goals and tracking
- **Campaign Management**: Full campaign lifecycle management with real-time statistics
- **Donor Management**: Comprehensive donor tracking with lifetime giving metrics
- **Payment Gateway Integration**: Stripe integration (extensible to other gateways)

### Technical Features
- Mobile-responsive design
- Guest user access (Experience Cloud)
- Real-time campaign statistics
- Anonymous donation support
- Tax receipt generation
- Tribute/memorial gifts
- Payment transaction audit trail
- Comprehensive security model

## Documentation

All architecture and implementation documentation is located in the `/docs` folder:

### Primary Documents

1. **[Architecture Overview](docs/architecture-overview.md)** - Complete system architecture
   - Org state analysis
   - Data model design
   - System architecture
   - Process flows
   - Technical specifications
   - Security model
   - Best practices
   - Implementation roadmap

2. **[Data Model Details](docs/data-model-detail.md)** - Detailed field specifications
   - Complete field definitions
   - Record types
   - Validation rules
   - Object relationships
   - Performance indexes

3. **[Implementation Guide](docs/implementation-guide.md)** - Step-by-step implementation
   - Phase-by-phase instructions
   - Code samples
   - Configuration steps
   - Testing procedures
   - Deployment instructions

## Data Model

### Standard Objects (Extended)
- **Contact** - Donor records with lifetime giving metrics
- **Account** - Household and organizational giving
- **Opportunity** - Core donation records
- **Campaign** - Fundraising campaigns with goals and statistics
- **CampaignMember** - Campaign participation

### Custom Objects
- **Recurring_Donation__c** - Recurring donation schedules
- **Campaign_Participant__c** - P2P fundraiser records
- **Payment_Transaction__c** - Payment processing audit trail

## Architecture Highlights

### Layered Architecture
```
┌─────────────────────────────────────────┐
│  Public Layer (Experience Cloud)        │
│  - Donation Portal                      │
│  - Campaign Pages                       │
│  - P2P Fundraiser Pages                 │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  Integration Layer                       │
│  - Payment Gateway (Stripe)             │
│  - Email Services                       │
│  - REST APIs                            │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  Business Logic Layer (Apex)            │
│  - DonationService                      │
│  - RecurringDonationProcessor           │
│  - CampaignStatsAggregator             │
│  - PaymentGatewayService               │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  Automation Layer (Flow)                │
│  - Process New Donation                 │
│  - Send Thank You Email                 │
│  - Process Recurring Donations          │
│  - Update Campaign Statistics           │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  Data Layer (Objects)                   │
│  - Contacts, Accounts, Opportunities    │
│  - Campaigns, Custom Objects            │
└─────────────────────────────────────────┘
```

## Implementation Timeline

Total: **15 weeks to production launch**

| Phase | Duration | Focus |
|-------|----------|-------|
| 1. Foundation | 2 weeks | Data model, security |
| 2. Payment Integration | 2 weeks | Stripe integration |
| 3. Core Logic | 2 weeks | Donation processing |
| 4. Recurring Donations | 1 week | Scheduled processing |
| 5. Experience Cloud | 2 weeks | Public portal |
| 6. Peer-to-Peer | 2 weeks | P2P functionality |
| 7. Reporting | 1 week | Reports & dashboards |
| 8. Testing & QA | 2 weeks | Comprehensive testing |
| 9. Deployment | 1 week | Training & go-live |

## Technology Stack

| Component | Technology |
|-----------|------------|
| Frontend | Lightning Web Components (LWC) |
| Public Portal | Experience Cloud |
| Backend | Apex Classes |
| Automation | Flow Builder |
| Integration | REST API, HTTP Callout |
| Payment Gateway | Stripe |
| Security | Profiles, Permission Sets, Sharing Rules |
| Version Control | Git / GitHub |
| CI/CD | Salesforce CLI (SFDX) |

## Key Design Decisions

### Why Standard Objects?
We leverage Salesforce standard objects (Opportunity, Campaign, Contact) as the foundation because:
- Provides easy migration path to NPSP/Education Cloud packages if needed
- Familiar data model for Salesforce administrators
- Standard reporting and analytics capabilities
- Lower maintenance overhead

### Education Cloud Advancement Alignment
While NPSP is not installed, the data model follows Advancement principles:
- Opportunity as the core donation object
- Campaign-centric tracking
- Contact-based donor management
- Household/organizational giving support
- Proper relationship structure for reporting

### Payment Security
- PCI-compliant tokenization (no card storage)
- Platform Encryption for sensitive fields
- Payment gateway handles all card data
- Audit trail via Payment_Transaction__c object

## Security Model

### Organization-Wide Defaults
- Contact: **Private**
- Account: **Private**
- Opportunity: **Private**
- Campaign: **Public Read Only**
- Custom Objects: **Private** (except Campaign_Participant__c)

### Guest User Access
- Restricted Create access on Contact, Opportunity
- Read-only access to public campaigns
- No access to existing donor data
- Strict field-level security

### Internal Users
- Role-based access via Profiles
- Enhanced access via Permission Sets
- Sharing rules for campaign-based access

## Prerequisites

### Required Salesforce Features
- Experience Cloud (for public portal)
- Platform Encryption (recommended for payment tokens)
- Email Services
- API access

### External Services
- Payment gateway account (Stripe recommended)
- Email service (Salesforce native or external)

## Getting Started

1. **Review Documentation**
   ```bash
   # Read the architecture overview
   cat docs/architecture-overview.md
   ```

2. **Set Up Local Development**
   ```bash
   # Clone repository
   git clone https://github.com/j-labbe/sf-ai-org.git
   cd sf-ai-org

   # Authenticate to org
   sf org login web --alias ai-dev
   ```

3. **Follow Implementation Guide**
   - See [docs/implementation-guide.md](docs/implementation-guide.md)
   - Follow phase-by-phase instructions
   - Deploy metadata incrementally

## Testing

### Unit Tests
```bash
# Run all tests
sf apex run test --test-level RunLocalTests --target-org ai-dev

# Check code coverage (must be >85%)
sf apex get test --code-coverage --target-org ai-dev
```

### Integration Tests
- See testing checklist in implementation guide
- Verify end-to-end workflows
- Test guest user access
- Validate payment processing (test mode)

## Deployment

### Sandbox Deployment
```bash
# Deploy to sandbox
sf project deploy start --source-dir force-app --target-org sandbox

# Validate deployment
sf project deploy validate --source-dir force-app --test-level RunLocalTests
```

### Production Deployment
```bash
# Validate first
sf project deploy validate --source-dir force-app --test-level RunLocalTests --target-org production

# Deploy
sf project deploy start --source-dir force-app --test-level RunLocalTests --target-org production
```

## Maintenance

### Regular Tasks
- Monitor recurring donation processing (daily)
- Review failed payment transactions (daily)
- Generate donor reports (weekly)
- Backup data (weekly)
- Review campaign performance (weekly)

### Quarterly Tasks
- Review and update payment gateway API keys
- Audit permission sets and profiles
- Review data quality (duplicates, incomplete records)
- Archive old campaigns
- Performance optimization review

## Support & Resources

### Salesforce Documentation
- [Lightning Web Components Guide](https://developer.salesforce.com/docs/component-library/documentation/en/lwc)
- [Apex Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
- [Experience Cloud Guide](https://help.salesforce.com/s/articleView?id=sf.networks_overview.htm)

### Payment Gateway
- [Stripe API Documentation](https://stripe.com/docs/api)
- [Stripe Testing Guide](https://stripe.com/docs/testing)

### Community
- [Salesforce Stack Exchange](https://salesforce.stackexchange.com/)
- [Trailblazer Community](https://trailblazers.salesforce.com/)

## Future Enhancements (Phase 2)

### Planned Features
- Mobile app for donation management
- SMS notifications
- Apple Pay / Google Pay support
- Cryptocurrency donations
- AI-powered suggested amounts
- Accounting system integration (QuickBooks, Xero)
- Multi-currency support
- Multi-language support
- PDF tax receipt generation
- Matching gift automation
- Pledge management
- Grant tracking

## Contributing

This is an internal project for the organization. For questions or issues:
1. Review documentation in `/docs` folder
2. Check Salesforce org for current implementation status
3. Contact project administrator

## License

Proprietary - Internal use only

## Authors

- Salesforce Solutions Architect
- Implementation Team

## Changelog

### Version 1.0 (2025-11-05)
- Initial architecture design
- Complete documentation
- Implementation guide created
- Data model specifications finalized

---

**Last Updated**: 2025-11-05
**Status**: Architecture Complete - Ready for Implementation
