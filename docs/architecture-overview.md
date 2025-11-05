# Peer-to-Peer Donation Management Solution Architecture

## Executive Summary

This document outlines the comprehensive architecture for implementing a peer-to-peer donation management solution in Salesforce, following Education Cloud Advancement best practices. The solution leverages standard Salesforce objects (Campaign, Opportunity, Contact, Account) to maintain simplicity while providing robust donation tracking, campaign management, and public-facing portal capabilities.

## Table of Contents

1. [Org State Analysis](#org-state-analysis)
2. [Data Model Design](#data-model-design)
3. [Architecture Overview](#architecture-overview)
4. [Process Flows](#process-flows)
5. [Technical Specifications](#technical-specifications)
6. [Security Model](#security-model)
7. [Best Practices & Recommendations](#best-practices--recommendations)
8. [Implementation Roadmap](#implementation-roadmap)

---

## Org State Analysis

### Current Environment

- **Org Edition**: Developer Edition (API v65.0 - Winter '25)
- **Instance**: eigenx29-dev-ed.develop.my.salesforce.com
- **API Limits**: 15,000 daily API requests, 14,998 remaining
- **Storage**: 5 MB Data Storage, 20 MB File Storage
- **Installed Packages**: None (no NPSP, EDA, or Education Cloud packages detected)

### Existing Objects

The org has standard Salesforce objects with sample data:

- **Campaign**: 4 existing campaigns (Webinar, Conference, Direct Mail, Trade Show)
- **Opportunity**: Standard object with custom fields (CurrentGenerators__c, DeliveryInstallationStatus__c, etc.)
- **Contact**: Standard object with sample contacts
- **Account**: Standard object (no Household record types detected)
- **CampaignMember**: Standard junction object for Campaign-Contact relationships

### Key Findings

1. **No NPSP/Education Cloud**: The org does NOT have Nonprofit Success Pack (NPSP) or Education Data Architecture (EDA) installed
2. **Custom Objects**: Only 2 custom objects exist (ScorecardMetric, ShiftWorkTopic) - no donation-specific objects
3. **No Record Types**: No Account or Campaign record types are configured
4. **No Experience Cloud Sites**: Network object queries indicate no active Digital Experience sites
5. **Standard Campaign Infrastructure**: Existing Campaign object can be leveraged for donation campaigns

### Architecture Decision

Since NPSP/EDA is NOT installed and the requirement is to follow "Education Cloud Advancement model," we will:

1. **Build a custom solution** that follows Advancement best practices using standard objects
2. **Use Opportunity object** as the core donation record (aligned with how NPSP handles donations)
3. **Create custom fields** to extend standard objects for donation-specific needs
4. **Implement proper data model** that mirrors the Advancement/NPSP pattern without requiring package installation

---

## Data Model Design

### Philosophy: Standard Object Leverage

Following Education Cloud Advancement principles, we'll use Salesforce standard objects as the foundation, extended with custom fields and custom objects only where necessary. This approach provides:

- Easy migration path to NPSP/Education Cloud in the future
- Familiar data model for Salesforce administrators
- Standard reporting and analytics capabilities
- Lower technical debt

### Core Objects

#### 1. Contact (Standard Object)

**Purpose**: Represents individual donors

**Custom Fields to Add**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Donor_Type__c` | Donor Type | Picklist | Individual, Organization, Foundation |
| `Total_Lifetime_Donations__c` | Total Lifetime Donations | Currency | Rollup sum of all donations |
| `Total_Donation_Count__c` | Total Donation Count | Number | Count of all donations |
| `First_Donation_Date__c` | First Donation Date | Date | Date of first donation |
| `Last_Donation_Date__c` | Last Donation Date | Date | Date of most recent donation |
| `Largest_Donation_Amount__c` | Largest Single Donation | Currency | Highest single donation amount |
| `Average_Donation_Amount__c` | Average Donation Amount | Currency | Average donation amount |
| `Preferred_Communication_Channel__c` | Preferred Communication | Picklist | Email, Phone, Mail |
| `Opt_In_Tax_Receipt__c` | Opt-in Tax Receipt | Checkbox | Donor wants tax receipts |
| `Anonymous_Donor__c` | Anonymous Donor | Checkbox | Hide from public donor lists |

**Relationships**:
- Standard: AccountId (many-to-one with Account for households/organizations)
- Via CampaignMember: Many-to-many with Campaign
- Via OpportunityContactRole: Many-to-many with Opportunity

#### 2. Account (Standard Object)

**Purpose**: Represents household giving or organizational donors

**Record Types to Create**:
- `Household_Account` - For family/household giving
- `Organization_Account` - For corporate/foundation giving

**Custom Fields to Add**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Household_Total_Donations__c` | Household Total Donations | Currency | Rollup sum of all household donations |
| `Household_Donation_Count__c` | Household Donation Count | Number | Count of household donations |
| `Organization_Type__c` | Organization Type | Picklist | Corporate, Foundation, Government, etc. |
| `Matching_Gift_Eligible__c` | Matching Gift Eligible | Checkbox | Org provides matching gifts |
| `Matching_Gift_Percentage__c` | Matching Gift % | Percent | Matching gift percentage |
| `Anonymous_Organization__c` | Anonymous Organization | Checkbox | Hide from public donor lists |

#### 3. Opportunity (Standard Object - CORE DONATION OBJECT)

**Purpose**: Represents individual donations (one-time or recurring installments)

**Record Types to Create**:
- `One_Time_Donation` - Single donations
- `Recurring_Donation` - Individual recurring donation installments
- `Peer_to_Peer_Donation` - P2P campaign donations

**Custom Fields to Add**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Donation_Type__c` | Donation Type | Picklist | One-Time, Recurring, Peer-to-Peer, Matching Gift |
| `Payment_Method__c` | Payment Method | Picklist | Credit Card, ACH, Check, Cash, Wire Transfer |
| `Payment_Status__c` | Payment Status | Picklist | Pending, Processing, Completed, Failed, Refunded |
| `Payment_Gateway_Transaction_ID__c` | Transaction ID | Text(100) | External payment processor transaction ID |
| `Payment_Gateway__c` | Payment Gateway | Picklist | Stripe, PayPal, Square, Manual |
| `Donation_Date__c` | Donation Date | Date | Date donation was made (may differ from CloseDate) |
| `Is_Anonymous__c` | Anonymous Donation | Checkbox | Hide donor from public lists |
| `Tribute_Type__c` | Tribute Type | Picklist | In Honor Of, In Memory Of, None |
| `Tribute_Name__c` | Tribute Name | Text(255) | Name of person being honored |
| `Tax_Receipt_Sent__c` | Tax Receipt Sent | Checkbox | Tax receipt issued |
| `Tax_Receipt_Date__c` | Tax Receipt Date | Date | Date receipt was sent |
| `Tax_Deductible_Amount__c` | Tax Deductible Amount | Currency | Amount eligible for tax deduction |
| `Donor_Comments__c` | Donor Comments | Long Text | Comments from donor |
| `Campaign_Participant__c` | Campaign Participant | Lookup(Contact) | P2P fundraiser (if applicable) |
| `Parent_Recurring_Donation__c` | Parent Recurring Donation | Lookup(Recurring_Donation__c) | Links to recurring schedule |

**Standard Field Usage**:
- `Amount` - Donation amount
- `CloseDate` - Date donation closed/processed
- `StageName` - Pledge, Committed, Received, Declined
- `CampaignId` - Associated campaign
- `ContactId` - Primary donor contact
- `AccountId` - Associated household/organization
- `Type` - Can store donation context

**Stage Values**:
- `Pledge` - Donor committed but not yet received
- `Committed` - Payment processing initiated
- `Received` - Payment completed successfully
- `Declined` - Payment failed or donation declined

#### 4. Campaign (Standard Object)

**Purpose**: Represents fundraising campaigns (including peer-to-peer)

**Record Types to Create**:
- `General_Fundraising` - Standard fundraising campaigns
- `Peer_to_Peer_Campaign` - P2P campaigns with individual fundraisers
- `Annual_Fund` - Annual giving campaigns
- `Event_Fundraising` - Event-based fundraising

**Custom Fields to Add**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Goal_Amount__c` | Fundraising Goal | Currency | Campaign monetary goal |
| `Goal_Donor_Count__c` | Donor Count Goal | Number | Target number of donors |
| `Total_Raised__c` | Total Raised | Currency | Rollup sum of associated donations |
| `Donation_Count__c` | Donation Count | Number | Count of associated donations |
| `Unique_Donor_Count__c` | Unique Donors | Number | Count of unique donors |
| `Percent_to_Goal__c` | % to Goal | Percent | Calculated: Total Raised / Goal Amount |
| `Campaign_Start_Date__c` | Campaign Start Date | Date | Campaign start |
| `Campaign_End_Date__c` | Campaign End Date | Date | Campaign end |
| `Public_Portal_Enabled__c` | Public Portal Enabled | Checkbox | Enable public donation page |
| `Public_Portal_URL__c` | Public Portal URL | URL | External URL to campaign page |
| `Show_Donor_List__c` | Show Donor List | Checkbox | Display donors publicly |
| `Show_Leaderboard__c` | Show Leaderboard | Checkbox | Display top donors/fundraisers |
| `Min_Donation_Amount__c` | Minimum Donation | Currency | Minimum donation amount |
| `Suggested_Donation_Amounts__c` | Suggested Amounts | Text(255) | Comma-separated amounts |
| `Enable_Recurring_Donations__c` | Enable Recurring | Checkbox | Allow recurring donations |
| `Campaign_Hero_Image_URL__c` | Hero Image URL | URL | Campaign banner image |
| `Campaign_Story__c` | Campaign Story | Long Text(Rich) | Campaign description/story |
| `Thank_You_Message__c` | Thank You Message | Long Text | Message shown after donation |

**Standard Field Usage**:
- `Name` - Campaign name
- `Status` - Planned, In Progress, Completed, Aborted
- `Type` - Campaign type
- `Description` - Campaign description
- `StartDate` / `EndDate` - Campaign dates
- `ParentId` - For hierarchical campaigns (P2P campaigns under parent)

### Custom Objects

#### 5. Recurring_Donation__c (Custom Object)

**Purpose**: Manages recurring donation schedules

**Fields**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Name` | Recurring Donation Name | Auto-Number | RD-{000000} |
| `Contact__c` | Donor | Lookup(Contact) | Required |
| `Account__c` | Household/Organization | Lookup(Account) | Optional |
| `Campaign__c` | Campaign | Lookup(Campaign) | Associated campaign |
| `Recurring_Amount__c` | Recurring Amount | Currency | Donation amount per installment |
| `Recurring_Frequency__c` | Frequency | Picklist | Monthly, Quarterly, Annual |
| `Day_of_Month__c` | Day of Month | Number | Day of month to process (1-31) |
| `Start_Date__c` | Start Date | Date | First installment date |
| `End_Date__c` | End Date | Date | Last installment date (optional) |
| `Status__c` | Status | Picklist | Active, Paused, Cancelled, Completed |
| `Payment_Method__c` | Payment Method | Picklist | Credit Card, ACH |
| `Payment_Token__c` | Payment Token | Text(255, Encrypted) | Encrypted payment method token |
| `Payment_Gateway__c` | Payment Gateway | Picklist | Stripe, PayPal, etc. |
| `Next_Installment_Date__c` | Next Installment Date | Date | Next scheduled donation |
| `Total_Installments_Processed__c` | Installments Processed | Number | Count of successful installments |
| `Total_Amount_Processed__c` | Total Amount Processed | Currency | Rollup sum of installments |
| `Last_Installment_Date__c` | Last Installment Date | Date | Date of last processed installment |
| `Failed_Installment_Count__c` | Failed Installments | Number | Count of failed payments |

#### 6. Campaign_Participant__c (Custom Object)

**Purpose**: Tracks peer-to-peer fundraisers for campaigns

**Fields**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Name` | Participant Name | Text(255) | Auto-populated from Contact |
| `Campaign__c` | Campaign | Master-Detail(Campaign) | Required |
| `Participant_Contact__c` | Participant | Lookup(Contact) | Required |
| `Fundraising_Goal__c` | Fundraising Goal | Currency | Individual goal |
| `Total_Raised__c` | Total Raised | Currency | Rollup sum of donations |
| `Donation_Count__c` | Donation Count | Number | Count of donations |
| `Unique_Donor_Count__c` | Unique Donors | Number | Count of unique donors |
| `Percent_to_Goal__c` | % to Goal | Percent | Calculated field |
| `Participant_Status__c` | Status | Picklist | Active, Inactive, Withdrawn |
| `Registration_Date__c` | Registration Date | Date | Date participant registered |
| `Personal_Page_URL__c` | Personal Page URL | URL | P2P fundraising page URL |
| `Personal_Message__c` | Personal Message | Long Text | Participant's message |
| `Personal_Image_URL__c` | Personal Image | URL | Participant photo |
| `Leaderboard_Rank__c` | Leaderboard Rank | Number | Calculated rank |

#### 7. Payment_Transaction__c (Custom Object)

**Purpose**: Audit trail for payment processing

**Fields**:

| Field API Name | Label | Type | Purpose |
|----------------|-------|------|---------|
| `Name` | Transaction Number | Auto-Number | TXN-{000000} |
| `Opportunity__c` | Donation | Lookup(Opportunity) | Associated donation |
| `Transaction_Date__c` | Transaction Date | DateTime | When transaction occurred |
| `Transaction_Type__c` | Transaction Type | Picklist | Charge, Refund, Failed Charge |
| `Amount__c` | Amount | Currency | Transaction amount |
| `Payment_Gateway__c` | Payment Gateway | Picklist | Stripe, PayPal, etc. |
| `Gateway_Transaction_ID__c` | Gateway Transaction ID | Text(100) | External transaction ID |
| `Gateway_Status__c` | Gateway Status | Picklist | Success, Failed, Pending |
| `Gateway_Response__c` | Gateway Response | Long Text | Full response from gateway |
| `Error_Message__c` | Error Message | Text(255) | Error if failed |
| `Payment_Method__c` | Payment Method | Picklist | Credit Card, ACH, etc. |
| `Card_Last_Four__c` | Card Last 4 Digits | Text(4) | Last 4 of card number |
| `Card_Type__c` | Card Type | Picklist | Visa, Mastercard, Amex, etc. |

### Data Model Diagram

```mermaid
erDiagram
    Contact ||--o{ Opportunity : "makes donations"
    Account ||--o{ Contact : "contains"
    Account ||--o{ Opportunity : "household donations"
    Campaign ||--o{ Opportunity : "tracks"
    Campaign ||--o{ CampaignMember : "has members"
    Contact ||--o{ CampaignMember : "is member of"
    Campaign ||--o{ Campaign_Participant__c : "has participants"
    Contact ||--o{ Campaign_Participant__c : "is participant"
    Opportunity }o--|| Campaign_Participant__c : "credited to"
    Recurring_Donation__c ||--o{ Opportunity : "generates"
    Contact ||--o{ Recurring_Donation__c : "has schedule"
    Opportunity ||--o{ Payment_Transaction__c : "has transactions"

    Contact {
        string FirstName
        string LastName
        string Email
        string Phone
        currency Total_Lifetime_Donations__c
        number Total_Donation_Count__c
        date First_Donation_Date__c
        boolean Anonymous_Donor__c
    }

    Account {
        string Name
        string RecordType
        currency Household_Total_Donations__c
        boolean Matching_Gift_Eligible__c
    }

    Opportunity {
        string Name
        currency Amount
        date CloseDate
        string StageName
        string Donation_Type__c
        string Payment_Status__c
        string Payment_Method__c
        lookup Campaign_Participant__c
        lookup Parent_Recurring_Donation__c
    }

    Campaign {
        string Name
        string Type
        date StartDate
        date EndDate
        currency Goal_Amount__c
        currency Total_Raised__c
        boolean Public_Portal_Enabled__c
        boolean Show_Donor_List__c
    }

    Campaign_Participant__c {
        masterdetail Campaign__c
        lookup Participant_Contact__c
        currency Fundraising_Goal__c
        currency Total_Raised__c
        string Personal_Page_URL__c
    }

    Recurring_Donation__c {
        lookup Contact__c
        lookup Campaign__c
        currency Recurring_Amount__c
        string Recurring_Frequency__c
        date Next_Installment_Date__c
        string Status__c
    }

    Payment_Transaction__c {
        lookup Opportunity__c
        datetime Transaction_Date__c
        currency Amount__c
        string Gateway_Transaction_ID__c
        string Gateway_Status__c
    }
```

### Relationship Summary

| Parent Object | Child Object | Relationship Type | Purpose |
|---------------|--------------|-------------------|---------|
| Contact | Opportunity | Lookup | Primary donor |
| Account | Opportunity | Lookup | Household/org giving |
| Campaign | Opportunity | Lookup | Campaign tracking |
| Campaign | Campaign_Participant__c | Master-Detail | P2P participants |
| Contact | Campaign_Participant__c | Lookup | Participant identity |
| Campaign_Participant__c | Opportunity | Lookup (via custom field) | P2P attribution |
| Recurring_Donation__c | Opportunity | Lookup (via custom field) | Recurring installments |
| Opportunity | Payment_Transaction__c | Lookup | Payment audit trail |
| Contact | Recurring_Donation__c | Lookup | Recurring schedule |

---

## Architecture Overview

### System Components

```mermaid
graph TB
    subgraph "Public Layer - Experience Cloud"
        A[Public Donation Portal LWC]
        B[Campaign Detail Portal LWC]
        C[P2P Fundraiser Portal LWC]
        D[Guest User]
    end

    subgraph "Integration Layer"
        E[Payment Gateway Integration]
        F[Apex REST Services]
        G[Email Service Integration]
    end

    subgraph "Business Logic Layer"
        H[DonationService Apex Class]
        I[RecurringDonationProcessor]
        J[CampaignStatsAggregator]
        K[PaymentGatewayService]
    end

    subgraph "Automation Layer"
        L[Flow: Process New Donation]
        M[Flow: Send Thank You Email]
        N[Scheduled: Recurring Donations]
        O[Trigger: Update Campaign Stats]
    end

    subgraph "Data Layer"
        P[(Contact)]
        Q[(Opportunity)]
        R[(Campaign)]
        S[(Recurring_Donation__c)]
        T[(Campaign_Participant__c)]
        U[(Payment_Transaction__c)]
    end

    A --> F
    B --> F
    C --> F
    D --> A
    D --> B
    D --> C

    F --> H
    F --> K
    H --> E
    K --> E

    H --> Q
    I --> S
    I --> Q
    J --> R

    L --> H
    M --> G
    N --> I
    O --> J

    H --> P
    H --> Q
    H --> R
    I --> S
    J --> T

    Q --> U
```

### Component Descriptions

#### 1. Public Layer - Experience Cloud Site

**Purpose**: Provides unauthenticated public access for donation submission and campaign viewing

**Components**:
- **Public Donation Portal**: Lightning Web Component for submitting donations
- **Campaign Detail Portal**: Shows campaign progress, donor list, leaderboard
- **P2P Fundraiser Portal**: Individual fundraiser pages with personal goals

**Technology**:
- Experience Cloud (Digital Experience)
- Lightning Web Components
- Guest User Profile with restricted access

#### 2. Integration Layer

**Purpose**: Handles external system integration and API access

**Components**:
- **Payment Gateway Integration**: Stripe/PayPal/Square integration for payment processing
- **Apex REST Services**: Custom REST endpoints for donation submission
- **Email Service Integration**: Transactional emails for receipts and thank you messages

**Technology**:
- Apex REST (@RestResource)
- HTTP Callout
- Salesforce Email Services

#### 3. Business Logic Layer

**Purpose**: Core application logic for donation processing

**Components**:
- **DonationService**: Main service for creating and processing donations
- **RecurringDonationProcessor**: Batch/scheduled processing of recurring donations
- **CampaignStatsAggregator**: Aggregates campaign metrics and leaderboards
- **PaymentGatewayService**: Abstraction layer for payment processor integration

**Technology**:
- Apex Classes
- Batch Apex
- Queueable Apex
- Platform Events (for async processing)

#### 4. Automation Layer

**Purpose**: Declarative automation for common processes

**Components**:
- **Flow: Process New Donation**: Orchestrates donation creation workflow
- **Flow: Send Thank You Email**: Automated thank you and receipt emails
- **Scheduled Flow: Process Recurring Donations**: Daily recurring donation processing
- **Record-Triggered Flow: Update Campaign Stats**: Real-time campaign metric updates

**Technology**:
- Flow Builder
- Scheduled Flows
- Record-Triggered Flows
- Approval Processes

#### 5. Data Layer

**Purpose**: Persistent storage of all donation and campaign data

**Components**: All standard and custom objects defined in Data Model section

### Integration Patterns

#### Payment Gateway Integration

```mermaid
sequenceDiagram
    participant User
    participant Portal
    participant PaymentGateway
    participant DonationService
    participant Opportunity
    participant PaymentTransaction

    User->>Portal: Submit Donation Form
    Portal->>PaymentGateway: Tokenize Payment Method
    PaymentGateway-->>Portal: Return Payment Token
    Portal->>DonationService: createDonation(donorInfo, token)
    DonationService->>PaymentGateway: Process Payment
    PaymentGateway-->>DonationService: Payment Result
    DonationService->>Opportunity: Create/Update Opportunity
    DonationService->>PaymentTransaction: Log Transaction
    DonationService->>Portal: Return Success/Failure
    Portal->>User: Show Confirmation/Error
```

#### Recurring Donation Processing

```mermaid
sequenceDiagram
    participant Scheduler
    participant RecurringProcessor
    participant RecurringDonation
    participant PaymentGateway
    participant Opportunity

    Scheduler->>RecurringProcessor: Daily Execution
    RecurringProcessor->>RecurringDonation: Query Due Donations
    loop Each Recurring Donation
        RecurringProcessor->>PaymentGateway: Process Payment
        alt Payment Success
            PaymentGateway-->>RecurringProcessor: Success
            RecurringProcessor->>Opportunity: Create Installment
            RecurringProcessor->>RecurringDonation: Update Next Date
        else Payment Failure
            PaymentGateway-->>RecurringProcessor: Failure
            RecurringProcessor->>RecurringDonation: Increment Fail Count
            RecurringProcessor->>RecurringProcessor: Send Failure Email
        end
    end
```

### Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Frontend** | Lightning Web Components | Public portal UI |
| **Frontend** | Experience Cloud | Public site hosting |
| **Backend** | Apex Classes | Business logic |
| **Backend** | Apex Triggers | Event-driven processing |
| **Integration** | REST API (Apex @RestResource) | Custom endpoints |
| **Integration** | HTTP Callout | Payment gateway integration |
| **Automation** | Flow Builder | Declarative processes |
| **Automation** | Scheduled Apex/Flow | Recurring processing |
| **Storage** | Standard Objects | Core data |
| **Storage** | Custom Objects | Extended functionality |
| **Security** | Profiles | User permissions |
| **Security** | Permission Sets | Granular access |
| **Security** | Sharing Rules | Record-level sharing |

---

## Process Flows

### 1. One-Time Donation Submission Flow

```mermaid
flowchart TD
    A[User Opens Donation Portal] --> B{User Authenticated?}
    B -->|No| C[Guest User Access]
    B -->|Yes| D[Authenticated User]

    C --> E[Fill Donation Form]
    D --> E

    E --> F[Enter Payment Information]
    F --> G[Tokenize Payment]
    G --> H{Token Valid?}

    H -->|No| I[Show Error]
    I --> F

    H -->|Yes| J[Submit to DonationService]
    J --> K[Process Payment via Gateway]
    K --> L{Payment Success?}

    L -->|No| M[Create Failed Opportunity]
    M --> N[Log Failed Transaction]
    N --> O[Send Failure Email]
    O --> P[Show Error to User]

    L -->|Yes| Q[Create/Update Contact]
    Q --> R[Create Successful Opportunity]
    R --> S[Log Transaction]
    S --> T[Create CampaignMember if new]
    T --> U[Update Campaign Stats]
    U --> V[Send Thank You Email]
    V --> W{Tax Receipt Requested?}

    W -->|Yes| X[Generate Tax Receipt]
    W -->|No| Y[Show Success Page]
    X --> Y
```

### 2. Recurring Donation Setup Flow

```mermaid
flowchart TD
    A[User Selects Recurring Option] --> B[Enter Recurring Details]
    B --> C[Frequency: Monthly/Quarterly/Annual]
    C --> D[Start Date Selection]
    D --> E[End Date Optional]
    E --> F[Enter Payment Information]
    F --> G[Create Secure Payment Token]

    G --> H{Token Created?}
    H -->|No| I[Show Error]
    I --> F

    H -->|Yes| J[Create Recurring_Donation__c]
    J --> K[Set Status = Active]
    K --> L{Process First Installment?}

    L -->|Yes| M[Create First Opportunity]
    M --> N[Process Payment]
    N --> O{Payment Success?}

    O -->|No| P[Update Failed Count]
    P --> Q[Send Failure Notification]

    O -->|Yes| R[Update Last Installment Date]
    R --> S[Calculate Next Installment Date]

    L -->|No| S
    S --> T[Send Confirmation Email]
    T --> U[Show Success Page]
```

### 3. Peer-to-Peer Campaign Flow

```mermaid
flowchart TD
    A[User Registers as Participant] --> B{Authenticated?}
    B -->|No| C[Create Account/Login]
    C --> D[Complete Registration]
    B -->|Yes| D

    D --> E[Select Campaign]
    E --> F[Set Personal Goal]
    F --> G[Write Personal Message]
    G --> H[Upload Photo Optional]
    H --> I[Create Campaign_Participant__c]

    I --> J[Generate Personal Page URL]
    J --> K[Create CampaignMember]
    K --> L[Send Welcome Email]
    L --> M[Participant Shares URL]

    M --> N[Donors Visit Personal Page]
    N --> O[Donors Submit Donations]
    O --> P[Process Donation]

    P --> Q[Link Opportunity to Participant]
    Q --> R[Update Participant Stats]
    R --> S[Update Campaign Stats]
    S --> T[Update Leaderboard Rank]

    T --> U{Goal Reached?}
    U -->|Yes| V[Send Congratulations Email]
    U -->|No| W[Send Progress Update]

    V --> X[Continue Accepting Donations]
    W --> X
```

### 4. Campaign Portal Data Flow

```mermaid
flowchart TD
    A[User Visits Campaign Portal] --> B[Load Campaign Data]
    B --> C[Query Campaign Record]
    C --> D[Aggregate Donation Data]

    D --> E[Calculate Total Raised]
    E --> F[Calculate Donation Count]
    F --> G[Calculate Unique Donors]
    G --> H[Calculate % to Goal]

    H --> I{Show Donor List?}
    I -->|Yes| J[Query Non-Anonymous Donations]
    J --> K[Format Donor List]
    K --> L[Apply Privacy Rules]

    I -->|No| M{Show Leaderboard?}
    L --> M

    M -->|Yes| N[Query Top Donors/Participants]
    N --> O[Filter Anonymous]
    O --> P[Sort by Amount]
    P --> Q[Take Top 10]

    M -->|No| R[Display Campaign Info]
    Q --> R

    R --> S[Render Progress Bar]
    S --> T[Render Donation Stats]
    T --> U[Render Donor/Participant Lists]
    U --> V{User Wants to Donate?}

    V -->|Yes| W[Navigate to Donation Form]
    V -->|No| X[Continue Browsing]
```

### 5. Daily Recurring Donation Processing

```mermaid
flowchart TD
    A[Scheduled Job Runs Daily] --> B[Query Active Recurring Donations]
    B --> C{Next Date <= Today?}

    C -->|No| D[End Processing]

    C -->|Yes| E[Group by Payment Gateway]
    E --> F[Process in Batches of 200]

    F --> G[Retrieve Payment Token]
    G --> H{Token Valid?}

    H -->|No| I[Mark as Failed]
    I --> J[Increment Fail Count]
    J --> K{Fail Count > 3?}

    K -->|Yes| L[Set Status = Paused]
    L --> M[Send Critical Alert]

    K -->|No| N[Send Payment Failure Email]
    N --> O[Calculate Next Retry Date]

    H -->|Yes| P[Call Payment Gateway]
    P --> Q{Payment Success?}

    Q -->|No| I

    Q -->|Yes| R[Create Opportunity]
    R --> S[Set Stage = Received]
    S --> T[Log Payment Transaction]
    T --> U[Reset Fail Count]
    U --> V[Update Last Installment Date]
    V --> W[Calculate Next Installment Date]
    W --> X[Send Receipt Email]
    X --> Y[Update Campaign Stats if linked]

    Y --> Z{More Records?}
    Z -->|Yes| F
    Z -->|No| AA[Send Summary Report]

    M --> Z
    O --> Z
```

### 6. Campaign Statistics Update Flow

```mermaid
flowchart TD
    A[Opportunity Created/Updated] --> B{Related to Campaign?}
    B -->|No| C[End]

    B -->|Yes| D{Stage = Received?}
    D -->|No| C

    D -->|Yes| E[Update Campaign Rollup Fields]
    E --> F[Calculate Total Raised]
    F --> G[Calculate Donation Count]
    G --> H[Calculate Unique Donors]

    H --> I{P2P Campaign?}
    I -->|Yes| J{Linked to Participant?}

    J -->|Yes| K[Update Participant Stats]
    K --> L[Calculate Participant Total]
    L --> M[Calculate Participant % to Goal]
    M --> N[Update Leaderboard Rankings]

    J -->|No| O[End]
    I -->|No| O
    N --> O
```

---

## Technical Specifications

### Custom Metadata Types

To support multi-gateway configuration and extensibility:

#### Payment_Gateway_Config__mdt

| Field | Type | Purpose |
|-------|------|---------|
| Gateway_Name__c | Text(100) | Gateway identifier (Stripe, PayPal, etc.) |
| API_Key__c | Text(255) | Encrypted API key |
| API_Secret__c | Text(255) | Encrypted API secret |
| Endpoint_URL__c | URL | API endpoint |
| Is_Active__c | Checkbox | Enable/disable gateway |
| Default_Gateway__c | Checkbox | Default selection |
| Supported_Methods__c | Text(255) | Comma-separated: Credit Card, ACH, etc. |
| Webhook_Secret__c | Text(255) | For webhook verification |

#### Campaign_Portal_Config__mdt

| Field | Type | Purpose |
|-------|------|---------|
| Portal_Name__c | Text(100) | Configuration name |
| Show_Progress_Bar__c | Checkbox | Display progress bar |
| Show_Donor_Count__c | Checkbox | Display donor count |
| Show_Recent_Donations__c | Checkbox | Show recent donation feed |
| Leaderboard_Size__c | Number | Number of leaders to show |
| Default_Anonymous__c | Checkbox | Default anonymous checkbox state |
| Min_Leaderboard_Amount__c | Currency | Min amount to appear on leaderboard |

### Custom Settings

#### Donation_Settings__c (Hierarchy Custom Setting)

| Field | Type | Purpose |
|-------|------|---------|
| Default_Currency__c | Picklist | Organization default currency |
| Tax_Deductible_Percentage__c | Percent | % of donation tax deductible |
| Auto_Send_Receipt__c | Checkbox | Automatically send receipts |
| Receipt_Email_Template__c | Text(255) | Email template ID |
| Thank_You_Email_Template__c | Text(255) | Thank you template ID |
| Failed_Payment_Email_Template__c | Text(255) | Failed payment template |
| Recurring_Retry_Count__c | Number | Max retry attempts |
| Recurring_Retry_Interval_Days__c | Number | Days between retries |

### Apex Classes

#### 1. DonationService.cls

**Purpose**: Core service for donation creation and processing

```apex
public with sharing class DonationService {
    public static DonationResult createDonation(DonationRequest request) { }
    public static void processDonation(Id opportunityId) { }
    public static void sendThankYouEmail(Id opportunityId) { }
    public static void generateTaxReceipt(Id opportunityId) { }
    private static Contact createOrUpdateContact(DonationRequest request) { }
    private static Account createOrUpdateHousehold(Contact con) { }
    private static Opportunity createOpportunity(DonationRequest request, Contact con) { }
    private static void updateCampaignStats(Id campaignId) { }
}
```

#### 2. PaymentGatewayService.cls

**Purpose**: Abstract interface for payment gateway integration

```apex
public interface PaymentGatewayService {
    PaymentResult processPayment(PaymentRequest request);
    String tokenizePaymentMethod(PaymentMethod method);
    RefundResult refundPayment(String transactionId, Decimal amount);
}

public class StripeGatewayService implements PaymentGatewayService { }
public class PayPalGatewayService implements PaymentGatewayService { }
```

#### 3. RecurringDonationProcessor.cls

**Purpose**: Batch class for processing recurring donations

```apex
public class RecurringDonationProcessor implements Database.Batchable<sObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) { }
    public void execute(Database.BatchableContext bc, List<Recurring_Donation__c> scope) { }
    public void finish(Database.BatchableContext bc) { }
}
```

#### 4. CampaignStatsAggregator.cls

**Purpose**: Aggregates campaign statistics and updates rollup fields

```apex
public class CampaignStatsAggregator {
    public static void updateCampaignStats(Set<Id> campaignIds) { }
    public static void updateParticipantStats(Set<Id> participantIds) { }
    public static List<LeaderboardEntry> getTopDonors(Id campaignId, Integer limit) { }
    public static List<LeaderboardEntry> getTopParticipants(Id campaignId, Integer limit) { }
}
```

#### 5. DonationController.cls

**Purpose**: Aura-enabled controller for LWC components

```apex
public with sharing class DonationController {
    @AuraEnabled
    public static Campaign getCampaignDetails(Id campaignId) { }

    @AuraEnabled
    public static Map<String, Object> getCampaignStats(Id campaignId) { }

    @AuraEnabled
    public static List<DonorInfo> getRecentDonors(Id campaignId, Integer limitCount) { }

    @AuraEnabled
    public static List<LeaderboardEntry> getLeaderboard(Id campaignId, String leaderboardType) { }

    @AuraEnabled
    public static DonationResult submitDonation(DonationRequest request) { }

    @AuraEnabled
    public static List<Campaign_Participant__c> getCampaignParticipants(Id campaignId) { }
}
```

### Triggers

#### OpportunityTrigger.trigger

**Purpose**: Handle Opportunity events for donations

**Events**: before insert, before update, after insert, after update

**Logic**:
- Before Insert: Set default values, validate required fields
- Before Update: Validate stage changes, prevent deletion of received donations
- After Insert: Update campaign stats, create campaign member, send notifications
- After Update: Handle stage changes, update campaign stats, process receipts

**Handler**: OpportunityTriggerHandler.cls (following trigger framework pattern)

#### RecurringDonationTrigger.trigger

**Purpose**: Handle Recurring Donation events

**Events**: after insert, after update

**Logic**:
- Calculate next installment date
- Validate frequency and dates
- Update related opportunities when cancelled

### Lightning Web Components

#### 1. donationForm (LWC)

**Purpose**: Public donation submission form

**Properties**:
- `campaignId` - Associated campaign ID
- `participantId` - P2P participant ID (optional)
- `suggestedAmounts` - Pre-defined amount buttons
- `minAmount` - Minimum donation amount
- `enableRecurring` - Allow recurring donations

**Features**:
- Responsive design
- Amount selection (buttons or custom)
- Donor information form
- Payment method selection
- Anonymous donation checkbox
- Tribute/memorial options
- Recurring donation options
- Client-side validation
- Payment tokenization
- Real-time error handling

#### 2. campaignProgress (LWC)

**Purpose**: Display campaign progress and statistics

**Properties**:
- `campaignId` - Campaign to display
- `showProgressBar` - Display progress bar
- `showStats` - Display statistics
- `refreshInterval` - Auto-refresh interval (ms)

**Features**:
- Real-time progress bar
- Total raised vs goal
- Donation count
- Unique donor count
- Days remaining
- Percentage to goal

#### 3. donorList (LWC)

**Purpose**: Display recent donors (respecting privacy)

**Properties**:
- `campaignId` - Campaign ID
- `participantId` - Participant ID (for P2P)
- `limit` - Number of donors to show
- `showAmounts` - Display donation amounts
- `sortOrder` - Recent, Largest, Alphabetical

**Features**:
- Filter anonymous donors
- Pagination
- Responsive layout
- Avatar/initials display
- Donation amount (optional)
- Donation date

#### 4. leaderboard (LWC)

**Purpose**: Display top donors or participants

**Properties**:
- `campaignId` - Campaign ID
- `type` - 'donors' or 'participants'
- `limit` - Number to display (default 10)

**Features**:
- Ranking display
- Progress bars (for participants)
- Filter anonymous
- Responsive design
- Real-time updates

#### 5. participantProfile (LWC)

**Purpose**: P2P participant fundraising page

**Properties**:
- `participantId` - Campaign participant ID

**Features**:
- Participant photo/avatar
- Personal message
- Individual goal and progress
- Recent donors
- Share buttons (social media)
- Donation form integration

### Flows

#### 1. Process_New_Donation (Record-Triggered Flow)

**Object**: Opportunity
**Trigger**: After Save, Create or Update
**Entry Conditions**: RecordType = Donation AND Stage = 'Received'

**Actions**:
1. Decision: Is this a new donation or update?
2. If new: Create or Update Contact
3. Create Campaign Member (if not exists)
4. Update Campaign rollup fields
5. Decision: Send thank you email?
6. Send Email Alert
7. Decision: Generate tax receipt?
8. Create Task: Generate Tax Receipt

#### 2. Process_Recurring_Donations (Scheduled Flow)

**Schedule**: Daily at 2 AM

**Actions**:
1. Query Recurring_Donation__c WHERE Status = 'Active' AND Next_Installment_Date__c <= TODAY
2. Loop through records
3. Call Apex Action: RecurringDonationProcessor.processInstallment
4. Wait for response
5. Update Next_Installment_Date__c
6. Send email notification if failed

#### 3. Update_Campaign_Statistics (Record-Triggered Flow)

**Object**: Opportunity
**Trigger**: After Save, Create or Update
**Entry Conditions**: RecordType = Donation AND Stage = 'Received' AND CampaignId != null

**Actions**:
1. Get Campaign record
2. Get related Opportunities (all received donations)
3. Assignment: Calculate Total Raised (SUM)
4. Assignment: Calculate Donation Count (COUNT)
5. Assignment: Calculate Unique Donors (COUNT DISTINCT ContactId)
6. Assignment: Calculate % to Goal
7. Update Campaign record

#### 4. Campaign_Participant_Registration (Screen Flow)

**Purpose**: Allow users to register as P2P participants

**Screens**:
1. Welcome Screen
2. Campaign Selection
3. Set Fundraising Goal
4. Personal Message
5. Photo Upload
6. Confirmation

**Actions**:
- Create Campaign_Participant__c
- Create CampaignMember
- Generate personal page URL
- Send welcome email

### Reports & Dashboards

#### Reports Folder: Donations

1. **All Donations (Current Year)**
   - Type: Opportunities Report
   - Filters: RecordType = Donation, CloseDate = THIS_YEAR
   - Grouping: Month
   - Summary: SUM(Amount), COUNT(Id)

2. **Recurring Donations Status**
   - Type: Custom Report (Recurring_Donation__c)
   - Filters: Status = Active
   - Grouping: Status, Frequency
   - Summary: SUM(Recurring_Amount__c), COUNT

3. **Top Donors (Lifetime)**
   - Type: Contacts Report
   - Filters: Total_Lifetime_Donations__c > 0
   - Sort: Total_Lifetime_Donations__c DESC
   - Limit: 100

4. **Campaign Performance**
   - Type: Campaigns with Opportunities
   - Grouping: Campaign
   - Summary: SUM(Amount), COUNT(Opportunities), Unique Contacts
   - Formulas: % to Goal

5. **Failed Donations**
   - Type: Opportunities Report
   - Filters: RecordType = Donation, Payment_Status__c = Failed
   - Grouping: Month, Payment_Gateway__c
   - Summary: COUNT, SUM(Amount)

6. **Peer-to-Peer Performance**
   - Type: Custom Report (Campaign_Participant__c with Opportunities)
   - Grouping: Participant
   - Summary: SUM(Amount), COUNT(Opportunities)
   - Sort: Total Raised DESC

#### Dashboard: Donation Overview

**Components**:
1. Total Raised (Current Year) - Metric
2. Donation Count (Current Year) - Metric
3. Average Donation Amount - Metric
4. Donations by Month - Bar Chart
5. Top Campaigns - Horizontal Bar Chart
6. Top Donors - Table
7. Payment Method Distribution - Donut Chart
8. Recurring vs One-Time - Pie Chart

---

## Security Model

### Overview

The security model balances public access requirements (for donation submission) with data protection and privacy. We'll use a layered approach:

1. **Public (Guest) Access**: Minimal permissions for donation submission
2. **Internal Users**: Role-based access for staff
3. **Donors**: Community users can view their own donations
4. **Administrators**: Full access for nonprofit staff

### Guest User Profile (Experience Cloud)

**Object Permissions**:

| Object | Create | Read | Edit | Delete | View All | Modify All |
|--------|--------|------|------|--------|----------|------------|
| Contact | Yes | No | No | No | No | No |
| Account | Yes | No | No | No | No | No |
| Opportunity | Yes | No | No | No | No | No |
| Campaign | No | Yes | No | No | No | No |
| Campaign_Participant__c | No | Yes | No | No | No | No |
| Payment_Transaction__c | Yes | No | No | No | No | No |

**Field-Level Security**:
- Contact: FirstName, LastName, Email, Phone (Create/Edit)
- Opportunity: All donation fields EXCEPT Payment_Gateway_Transaction_ID__c
- Campaign: Read-only access to public fields only

**Sharing Rules**:
- Campaigns WHERE Public_Portal_Enabled__c = true → Public Read Only
- Campaign_Participant__c WHERE Participant_Status__c = 'Active' → Public Read Only

**Restrictions**:
- Cannot view other donors' information
- Cannot view donation history
- Cannot edit any existing records
- API access: Disabled
- Apex REST endpoints: Custom authentication via Site Guest User

### Donor Community Profile

**Purpose**: Allow authenticated donors to view their donation history

**Object Permissions**:

| Object | Create | Read | Edit | Delete |
|--------|--------|------|------|--------|
| Contact | No | Yes (Own) | Yes (Own) | No |
| Opportunity | No | Yes (Own) | No | No |
| Campaign | No | Yes | No | No |
| Recurring_Donation__c | Yes | Yes (Own) | Yes (Own) | No |
| Payment_Transaction__c | No | Yes (Own) | No | No |

**Sharing Rules**:
- Opportunities shared with Contact via OpportunityContactRole
- Recurring_Donation__c WHERE Contact__c = CurrentUser.ContactId

### Internal Staff Profiles

#### Fundraising Staff

**Object Permissions**:

| Object | Create | Read | Edit | Delete | View All | Modify All |
|--------|--------|------|------|--------|----------|------------|
| Contact | Yes | Yes | Yes | No | Yes | No |
| Account | Yes | Yes | Yes | No | Yes | No |
| Opportunity | Yes | Yes | Yes | No | Yes | No |
| Campaign | Yes | Yes | Yes | No | Yes | No |
| Campaign_Participant__c | Yes | Yes | Yes | Yes | Yes | No |
| Recurring_Donation__c | Yes | Yes | Yes | No | Yes | No |
| Payment_Transaction__c | No | Yes | No | No | Yes | No |

**Field-Level Security**:
- All donation fields: Read/Edit
- Payment_Token__c: Read only
- Payment_Gateway_Transaction_ID__c: Read only

#### Nonprofit Administrator

**Object Permissions**: Full access (View All, Modify All) on all objects

**Special Access**:
- Manage Experience Cloud sites
- Manage users
- Configure payment gateway settings
- View all reports and dashboards
- Export data

### Organization-Wide Defaults (OWD)

| Object | Default Access |
|--------|---------------|
| Contact | Private |
| Account | Private |
| Opportunity | Private |
| Campaign | Public Read Only |
| Campaign_Participant__c | Public Read Only |
| Recurring_Donation__c | Private |
| Payment_Transaction__c | Private |

### Sharing Rules

#### Campaign Sharing

**Rule 1: Public Campaigns**
- Criteria: Public_Portal_Enabled__c = true
- Share With: All Internal Users
- Access: Read Only

**Rule 2: Active Campaigns**
- Criteria: Status = 'In Progress'
- Share With: Fundraising Team (Public Group)
- Access: Read/Write

#### Opportunity Sharing

**Rule 1: Campaign-Based Sharing**
- Based On: Campaign__c (lookup)
- Share With: Campaign Owner
- Access: Read/Write

**Rule 2: Participant-Based Sharing**
- Based On: Campaign_Participant__c (lookup)
- Share With: Participant's User
- Access: Read Only

### Permission Sets

#### Payment_Gateway_Administrator

**Purpose**: Manage payment gateway configurations and view sensitive payment data

**Permissions**:
- Custom Metadata Types: Read/Write on Payment_Gateway_Config__mdt
- Field-Level Security: Read on Payment_Token__c, Payment_Gateway_Transaction_ID__c
- Apex Class Access: PaymentGatewayService classes

#### Campaign_Manager

**Purpose**: Enhanced campaign management capabilities

**Permissions**:
- Campaign: Create, Edit, Delete
- Campaign_Participant__c: Full access
- Report Folders: Run/Edit Campaign reports
- Dashboard Folders: View/Edit Campaign dashboards

#### Donor_Data_Steward

**Purpose**: Data quality and donor record management

**Permissions**:
- Contact: Merge, Mass Transfer
- Account: Merge, Mass Transfer
- Opportunity: Mass Transfer
- Data Import: Run import wizards

### Data Privacy & Compliance

#### Handling Anonymous Donations

**Implementation**:
1. Create Contact record with minimal info: FirstName = "Anonymous", LastName = "Donor"
2. Link Opportunity to anonymous Contact
3. Store actual donor info encrypted in separate Privacy object (if needed for receipts)
4. Flag Opportunity.Is_Anonymous__c = true
5. Exclude from public donor lists via SOQL filters

#### PCI Compliance for Payment Data

**Never Store**:
- Full credit card numbers
- CVV codes
- Unencrypted payment credentials

**Store Securely**:
- Payment tokens (encrypted fields)
- Last 4 digits only
- Card type/brand

**Implementation**:
- Use Platform Encryption for Payment_Token__c
- Use payment gateway tokenization (never raw cards)
- Log transactions in Payment_Transaction__c with gateway IDs only
- Implement field audit trail on Opportunity

#### GDPR & Data Subject Rights

**Right to Access**:
- Create report for individuals to request their data
- Include all Contacts, Opportunities, Campaign Memberships

**Right to Be Forgotten**:
- Anonymization process: Replace name/email with "Redacted"
- Keep financial records for compliance (7 years)
- Remove from marketing lists

**Implementation**:
- Create Flow: Handle_Data_Subject_Request
- Create Apex: AnonymizeContact class
- Create Permission Set: Privacy_Officer

---

## Best Practices & Recommendations

### 1. Scalability Considerations

#### Data Volume Planning

**Projected Growth**:
| Metric | Year 1 | Year 3 | Year 5 |
|--------|--------|--------|--------|
| Contacts | 5,000 | 15,000 | 30,000 |
| Donations/Year | 10,000 | 30,000 | 60,000 |
| Campaigns/Year | 20 | 40 | 60 |
| Recurring Donations | 500 | 1,500 | 3,000 |

**Recommendations**:
1. **Indexing Strategy**:
   - Custom indexes on: Opportunity.Donation_Date__c, Campaign_Participant__c.Campaign__c
   - Standard indexes leveraged on: CloseDate, StageName, CampaignId

2. **Archival Strategy**:
   - Archive donations older than 7 years to Big Objects
   - Implement custom archival process using Batch Apex
   - Keep aggregate statistics in Campaign object

3. **Batch Processing**:
   - Process recurring donations in batches of 200
   - Use Queueable Apex for donation processing chains
   - Implement Platform Events for async campaign stat updates

4. **SOQL Optimization**:
   - Use selective filters (indexed fields)
   - Limit query results to necessary fields
   - Use aggregate functions where possible
   - Avoid SOQL in loops

#### Governor Limits Management

**Strategies**:
1. **Bulk Pattern Implementation**:
   - All triggers handle up to 200 records
   - Use Collections (Maps, Sets, Lists) for efficiency
   - Single SOQL query per transaction

2. **Async Processing**:
   - Move campaign stat rollups to @future or Queueable
   - Use Platform Events for decoupling
   - Batch Apex for recurring donation processing

3. **Callout Management**:
   - Implement callout retry logic
   - Use @future for payment processing to avoid mixed DML
   - Cache payment gateway config in static variables

### 2. Security Recommendations

#### Payment Security

**Best Practices**:
1. Never store full credit card numbers
2. Use payment gateway tokenization exclusively
3. Enable Platform Encryption for sensitive fields
4. Implement IP restrictions on payment gateway webhooks
5. Use custom authentication for public API endpoints
6. Rotate API keys quarterly
7. Monitor failed payment attempts for fraud

#### Data Access

**Best Practices**:
1. Principle of least privilege for all users
2. Regular permission set audits
3. Enable Field Audit Trail on Amount, Payment_Status__c
4. Implement Login Hours for internal users
5. Use Shield Platform Encryption for highly sensitive data
6. Enable Event Monitoring for security analysis

### 3. Data Governance

#### Data Quality Rules

**Duplicate Management**:
1. Enable duplicate rules on Contact (Email, FirstName+LastName)
2. Enable duplicate rules on Account (Name)
3. Implement matching rules: Fuzzy match on Contact names
4. Create Process Builder to auto-merge duplicates (with approval)

**Validation Rules**:
1. Contact: Email must be valid format
2. Opportunity: Amount must be >= Campaign.Min_Donation_Amount__c
3. Opportunity: CloseDate cannot be in future if Stage = Received
4. Recurring_Donation__c: Start_Date__c <= End_Date__c
5. Campaign: End_Date__c must be >= Start_Date__c

**Field History Tracking**:
Enable on:
- Opportunity: Amount, StageName, Payment_Status__c, CampaignId
- Campaign: Goal_Amount__c, Status
- Recurring_Donation__c: Status__c, Next_Installment_Date__c

#### Data Retention

**Policy**:
1. Keep all donation records for 7 years (tax/legal requirement)
2. Archive older records to Big Objects or external data warehouse
3. Keep aggregate statistics permanently in Campaign object
4. Delete failed Payment_Transaction__c records after 2 years
5. Anonymize Contact records per GDPR requests

### 4. Testing Strategy

#### Unit Testing

**Coverage Requirements**:
- Minimum 85% code coverage (exceed Salesforce 75% requirement)
- 100% coverage on: DonationService, PaymentGatewayService
- All triggers must have test classes with positive and negative tests

**Test Data Factory**:
Create TestDataFactory class for:
- Creating test Contacts, Accounts, Opportunities
- Creating test Campaigns and participants
- Mocking payment gateway responses

#### Integration Testing

**Test Scenarios**:
1. End-to-end donation submission (with mock payment gateway)
2. Recurring donation processing with successes and failures
3. Campaign stat aggregation with large data volumes (200+ records)
4. P2P donation attribution
5. Guest user donation submission

#### User Acceptance Testing (UAT)

**Test Cases**:
1. Public user submits donation (happy path)
2. Public user submits donation (payment fails)
3. Donor sets up recurring donation
4. Participant registers for P2P campaign
5. Staff member creates campaign
6. Staff member views reports and dashboards

### 5. Performance Optimization

#### Caching Strategy

**Implement Caching For**:
1. Campaign statistics (refresh every 5 minutes)
2. Leaderboard data (refresh every 10 minutes)
3. Payment gateway config (cache for session)

**Implementation**:
- Use Platform Cache for campaign stats
- Use @Cacheable in LWC components
- Implement cache invalidation on donation creation

#### Lazy Loading

**For LWC Components**:
1. Load campaign basic info immediately
2. Lazy load donor list on scroll
3. Lazy load leaderboard on tab selection
4. Paginate large result sets (donor lists)

### 6. Error Handling & Monitoring

#### Error Logging

**Implementation**:
1. Create custom object: Error_Log__c
2. Log all payment failures with full context
3. Log all callout failures
4. Create daily Error Summary report
5. Email alerts for critical errors (failed recurring donations)

#### Monitoring Dashboard

**Metrics to Track**:
1. Daily donation volume
2. Payment success rate
3. Failed recurring donation count
4. Average donation amount
5. Campaign progress to goals
6. API usage
7. Experience Cloud site page views

### 7. Backup & Disaster Recovery

**Backup Strategy**:
1. Use Salesforce native weekly exports
2. Implement daily backups of Opportunity and Contact objects
3. Test restore procedures quarterly
4. Document recovery procedures

**Disaster Recovery Plan**:
1. Document all external integrations
2. Maintain copy of all custom code in version control (GitHub)
3. Document environment setup procedures
4. Maintain sandbox with recent production data

### 8. Change Management

**Deployment Strategy**:
1. Use SFDX for source-driven development
2. Implement CI/CD pipeline (GitHub Actions)
3. Use scratch orgs for development
4. Require code review for all changes
5. Test in sandbox before production deployment

**Release Process**:
1. Development → Sandbox → UAT → Production
2. Maintain release notes for each deployment
3. Communicate changes to stakeholders
4. Schedule deployments during maintenance windows

---

## Implementation Roadmap

### Phase 1: Foundation (Weeks 1-2)

**Objectives**: Set up core data model and security

**Tasks**:
1. Create custom fields on Contact, Account, Opportunity, Campaign
2. Create record types for Account, Opportunity, Campaign
3. Create custom objects: Recurring_Donation__c, Campaign_Participant__c, Payment_Transaction__c
4. Configure validation rules
5. Set up organization-wide defaults
6. Create profiles and permission sets
7. Enable field history tracking

**Deliverables**:
- Data model implemented
- Security model configured
- Test data created

### Phase 2: Payment Integration (Weeks 3-4)

**Objectives**: Implement payment gateway integration

**Tasks**:
1. Select payment gateway (Stripe recommended)
2. Create Payment_Gateway_Config__mdt records
3. Build PaymentGatewayService interface
4. Implement StripeGatewayService class
5. Create Payment processing test classes (with mocks)
6. Set up webhook endpoints for payment notifications
7. Configure Platform Encryption for sensitive fields

**Deliverables**:
- Payment gateway integrated
- Unit tests passing (85%+ coverage)
- Documentation for payment setup

### Phase 3: Core Donation Logic (Weeks 5-6)

**Objectives**: Build donation creation and processing logic

**Tasks**:
1. Build DonationService Apex class
2. Create OpportunityTrigger and handler
3. Build CampaignStatsAggregator class
4. Create flows: Process_New_Donation, Update_Campaign_Statistics
5. Build email templates: Thank You, Receipt, Failed Payment
6. Create test classes for all logic
7. Build donation reports

**Deliverables**:
- Donation processing functional
- Email notifications working
- Campaign stats updating in real-time

### Phase 4: Recurring Donations (Week 7)

**Objectives**: Implement recurring donation functionality

**Tasks**:
1. Build RecurringDonationProcessor batch class
2. Create RecurringDonationTrigger
3. Create scheduled flow for daily processing
4. Build recurring donation test classes
5. Create recurring donation management interface (LWC)
6. Build recurring donation reports

**Deliverables**:
- Recurring donations processing daily
- Donors can manage recurring donations

### Phase 5: Experience Cloud Site (Weeks 8-9)

**Objectives**: Build public donation portal

**Tasks**:
1. Create Experience Cloud site (Aura or LWR template)
2. Configure guest user profile and permissions
3. Create custom domain and SSL certificate
4. Build donationForm LWC component
5. Build campaignProgress LWC component
6. Build donorList LWC component
7. Build leaderboard LWC component
8. Configure site navigation and branding
9. Test guest user access and permissions

**Deliverables**:
- Public donation portal live
- Campaign pages displaying correctly
- Donation submission working for guest users

### Phase 6: Peer-to-Peer Functionality (Weeks 10-11)

**Objectives**: Implement P2P campaign features

**Tasks**:
1. Build Campaign_Participant__c logic
2. Create participant registration screen flow
3. Build participantProfile LWC component
4. Implement participant-specific donation attribution
5. Build P2P leaderboard
6. Create P2P email templates
7. Build P2P reports and dashboard
8. Test end-to-end P2P workflow

**Deliverables**:
- P2P campaigns functional
- Participants can register and fundraise
- Donations attributed correctly

### Phase 7: Reporting & Analytics (Week 12)

**Objectives**: Create comprehensive reporting

**Tasks**:
1. Create all donation reports (see Technical Specs)
2. Build Donation Overview dashboard
3. Create Campaign Performance dashboard
4. Build P2P Campaign dashboard
5. Create scheduled report subscriptions
6. Document report usage for end users

**Deliverables**:
- Complete report library
- Interactive dashboards
- User training materials

### Phase 8: Testing & QA (Weeks 13-14)

**Objectives**: Comprehensive testing and bug fixes

**Tasks**:
1. Conduct integration testing
2. Perform security testing
3. Load testing (bulk donation processing)
4. User acceptance testing (UAT)
5. Fix bugs and issues
6. Performance optimization
7. Documentation review

**Deliverables**:
- All test cases passing
- Known issues documented
- Performance benchmarks met

### Phase 9: Training & Deployment (Week 15)

**Objectives**: Train users and deploy to production

**Tasks**:
1. Create user documentation
2. Create admin documentation
3. Conduct staff training sessions
4. Deploy to production
5. Monitor for issues
6. Provide post-deployment support

**Deliverables**:
- Production deployment complete
- Staff trained
- Documentation delivered

### Phase 10: Post-Launch Optimization (Week 16+)

**Objectives**: Monitor, optimize, and enhance

**Tasks**:
1. Monitor system performance
2. Gather user feedback
3. Implement enhancements
4. Optimize based on usage patterns
5. Plan Phase 2 features

**Deliverables**:
- System running smoothly
- Enhancement backlog prioritized

### Timeline Summary

| Phase | Duration | Dependencies |
|-------|----------|--------------|
| Phase 1: Foundation | 2 weeks | None |
| Phase 2: Payment Integration | 2 weeks | Phase 1 |
| Phase 3: Core Donation Logic | 2 weeks | Phase 1, 2 |
| Phase 4: Recurring Donations | 1 week | Phase 3 |
| Phase 5: Experience Cloud Site | 2 weeks | Phase 3 |
| Phase 6: Peer-to-Peer | 2 weeks | Phase 5 |
| Phase 7: Reporting | 1 week | Phase 3, 4, 6 |
| Phase 8: Testing & QA | 2 weeks | All phases |
| Phase 9: Training & Deployment | 1 week | Phase 8 |
| Phase 10: Post-Launch | Ongoing | Phase 9 |

**Total Duration**: 15 weeks to production launch

---

## Appendix

### Key Assumptions

1. Salesforce Developer Edition is sufficient for initial development (may need to upgrade for production)
2. Payment gateway API keys will be provided by the organization
3. Experience Cloud license is available or will be purchased
4. No migration of historical data required
5. English language only for initial launch
6. USD currency only for initial launch
7. Tax receipt generation uses standard email templates (no PDF generation required initially)

### Future Enhancements (Phase 2)

1. Mobile app for donation management
2. SMS notifications for donors
3. Apple Pay / Google Pay integration
4. Cryptocurrency donation support
5. Donor portal enhancements (view all history, update payment methods)
6. AI-powered suggested donation amounts based on donor history
7. Integration with accounting system (QuickBooks, Xero)
8. Multi-currency support
9. Multi-language support
10. PDF tax receipt generation
11. Matching gift automation
12. Pledge management
13. Grant tracking and reporting
14. Major gift officer dashboards
15. Donor segmentation and analytics

### References

- [Salesforce API v65.0 (Winter '25) Documentation](https://developer.salesforce.com/docs/atlas.en-us.api.meta/api/)
- [Lightning Web Components Developer Guide](https://developer.salesforce.com/docs/component-library/documentation/en/lwc)
- [Experience Cloud Implementation Guide](https://help.salesforce.com/s/articleView?id=sf.networks_overview.htm)
- [Apex Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
- [Salesforce Security Guide](https://developer.salesforce.com/docs/atlas.en-us.securityImplGuide.meta/securityImplGuide/)
- [Stripe API Documentation](https://stripe.com/docs/api)

### Glossary

- **P2P**: Peer-to-Peer fundraising where individuals fundraise on behalf of an organization
- **OWD**: Organization-Wide Defaults - default record access levels
- **NPSP**: Nonprofit Success Pack - Salesforce managed package for nonprofits
- **EDA**: Education Data Architecture - data model for educational institutions
- **LWC**: Lightning Web Components - modern web standards-based framework
- **Installment**: Single donation payment in a recurring donation series
- **Tribute Gift**: Donation made in honor or memory of someone
- **Anonymous Donation**: Donation where donor's identity is not publicly disclosed
- **Tax Receipt**: Official documentation of donation for tax deduction purposes

---

**Document Version**: 1.0
**Last Updated**: 2025-11-05
**Author**: Salesforce Solutions Architect
**Status**: Initial Architecture Design
