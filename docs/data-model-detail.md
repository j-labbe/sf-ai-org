# Detailed Data Model Specifications

## Overview

This document provides complete field definitions, relationships, and configuration details for all objects in the donation management solution.

## Object Definitions

### Contact (Standard Object - Extended)

#### Custom Fields

```xml
<!-- Donor_Type__c -->
<CustomField>
    <fullName>Donor_Type__c</fullName>
    <label>Donor Type</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value>
                <fullName>Individual</fullName>
                <default>true</default>
            </value>
            <value>
                <fullName>Organization</fullName>
                <default>false</default>
            </value>
            <value>
                <fullName>Foundation</fullName>
                <default>false</default>
            </value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Total_Lifetime_Donations__c -->
<CustomField>
    <fullName>Total_Lifetime_Donations__c</fullName>
    <label>Total Lifetime Donations</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <formula>/* Rollup via Flow or Trigger */</formula>
    <description>Sum of all received donations from this contact</description>
</CustomField>

<!-- Total_Donation_Count__c -->
<CustomField>
    <fullName>Total_Donation_Count__c</fullName>
    <label>Total Donation Count</label>
    <type>Number</type>
    <precision>18</precision>
    <scale>0</scale>
    <description>Count of all received donations from this contact</description>
</CustomField>

<!-- First_Donation_Date__c -->
<CustomField>
    <fullName>First_Donation_Date__c</fullName>
    <label>First Donation Date</label>
    <type>Date</type>
    <description>Date of first donation received</description>
</CustomField>

<!-- Last_Donation_Date__c -->
<CustomField>
    <fullName>Last_Donation_Date__c</fullName>
    <label>Last Donation Date</label>
    <type>Date</type>
    <description>Date of most recent donation received</description>
</CustomField>

<!-- Largest_Donation_Amount__c -->
<CustomField>
    <fullName>Largest_Donation_Amount__c</fullName>
    <label>Largest Single Donation</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <description>Amount of largest single donation</description>
</CustomField>

<!-- Average_Donation_Amount__c -->
<CustomField>
    <fullName>Average_Donation_Amount__c</fullName>
    <label>Average Donation Amount</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <formula>IF(Total_Donation_Count__c > 0, Total_Lifetime_Donations__c / Total_Donation_Count__c, 0)</formula>
</CustomField>

<!-- Preferred_Communication_Channel__c -->
<CustomField>
    <fullName>Preferred_Communication_Channel__c</fullName>
    <label>Preferred Communication</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value>
                <fullName>Email</fullName>
                <default>true</default>
            </value>
            <value>
                <fullName>Phone</fullName>
                <default>false</default>
            </value>
            <value>
                <fullName>Mail</fullName>
                <default>false</default>
            </value>
            <value>
                <fullName>Text Message</fullName>
                <default>false</default>
            </value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Opt_In_Tax_Receipt__c -->
<CustomField>
    <fullName>Opt_In_Tax_Receipt__c</fullName>
    <label>Opt-in Tax Receipt</label>
    <type>Checkbox</type>
    <defaultValue>true</defaultValue>
    <description>Donor wants to receive tax receipts</description>
</CustomField>

<!-- Anonymous_Donor__c -->
<CustomField>
    <fullName>Anonymous_Donor__c</fullName>
    <label>Anonymous Donor</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <description>Hide this donor from all public donor lists</description>
</CustomField>
```

#### Page Layouts

**Standard Contact Layout - Donation Fields Section**:
- Donor Information: Donor_Type__c
- Donation Statistics: Total_Lifetime_Donations__c, Total_Donation_Count__c, Average_Donation_Amount__c
- Donation History: First_Donation_Date__c, Last_Donation_Date__c, Largest_Donation_Amount__c
- Preferences: Preferred_Communication_Channel__c, Opt_In_Tax_Receipt__c, Anonymous_Donor__c

---

### Account (Standard Object - Extended)

#### Record Types

```xml
<!-- Household Account -->
<RecordType>
    <fullName>Household_Account</fullName>
    <label>Household Account</label>
    <description>For family/household giving tracking</description>
    <active>true</active>
</RecordType>

<!-- Organization Account -->
<RecordType>
    <fullName>Organization_Account</fullName>
    <label>Organization Account</label>
    <description>For corporate, foundation, or organizational giving</description>
    <active>true</active>
</RecordType>
```

#### Custom Fields

```xml
<!-- Household_Total_Donations__c -->
<CustomField>
    <fullName>Household_Total_Donations__c</fullName>
    <label>Household Total Donations</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <description>Rollup sum of all donations from this household</description>
</CustomField>

<!-- Household_Donation_Count__c -->
<CustomField>
    <fullName>Household_Donation_Count__c</fullName>
    <label>Household Donation Count</label>
    <type>Number</type>
    <precision>18</precision>
    <scale>0</scale>
    <description>Count of all donations from household members</description>
</CustomField>

<!-- Organization_Type__c -->
<CustomField>
    <fullName>Organization_Type__c</fullName>
    <label>Organization Type</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value><fullName>Corporate</fullName></value>
            <value><fullName>Foundation</fullName></value>
            <value><fullName>Government</fullName></value>
            <value><fullName>Educational Institution</fullName></value>
            <value><fullName>Religious Organization</fullName></value>
            <value><fullName>Other Nonprofit</fullName></value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Matching_Gift_Eligible__c -->
<CustomField>
    <fullName>Matching_Gift_Eligible__c</fullName>
    <label>Matching Gift Eligible</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <description>Organization provides matching gifts</description>
</CustomField>

<!-- Matching_Gift_Percentage__c -->
<CustomField>
    <fullName>Matching_Gift_Percentage__c</fullName>
    <label>Matching Gift %</label>
    <type>Percent</type>
    <precision>5</precision>
    <scale>2</scale>
    <description>Percentage of employee donation that org will match</description>
</CustomField>

<!-- Anonymous_Organization__c -->
<CustomField>
    <fullName>Anonymous_Organization__c</fullName>
    <label>Anonymous Organization</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <description>Hide organization from public donor lists</description>
</CustomField>
```

---

### Opportunity (Standard Object - Extended)

#### Record Types

```xml
<!-- One-Time Donation -->
<RecordType>
    <fullName>One_Time_Donation</fullName>
    <label>One-Time Donation</label>
    <description>Single, one-time donation</description>
    <active>true</active>
</RecordType>

<!-- Recurring Donation -->
<RecordType>
    <fullName>Recurring_Donation</fullName>
    <label>Recurring Donation</label>
    <description>Individual installment of a recurring donation schedule</description>
    <active>true</active>
</RecordType>

<!-- Peer-to-Peer Donation -->
<RecordType>
    <fullName>Peer_to_Peer_Donation</fullName>
    <label>Peer-to-Peer Donation</label>
    <description>Donation attributed to a P2P campaign participant</description>
    <active>true</active>
</RecordType>
```

#### Stage Values

```xml
<OpportunityStage>
    <stageName>Pledge</stageName>
    <probability>10</probability>
    <isClosed>false</isClosed>
    <isWon>false</isWon>
    <forecastCategory>Pipeline</forecastCategory>
</OpportunityStage>

<OpportunityStage>
    <stageName>Committed</stageName>
    <probability>50</probability>
    <isClosed>false</isClosed>
    <isWon>false</isWon>
    <forecastCategory>BestCase</forecastCategory>
</OpportunityStage>

<OpportunityStage>
    <stageName>Received</stageName>
    <probability>100</probability>
    <isClosed>true</isClosed>
    <isWon>true</isWon>
    <forecastCategory>Closed</forecastCategory>
</OpportunityStage>

<OpportunityStage>
    <stageName>Declined</stageName>
    <probability>0</probability>
    <isClosed>true</isClosed>
    <isWon>false</isWon>
    <forecastCategory>Omitted</forecastCategory>
</OpportunityStage>
```

#### Custom Fields

```xml
<!-- Donation_Type__c -->
<CustomField>
    <fullName>Donation_Type__c</fullName>
    <label>Donation Type</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value><fullName>One-Time</fullName><default>true</default></value>
            <value><fullName>Recurring</fullName></value>
            <value><fullName>Peer-to-Peer</fullName></value>
            <value><fullName>Matching Gift</fullName></value>
            <value><fullName>In-Kind</fullName></value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Payment_Method__c -->
<CustomField>
    <fullName>Payment_Method__c</fullName>
    <label>Payment Method</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value><fullName>Credit Card</fullName><default>true</default></value>
            <value><fullName>ACH/Bank Transfer</fullName></value>
            <value><fullName>Check</fullName></value>
            <value><fullName>Cash</fullName></value>
            <value><fullName>Wire Transfer</fullName></value>
            <value><fullName>PayPal</fullName></value>
            <value><fullName>Venmo</fullName></value>
            <value><fullName>Stock/Securities</fullName></value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Payment_Status__c -->
<CustomField>
    <fullName>Payment_Status__c</fullName>
    <label>Payment Status</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value><fullName>Pending</fullName><default>true</default></value>
            <value><fullName>Processing</fullName></value>
            <value><fullName>Completed</fullName></value>
            <value><fullName>Failed</fullName></value>
            <value><fullName>Refunded</fullName></value>
            <value><fullName>Partially Refunded</fullName></value>
            <value><fullName>Cancelled</fullName></value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Payment_Gateway_Transaction_ID__c -->
<CustomField>
    <fullName>Payment_Gateway_Transaction_ID__c</fullName>
    <label>Transaction ID</label>
    <type>Text</type>
    <length>100</length>
    <unique>false</unique>
    <externalId>true</externalId>
    <description>External payment processor transaction ID</description>
</CustomField>

<!-- Payment_Gateway__c -->
<CustomField>
    <fullName>Payment_Gateway__c</fullName>
    <label>Payment Gateway</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value><fullName>Stripe</fullName><default>true</default></value>
            <value><fullName>PayPal</fullName></value>
            <value><fullName>Square</fullName></value>
            <value><fullName>Authorize.Net</fullName></value>
            <value><fullName>Manual Entry</fullName></value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Donation_Date__c -->
<CustomField>
    <fullName>Donation_Date__c</fullName>
    <label>Donation Date</label>
    <type>Date</type>
    <required>false</required>
    <description>Actual date donor made donation (may differ from CloseDate)</description>
</CustomField>

<!-- Is_Anonymous__c -->
<CustomField>
    <fullName>Is_Anonymous__c</fullName>
    <label>Anonymous Donation</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <description>Hide donor from public donor lists</description>
</CustomField>

<!-- Tribute_Type__c -->
<CustomField>
    <fullName>Tribute_Type__c</fullName>
    <label>Tribute Type</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <value><fullName>None</fullName><default>true</default></value>
            <value><fullName>In Honor Of</fullName></value>
            <value><fullName>In Memory Of</fullName></value>
        </valueSetDefinition>
    </valueSet>
</CustomField>

<!-- Tribute_Name__c -->
<CustomField>
    <fullName>Tribute_Name__c</fullName>
    <label>Tribute Name</label>
    <type>Text</type>
    <length>255</length>
    <description>Name of person being honored or remembered</description>
</CustomField>

<!-- Tax_Receipt_Sent__c -->
<CustomField>
    <fullName>Tax_Receipt_Sent__c</fullName>
    <label>Tax Receipt Sent</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
</CustomField>

<!-- Tax_Receipt_Date__c -->
<CustomField>
    <fullName>Tax_Receipt_Date__c</fullName>
    <label>Tax Receipt Date</label>
    <type>Date</type>
</CustomField>

<!-- Tax_Deductible_Amount__c -->
<CustomField>
    <fullName>Tax_Deductible_Amount__c</fullName>
    <label>Tax Deductible Amount</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <description>Amount eligible for tax deduction (may differ from Amount)</description>
</CustomField>

<!-- Donor_Comments__c -->
<CustomField>
    <fullName>Donor_Comments__c</fullName>
    <label>Donor Comments</label>
    <type>LongTextArea</type>
    <length>32000</length>
    <visibleLines>3</visibleLines>
    <description>Comments or message from donor</description>
</CustomField>

<!-- Campaign_Participant__c -->
<CustomField>
    <fullName>Campaign_Participant__c</fullName>
    <label>Campaign Participant</label>
    <type>Lookup</type>
    <referenceTo>Campaign_Participant__c</referenceTo>
    <relationshipLabel>Donations</relationshipLabel>
    <relationshipName>Donations</relationshipName>
    <description>P2P participant this donation should be credited to</description>
</CustomField>

<!-- Parent_Recurring_Donation__c -->
<CustomField>
    <fullName>Parent_Recurring_Donation__c</fullName>
    <label>Parent Recurring Donation</label>
    <type>Lookup</type>
    <referenceTo>Recurring_Donation__c</referenceTo>
    <relationshipLabel>Donation Installments</relationshipLabel>
    <relationshipName>Installments</relationshipName>
    <description>Links this Opportunity to its recurring donation schedule</description>
</CustomField>
```

#### Validation Rules

```xml
<!-- Amount_Must_Be_Positive -->
<ValidationRule>
    <fullName>Amount_Must_Be_Positive</fullName>
    <active>true</active>
    <errorConditionFormula>Amount &lt;= 0</errorConditionFormula>
    <errorMessage>Donation amount must be greater than zero.</errorMessage>
    <errorDisplayField>Amount</errorDisplayField>
</ValidationRule>

<!-- Received_Date_Cannot_Be_Future -->
<ValidationRule>
    <fullName>Received_Date_Cannot_Be_Future</fullName>
    <active>true</active>
    <errorConditionFormula>
        AND(
            ISPICKVAL(StageName, "Received"),
            CloseDate &gt; TODAY()
        )
    </errorConditionFormula>
    <errorMessage>Close Date cannot be in the future for received donations.</errorMessage>
    <errorDisplayField>CloseDate</errorDisplayField>
</ValidationRule>

<!-- Tribute_Name_Required_If_Tribute_Type -->
<ValidationRule>
    <fullName>Tribute_Name_Required_If_Tribute_Type</fullName>
    <active>true</active>
    <errorConditionFormula>
        AND(
            NOT(ISPICKVAL(Tribute_Type__c, "None")),
            ISBLANK(Tribute_Name__c)
        )
    </errorConditionFormula>
    <errorMessage>Tribute Name is required when Tribute Type is specified.</errorMessage>
    <errorDisplayField>Tribute_Name__c</errorDisplayField>
</ValidationRule>
```

---

### Campaign (Standard Object - Extended)

#### Record Types

```xml
<RecordType>
    <fullName>General_Fundraising</fullName>
    <label>General Fundraising</label>
    <active>true</active>
</RecordType>

<RecordType>
    <fullName>Peer_to_Peer_Campaign</fullName>
    <label>Peer-to-Peer Campaign</label>
    <active>true</active>
</RecordType>

<RecordType>
    <fullName>Annual_Fund</fullName>
    <label>Annual Fund</label>
    <active>true</active>
</RecordType>

<RecordType>
    <fullName>Event_Fundraising</fullName>
    <label>Event Fundraising</label>
    <active>true</active>
</RecordType>
```

#### Custom Fields

```xml
<!-- Goal_Amount__c -->
<CustomField>
    <fullName>Goal_Amount__c</fullName>
    <label>Fundraising Goal</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <required>false</required>
</CustomField>

<!-- Goal_Donor_Count__c -->
<CustomField>
    <fullName>Goal_Donor_Count__c</fullName>
    <label>Donor Count Goal</label>
    <type>Number</type>
    <precision>18</precision>
    <scale>0</scale>
</CustomField>

<!-- Total_Raised__c -->
<CustomField>
    <fullName>Total_Raised__c</fullName>
    <label>Total Raised</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <description>Rollup sum of all received donations</description>
</CustomField>

<!-- Donation_Count__c -->
<CustomField>
    <fullName>Donation_Count__c</fullName>
    <label>Donation Count</label>
    <type>Number</type>
    <precision>18</precision>
    <scale>0</scale>
    <description>Count of all received donations</description>
</CustomField>

<!-- Unique_Donor_Count__c -->
<CustomField>
    <fullName>Unique_Donor_Count__c</fullName>
    <label>Unique Donors</label>
    <type>Number</type>
    <precision>18</precision>
    <scale>0</scale>
    <description>Count of unique donors (distinct ContactIds)</description>
</CustomField>

<!-- Percent_to_Goal__c -->
<CustomField>
    <fullName>Percent_to_Goal__c</fullName>
    <label>% to Goal</label>
    <type>Percent</type>
    <precision>5</precision>
    <scale>2</scale>
    <formula>
        IF(Goal_Amount__c &gt; 0,
            (Total_Raised__c / Goal_Amount__c) * 100,
            0
        )
    </formula>
</CustomField>

<!-- Campaign_Start_Date__c -->
<CustomField>
    <fullName>Campaign_Start_Date__c</fullName>
    <label>Campaign Start Date</label>
    <type>Date</type>
    <required>false</required>
</CustomField>

<!-- Campaign_End_Date__c -->
<CustomField>
    <fullName>Campaign_End_Date__c</fullName>
    <label>Campaign End Date</label>
    <type>Date</type>
    <required>false</required>
</CustomField>

<!-- Public_Portal_Enabled__c -->
<CustomField>
    <fullName>Public_Portal_Enabled__c</fullName>
    <label>Public Portal Enabled</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <description>Enable public donation page for this campaign</description>
</CustomField>

<!-- Public_Portal_URL__c -->
<CustomField>
    <fullName>Public_Portal_URL__c</fullName>
    <label>Public Portal URL</label>
    <type>Url</type>
    <description>Full URL to campaign donation page</description>
</CustomField>

<!-- Show_Donor_List__c -->
<CustomField>
    <fullName>Show_Donor_List__c</fullName>
    <label>Show Donor List</label>
    <type>Checkbox</type>
    <defaultValue>true</defaultValue>
    <description>Display donor list publicly</description>
</CustomField>

<!-- Show_Leaderboard__c -->
<CustomField>
    <fullName>Show_Leaderboard__c</fullName>
    <label>Show Leaderboard</label>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <description>Display top donors/fundraisers leaderboard</description>
</CustomField>

<!-- Min_Donation_Amount__c -->
<CustomField>
    <fullName>Min_Donation_Amount__c</fullName>
    <label>Minimum Donation</label>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <defaultValue>1.00</defaultValue>
</CustomField>

<!-- Suggested_Donation_Amounts__c -->
<CustomField>
    <fullName>Suggested_Donation_Amounts__c</fullName>
    <label>Suggested Amounts</label>
    <type>Text</type>
    <length>255</length>
    <description>Comma-separated amounts: 25,50,100,250,500</description>
</CustomField>

<!-- Enable_Recurring_Donations__c -->
<CustomField>
    <fullName>Enable_Recurring_Donations__c</fullName>
    <label>Enable Recurring</label>
    <type>Checkbox</type>
    <defaultValue>true</defaultValue>
    <description>Allow recurring donations for this campaign</description>
</CustomField>

<!-- Campaign_Hero_Image_URL__c -->
<CustomField>
    <fullName>Campaign_Hero_Image_URL__c</fullName>
    <label>Hero Image URL</label>
    <type>Url</type>
    <description>URL to campaign banner/hero image</description>
</CustomField>

<!-- Campaign_Story__c -->
<CustomField>
    <fullName>Campaign_Story__c</fullName>
    <label>Campaign Story</label>
    <type>LongTextArea</type>
    <length>32000</length>
    <visibleLines>5</visibleLines>
    <description>Campaign description and story for public page</description>
</CustomField>

<!-- Thank_You_Message__c -->
<CustomField>
    <fullName>Thank_You_Message__c</fullName>
    <label>Thank You Message</label>
    <type>LongTextArea</type>
    <length>32000</length>
    <visibleLines>3</visibleLines>
    <description>Custom thank you message shown after donation</description>
</CustomField>
```

---

## Custom Object Specifications

### Recurring_Donation__c

```xml
<CustomObject>
    <label>Recurring Donation</label>
    <pluralLabel>Recurring Donations</pluralLabel>
    <nameField>
        <label>Recurring Donation Name</label>
        <type>AutoNumber</type>
        <displayFormat>RD-{000000}</displayFormat>
        <startingNumber>1</startingNumber>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>Private</sharingModel>
    <enableReports>true</enableReports>
    <enableActivities>true</enableActivities>
    <enableHistory>true</enableHistory>
</CustomObject>
```

#### Fields

See architecture document for complete field list.

#### Validation Rules

```xml
<ValidationRule>
    <fullName>End_Date_After_Start_Date</fullName>
    <active>true</active>
    <errorConditionFormula>
        AND(
            NOT(ISBLANK(End_Date__c)),
            End_Date__c &lt; Start_Date__c
        )
    </errorConditionFormula>
    <errorMessage>End Date must be after Start Date</errorMessage>
</ValidationRule>

<ValidationRule>
    <fullName>Recurring_Amount_Positive</fullName>
    <active>true</active>
    <errorConditionFormula>Recurring_Amount__c &lt;= 0</errorConditionFormula>
    <errorMessage>Recurring Amount must be greater than zero</errorMessage>
</ValidationRule>
```

---

### Campaign_Participant__c

```xml
<CustomObject>
    <label>Campaign Participant</label>
    <pluralLabel>Campaign Participants</pluralLabel>
    <nameField>
        <label>Participant Name</label>
        <type>Text</type>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>ControlledByParent</sharingModel>
    <enableReports>true</enableReports>
    <enableActivities>true</enableActivities>
</CustomObject>
```

Master-Detail Relationship to Campaign with cascading delete.

---

### Payment_Transaction__c

```xml
<CustomObject>
    <label>Payment Transaction</label>
    <pluralLabel>Payment Transactions</pluralLabel>
    <nameField>
        <label>Transaction Number</label>
        <type>AutoNumber</type>
        <displayFormat>TXN-{000000}</displayFormat>
        <startingNumber>1</startingNumber>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>Private</sharingModel>
    <enableReports>true</enableReports>
</CustomObject>
```

---

## Relationship Diagram (Detailed)

```mermaid
erDiagram
    Contact ||--o{ Opportunity : "primary donor"
    Contact ||--o{ CampaignMember : "is member"
    Contact ||--o{ Recurring_Donation__c : "has schedule"
    Contact ||--o{ Campaign_Participant__c : "is participant"

    Account ||--o{ Contact : "contains"
    Account ||--o{ Opportunity : "organization donor"

    Campaign ||--o{ Opportunity : "tracks donations"
    Campaign ||--o{ CampaignMember : "has members"
    Campaign ||--|{ Campaign_Participant__c : "has participants"

    Campaign_Participant__c ||--o{ Opportunity : "receives credit"

    Recurring_Donation__c ||--o{ Opportunity : "generates installments"

    Opportunity ||--o{ Payment_Transaction__c : "has transactions"

    Opportunity ||--o{ OpportunityContactRole : "has roles"
    Contact ||--o{ OpportunityContactRole : "has roles"
```

---

## Indexes and Performance

### Recommended Custom Indexes

```sql
-- On Opportunity
CREATE INDEX idx_opp_donation_date ON Opportunity(Donation_Date__c)
CREATE INDEX idx_opp_campaign_stage ON Opportunity(CampaignId, StageName)
CREATE INDEX idx_opp_contact_stage ON Opportunity(ContactId, StageName)

-- On Campaign_Participant__c
CREATE INDEX idx_participant_campaign ON Campaign_Participant__c(Campaign__c, Participant_Status__c)

-- On Recurring_Donation__c
CREATE INDEX idx_recurring_next_date ON Recurring_Donation__c(Next_Installment_Date__c, Status__c)
```

---

**Document Version**: 1.0
**Last Updated**: 2025-11-05
