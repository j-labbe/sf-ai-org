# Architecture Diagrams

This document contains all visual diagrams for the peer-to-peer donation management solution. These diagrams can be rendered using Mermaid or other diagramming tools.

## Table of Contents
1. [Entity Relationship Diagram](#entity-relationship-diagram)
2. [System Architecture](#system-architecture)
3. [Donation Submission Flow](#donation-submission-flow)
4. [Recurring Donation Processing](#recurring-donation-processing)
5. [P2P Campaign Flow](#p2p-campaign-flow)
6. [Integration Architecture](#integration-architecture)
7. [Security Model](#security-model)

---

## Entity Relationship Diagram

### Complete Data Model

```mermaid
erDiagram
    Contact ||--o{ Opportunity : "makes donations"
    Contact ||--o{ CampaignMember : "is member"
    Contact ||--o{ Recurring_Donation__c : "has schedule"
    Contact ||--o{ Campaign_Participant__c : "is participant"
    Contact ||--o{ OpportunityContactRole : "has roles"

    Account ||--o{ Contact : "contains"
    Account ||--o{ Opportunity : "organization donor"

    Campaign ||--o{ Opportunity : "tracks donations"
    Campaign ||--o{ CampaignMember : "has members"
    Campaign ||--|{ Campaign_Participant__c : "has participants"
    Campaign ||--o{ Campaign : "parent campaign"

    Campaign_Participant__c ||--o{ Opportunity : "receives credit"

    Recurring_Donation__c ||--o{ Opportunity : "generates installments"

    Opportunity ||--o{ Payment_Transaction__c : "has transactions"
    Opportunity ||--o{ OpportunityContactRole : "has roles"

    Contact {
        string FirstName
        string LastName
        string Email
        string Phone
        string Donor_Type__c
        currency Total_Lifetime_Donations__c
        number Total_Donation_Count__c
        date First_Donation_Date__c
        date Last_Donation_Date__c
        currency Largest_Donation_Amount__c
        currency Average_Donation_Amount__c
        string Preferred_Communication_Channel__c
        boolean Opt_In_Tax_Receipt__c
        boolean Anonymous_Donor__c
    }

    Account {
        string Name
        string RecordType
        currency Household_Total_Donations__c
        number Household_Donation_Count__c
        string Organization_Type__c
        boolean Matching_Gift_Eligible__c
        percent Matching_Gift_Percentage__c
        boolean Anonymous_Organization__c
    }

    Opportunity {
        string Name
        currency Amount
        date CloseDate
        string StageName
        lookup ContactId
        lookup AccountId
        lookup CampaignId
        string Donation_Type__c
        string Payment_Method__c
        string Payment_Status__c
        string Payment_Gateway_Transaction_ID__c
        string Payment_Gateway__c
        date Donation_Date__c
        boolean Is_Anonymous__c
        string Tribute_Type__c
        string Tribute_Name__c
        boolean Tax_Receipt_Sent__c
        date Tax_Receipt_Date__c
        currency Tax_Deductible_Amount__c
        longtext Donor_Comments__c
        lookup Campaign_Participant__c
        lookup Parent_Recurring_Donation__c
    }

    Campaign {
        string Name
        string Type
        string Status
        date StartDate
        date EndDate
        string Description
        lookup ParentId
        currency Goal_Amount__c
        number Goal_Donor_Count__c
        currency Total_Raised__c
        number Donation_Count__c
        number Unique_Donor_Count__c
        percent Percent_to_Goal__c
        date Campaign_Start_Date__c
        date Campaign_End_Date__c
        boolean Public_Portal_Enabled__c
        url Public_Portal_URL__c
        boolean Show_Donor_List__c
        boolean Show_Leaderboard__c
        currency Min_Donation_Amount__c
        string Suggested_Donation_Amounts__c
        boolean Enable_Recurring_Donations__c
        url Campaign_Hero_Image_URL__c
        longtext Campaign_Story__c
        longtext Thank_You_Message__c
    }

    Campaign_Participant__c {
        string Name
        masterdetail Campaign__c
        lookup Participant_Contact__c
        currency Fundraising_Goal__c
        currency Total_Raised__c
        number Donation_Count__c
        number Unique_Donor_Count__c
        percent Percent_to_Goal__c
        string Participant_Status__c
        date Registration_Date__c
        url Personal_Page_URL__c
        longtext Personal_Message__c
        url Personal_Image_URL__c
        number Leaderboard_Rank__c
    }

    Recurring_Donation__c {
        string Name
        lookup Contact__c
        lookup Account__c
        lookup Campaign__c
        currency Recurring_Amount__c
        string Recurring_Frequency__c
        number Day_of_Month__c
        date Start_Date__c
        date End_Date__c
        string Status__c
        string Payment_Method__c
        string Payment_Token__c
        string Payment_Gateway__c
        date Next_Installment_Date__c
        number Total_Installments_Processed__c
        currency Total_Amount_Processed__c
        date Last_Installment_Date__c
        number Failed_Installment_Count__c
    }

    Payment_Transaction__c {
        string Name
        lookup Opportunity__c
        datetime Transaction_Date__c
        string Transaction_Type__c
        currency Amount__c
        string Payment_Gateway__c
        string Gateway_Transaction_ID__c
        string Gateway_Status__c
        longtext Gateway_Response__c
        string Error_Message__c
        string Payment_Method__c
        string Card_Last_Four__c
        string Card_Type__c
    }

    CampaignMember {
        lookup CampaignId
        lookup ContactId
        string Status
        date FirstRespondedDate
    }

    OpportunityContactRole {
        lookup OpportunityId
        lookup ContactId
        string Role
        boolean IsPrimary
    }
```

---

## System Architecture

### High-Level Component View

```mermaid
graph TB
    subgraph "External Users"
        A[Public Donor]
        B[Authenticated Donor]
        C[Campaign Participant]
    end

    subgraph "Public Layer - Experience Cloud"
        D[Donation Portal]
        E[Campaign Pages]
        F[P2P Pages]
        G[Donor Portal]
    end

    subgraph "API Layer"
        H[REST Endpoints]
        I[Lightning Out]
        J[Site.com]
    end

    subgraph "Business Logic Layer"
        K[DonationService]
        L[RecurringDonationProcessor]
        M[CampaignStatsAggregator]
        N[PaymentGatewayService]
    end

    subgraph "Automation Layer"
        O[Flows]
        P[Process Builder]
        Q[Triggers]
    end

    subgraph "Integration Layer"
        R[Payment Gateway]
        S[Email Service]
        T[Webhooks]
    end

    subgraph "Data Layer"
        U[(Standard Objects)]
        V[(Custom Objects)]
        W[(Custom Metadata)]
    end

    subgraph "Internal Users"
        X[Campaign Manager]
        Y[Fundraising Staff]
        Z[Administrator]
    end

    A --> D
    B --> G
    C --> F
    A --> E

    D --> H
    E --> H
    F --> H
    G --> H

    H --> K
    H --> N

    K --> O
    K --> N
    L --> N
    M --> Q

    O --> U
    O --> V
    Q --> U
    Q --> V

    N --> R
    K --> S
    R --> T
    T --> K

    X --> U
    Y --> U
    Z --> W

    style A fill:#e1f5fe
    style B fill:#e1f5fe
    style C fill:#e1f5fe
    style X fill:#fff3e0
    style Y fill:#fff3e0
    style Z fill:#fff3e0
    style R fill:#ffebee
    style S fill:#ffebee
    style U fill:#e8f5e9
    style V fill:#e8f5e9
```

---

## Donation Submission Flow

### End-to-End Donation Process

```mermaid
sequenceDiagram
    actor Donor
    participant Portal as Donation Portal
    participant LWC as donationForm LWC
    participant Apex as DonationService
    participant Gateway as Payment Gateway
    participant DB as Salesforce DB
    participant Email as Email Service

    Donor->>Portal: Visit Campaign Page
    Portal->>LWC: Load Donation Form
    LWC->>Donor: Display Form

    Donor->>LWC: Fill Form & Submit
    LWC->>LWC: Client-side Validation

    alt Validation Passes
        LWC->>Gateway: Tokenize Payment
        Gateway-->>LWC: Return Token

        LWC->>Apex: createDonation(request)

        Apex->>DB: Query/Create Contact
        DB-->>Apex: Contact Record

        Apex->>Gateway: Process Payment

        alt Payment Success
            Gateway-->>Apex: Success + Transaction ID
            Apex->>DB: Create Opportunity (Received)
            Apex->>DB: Create Payment_Transaction__c
            Apex->>DB: Update Campaign Stats

            Apex->>Email: Send Thank You Email
            Email-->>Donor: Email Receipt

            Apex-->>LWC: Success Response
            LWC->>Donor: Show Thank You Page
        else Payment Failure
            Gateway-->>Apex: Failure + Error
            Apex->>DB: Create Opportunity (Declined)
            Apex->>DB: Log Failed Transaction

            Apex->>Email: Send Failure Email
            Email-->>Donor: Notification

            Apex-->>LWC: Failure Response
            LWC->>Donor: Show Error Message
        end
    else Validation Fails
        LWC->>Donor: Show Validation Errors
    end
```

---

## Recurring Donation Processing

### Daily Batch Processing Flow

```mermaid
flowchart TD
    A[Scheduled Job Runs Daily 2 AM] --> B[Query Active Recurring Donations]
    B --> C{Next Date <= Today?}

    C -->|No| Z[End]

    C -->|Yes| D[Group by Payment Gateway]
    D --> E[Batch Process 200 at a time]

    E --> F[Retrieve Payment Token]
    F --> G{Token Valid?}

    G -->|No| H[Increment Failed Count]
    H --> I{Failed Count > 3?}

    I -->|Yes| J[Set Status = Paused]
    J --> K[Send Critical Alert to Donor]
    K --> L[Send Alert to Admin]

    I -->|No| M[Send Retry Notification]
    M --> N[Schedule Next Retry]

    G -->|Yes| O[Call Payment Gateway]
    O --> P{Payment Success?}

    P -->|No| H

    P -->|Yes| Q[Create Opportunity]
    Q --> R[Set Stage = Received]
    R --> S[Log Payment Transaction]
    S --> T[Reset Failed Count to 0]
    T --> U[Update Last Installment Date]
    U --> V[Calculate Next Installment Date]
    V --> W[Send Receipt Email]
    W --> X{Campaign Linked?}

    X -->|Yes| Y[Update Campaign Stats]
    X -->|No| Z
    Y --> Z

    Z --> AA{More Records?}
    AA -->|Yes| E
    AA -->|No| AB[Generate Summary Report]
    AB --> AC[Send Report to Admin]
    AC --> AD[End]

    L --> AA
    N --> AA

    style A fill:#e3f2fd
    style P fill:#fff9c4
    style Q fill:#c8e6c9
    style J fill:#ffccbc
    style AD fill:#e3f2fd
```

---

## P2P Campaign Flow

### Peer-to-Peer Fundraising Journey

```mermaid
flowchart TD
    A[User Visits Campaign Page] --> B{Wants to Fundraise?}

    B -->|No| C[Makes Direct Donation]
    C --> Z[End]

    B -->|Yes| D{Authenticated?}

    D -->|No| E[Login/Create Account]
    E --> F[Registration Form]

    D -->|Yes| F

    F --> G[Enter Personal Info]
    G --> H[Set Fundraising Goal]
    H --> I[Write Personal Message]
    I --> J[Upload Photo Optional]
    J --> K[Submit Registration]

    K --> L[Create Campaign_Participant__c]
    L --> M[Generate Personal Page URL]
    M --> N[Create CampaignMember]
    N --> O[Send Welcome Email with URL]

    O --> P[Participant Shares URL]
    P --> Q[Donors Visit Personal Page]

    Q --> R[Donor Makes Donation]
    R --> S[Process Donation]
    S --> T[Link to Campaign_Participant__c]

    T --> U[Update Participant.Total_Raised__c]
    U --> V[Update Participant.Donation_Count__c]
    V --> W[Update Participant.Unique_Donor_Count__c]
    W --> X[Update Campaign.Total_Raised__c]
    X --> Y[Recalculate Leaderboard Rankings]

    Y --> AA{Goal Reached?}

    AA -->|Yes| AB[Send Congratulations Email]
    AB --> AC[Badge/Recognition on Profile]
    AC --> AD[Continue Accepting Donations]

    AA -->|No| AE[Send Progress Update]
    AE --> AD

    AD --> AF{Campaign Active?}
    AF -->|Yes| Q
    AF -->|No| AG[Campaign Complete]
    AG --> AH[Final Summary Email]
    AH --> Z

    style A fill:#e1f5fe
    style AA fill:#fff9c4
    style AB fill:#c8e6c9
    style Z fill:#f5f5f5
```

---

## Integration Architecture

### Payment Gateway Integration Pattern

```mermaid
graph TB
    subgraph "Salesforce"
        A[LWC Component]
        B[DonationService]
        C[PaymentGatewayService Interface]
        D[StripeGatewayService]
        E[PayPalGatewayService]
        F[Opportunity]
        G[Payment_Transaction__c]
    end

    subgraph "External Services"
        H[Stripe API]
        I[PayPal API]
    end

    subgraph "Configuration"
        J[Payment_Gateway_Config__mdt]
        K[Custom Settings]
    end

    A -->|1. Submit Donation| B
    B -->|2. Get Gateway Config| J
    B -->|3. Process Payment| C

    C -->|4a. Route to Stripe| D
    C -->|4b. Route to PayPal| E

    D -->|5. HTTP Callout| H
    E -->|5. HTTP Callout| I

    H -->|6. Payment Result| D
    I -->|6. Payment Result| E

    D -->|7. Return Result| C
    E -->|7. Return Result| C

    C -->|8. Return to Service| B

    B -->|9a. Create Opportunity| F
    B -->|9b. Log Transaction| G

    K -.->|Settings| B
    J -.->|API Keys| D
    J -.->|API Keys| E

    style C fill:#fff9c4
    style J fill:#e1bee7
    style K fill:#e1bee7
```

### Webhook Processing

```mermaid
sequenceDiagram
    participant Gateway as Payment Gateway
    participant Webhook as Webhook Endpoint
    participant Apex as WebhookHandler
    participant DB as Salesforce DB
    participant Admin as System Admin

    Gateway->>Webhook: POST Event (payment.succeeded)
    Webhook->>Apex: Process Webhook

    Apex->>Apex: Verify Signature

    alt Valid Signature
        Apex->>DB: Query Transaction by Gateway ID

        alt Transaction Found
            Apex->>DB: Update Payment_Transaction__c
            Apex->>DB: Update Opportunity Status
            Apex->>Apex: Send Confirmation Email
            Apex-->>Gateway: 200 OK
        else Transaction Not Found
            Apex->>DB: Log Webhook Event
            Apex->>Admin: Alert: Unmatched Transaction
            Apex-->>Gateway: 200 OK (acknowledged)
        end
    else Invalid Signature
        Apex->>DB: Log Security Event
        Apex->>Admin: Alert: Invalid Webhook
        Apex-->>Gateway: 401 Unauthorized
    end
```

---

## Security Model

### User Access Hierarchy

```mermaid
graph TD
    subgraph "External Users"
        A[Guest User]
        B[Authenticated Donor]
    end

    subgraph "Internal Users"
        C[Fundraising Staff]
        D[Campaign Manager]
        E[Finance Manager]
        F[System Administrator]
    end

    subgraph "Permission Sets"
        G[Campaign_Manager PS]
        H[Payment_Gateway_Admin PS]
        I[Donor_Data_Steward PS]
    end

    subgraph "Data Access"
        J[Campaign Public Read]
        K[Opportunity Private]
        L[Contact Private]
        M[Payment Data Restricted]
    end

    A -->|Minimal Create| K
    A -->|Read Public Only| J

    B -->|Read Own Records| K
    B -->|Update Own Contact| L

    C -->|Read/Write| K
    C -->|Read/Write| L
    C -->|Read All| J

    D -->|Enhanced Access| G
    G -->|Full Campaign Access| J
    G -->|View Reports| J

    E -->|Financial Access| H
    H -->|View Payment Data| M

    F -->|Full Access| K
    F -->|Full Access| L
    F -->|Full Access| J
    F -->|Full Access| M

    I -->|Data Quality| L

    style A fill:#ffcdd2
    style B fill:#fff9c4
    style F fill:#c8e6c9
    style M fill:#ffccbc
```

### Sharing Rules Architecture

```mermaid
flowchart LR
    subgraph "Organization Wide Defaults"
        A[Contact: Private]
        B[Account: Private]
        C[Opportunity: Private]
        D[Campaign: Public Read Only]
    end

    subgraph "Sharing Rules"
        E[Campaign-Based Sharing]
        F[Participant Sharing]
        G[Public Campaign Sharing]
    end

    subgraph "Manual Sharing"
        H[Campaign Owner Shares]
        I[Opportunity Owner Shares]
    end

    subgraph "Role Hierarchy"
        J[Fundraising Director]
        K[Campaign Manager]
        L[Fundraising Staff]
    end

    D --> G
    C --> E
    C --> F

    E --> K
    F --> K

    H --> L
    I --> L

    J --> K
    K --> L

    style D fill:#c8e6c9
    style A fill:#ffccbc
    style B fill:#ffccbc
    style C fill:#ffccbc
```

---

## Data Flow Diagrams

### Campaign Statistics Update Flow

```mermaid
flowchart TD
    A[Opportunity Created/Updated] --> B{Stage = Received?}

    B -->|No| Z[End]

    B -->|Yes| C{Has Campaign?}

    C -->|No| Z

    C -->|Yes| D[Trigger fires]
    D --> E[Collect Campaign IDs]
    E --> F[Call CampaignStatsAggregator]

    F --> G[Query All Received Opportunities]
    G --> H[Calculate Total Raised]
    H --> I[Calculate Donation Count]
    I --> J[Calculate Unique Donors]
    J --> K[Calculate % to Goal]

    K --> L{P2P Campaign?}

    L -->|Yes| M[Update Participant Stats]
    M --> N[Query Participant Donations]
    N --> O[Calculate Participant Total]
    O --> P[Update Participant % to Goal]
    P --> Q[Recalculate Leaderboard]
    Q --> R[Update Leaderboard_Rank__c]

    L -->|No| S[Update Campaign Record]
    R --> S

    S --> T[Platform Event: Stats Updated]
    T --> U[LWC Refresh Triggered]

    U --> Z

    style A fill:#e3f2fd
    style B fill:#fff9c4
    style S fill:#c8e6c9
    style Z fill:#f5f5f5
```

---

## Deployment Architecture

### Environment Strategy

```mermaid
graph LR
    subgraph "Development"
        A[Developer Sandbox]
        B[Scratch Orgs]
    end

    subgraph "Integration"
        C[Integration Sandbox]
    end

    subgraph "Testing"
        D[UAT Sandbox]
        E[Full Copy Sandbox]
    end

    subgraph "Production"
        F[Production Org]
    end

    subgraph "Version Control"
        G[GitHub Repository]
    end

    B --> A
    A --> G
    G --> C
    C --> D
    D --> E
    E --> F

    G -.->|Hotfix| F

    style G fill:#fff9c4
    style F fill:#c8e6c9
```

---

## Performance Optimization

### Caching Strategy

```mermaid
flowchart TD
    A[User Request] --> B{Data in Cache?}

    B -->|Yes| C{Cache Valid?}

    C -->|Yes| D[Return Cached Data]
    D --> Z[End]

    C -->|No| E[Invalidate Cache]
    E --> F[Query Database]

    B -->|No| F

    F --> G[Process Data]
    G --> H[Store in Platform Cache]
    H --> I[Return Data]
    I --> Z

    J[Opportunity Created] --> K[Invalidate Campaign Stats Cache]
    K --> L[Invalidate Leaderboard Cache]

    style B fill:#fff9c4
    style D fill:#c8e6c9
```

---

**Document Version**: 1.0
**Last Updated**: 2025-11-05

**Note**: All diagrams in this document are written in Mermaid syntax and can be rendered in:
- GitHub (automatic rendering)
- VS Code (with Mermaid extension)
- Documentation platforms (GitBook, Confluence with Mermaid plugin)
- Online editors (mermaid.live)
