# Implementation Guide

## Purpose

This guide provides step-by-step instructions for implementing the peer-to-peer donation management solution in Salesforce org: ai-dev.

## Prerequisites

- Salesforce CLI (sf) installed and authenticated to ai-dev org
- GitHub repository: j-labbe/sf-ai-org cloned locally
- Visual Studio Code with Salesforce Extensions installed (recommended)
- Access to payment gateway account (Stripe recommended)

## Implementation Phases

### Phase 1: Foundation Setup (Week 1-2)

#### Step 1.1: Create Project Structure

```bash
# Navigate to project directory
cd /home/jlabbe/sf-test

# Initialize SFDX project
sf project generate --name sf-donation-platform

# Move to project directory
cd sf-donation-platform

# Create manifest folder
mkdir -p manifest

# Create package.xml
cat > manifest/package.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<Package xmlns="http://soap.sforce.com/2006/04/metadata">
    <types>
        <members>*</members>
        <name>ApexClass</name>
    </types>
    <types>
        <members>*</members>
        <name>ApexTrigger</name>
    </types>
    <types>
        <members>*</members>
        <name>LightningComponentBundle</name>
    </types>
    <types>
        <members>*</members>
        <name>Flow</name>
    </types>
    <types>
        <members>Contact</members>
        <members>Account</members>
        <members>Opportunity</members>
        <members>Campaign</members>
        <name>CustomObject</name>
    </types>
    <types>
        <members>*</members>
        <name>CustomMetadata</name>
    </types>
    <types>
        <members>*</members>
        <name>CustomSetting</name>
    </types>
    <version>65.0</version>
</Package>
EOF
```

#### Step 1.2: Create Custom Fields on Standard Objects

**Contact Custom Fields**

```bash
# Create Contact custom fields directory
mkdir -p force-app/main/default/objects/Contact/fields

# Create Donor_Type__c field
cat > force-app/main/default/objects/Contact/fields/Donor_Type__c.field-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Donor_Type__c</fullName>
    <label>Donor Type</label>
    <type>Picklist</type>
    <required>false</required>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <sorted>false</sorted>
            <value>
                <fullName>Individual</fullName>
                <default>true</default>
                <label>Individual</label>
            </value>
            <value>
                <fullName>Organization</fullName>
                <default>false</default>
                <label>Organization</label>
            </value>
            <value>
                <fullName>Foundation</fullName>
                <default>false</default>
                <label>Foundation</label>
            </value>
        </valueSetDefinition>
    </valueSet>
</CustomField>
EOF

# Create remaining Contact fields (follow pattern above)
# See data-model-detail.md for complete field definitions
```

**Opportunity Custom Fields**

```bash
mkdir -p force-app/main/default/objects/Opportunity/fields

# Create Donation_Type__c
cat > force-app/main/default/objects/Opportunity/fields/Donation_Type__c.field-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Donation_Type__c</fullName>
    <label>Donation Type</label>
    <type>Picklist</type>
    <required>false</required>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <sorted>false</sorted>
            <value>
                <fullName>One-Time</fullName>
                <default>true</default>
                <label>One-Time</label>
            </value>
            <value>
                <fullName>Recurring</fullName>
                <default>false</default>
                <label>Recurring</label>
            </value>
            <value>
                <fullName>Peer-to-Peer</fullName>
                <default>false</default>
                <label>Peer-to-Peer</label>
            </value>
            <value>
                <fullName>Matching Gift</fullName>
                <default>false</default>
                <label>Matching Gift</label>
            </value>
        </valueSetDefinition>
    </valueSet>
</CustomField>
EOF

# Continue creating all Opportunity custom fields
```

#### Step 1.3: Create Record Types

**Account Record Types**

```bash
mkdir -p force-app/main/default/objects/Account/recordTypes

cat > force-app/main/default/objects/Account/recordTypes/Household_Account.recordType-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<RecordType xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Household_Account</fullName>
    <active>true</active>
    <label>Household Account</label>
    <description>For family/household giving tracking</description>
</RecordType>
EOF

cat > force-app/main/default/objects/Account/recordTypes/Organization_Account.recordType-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<RecordType xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Organization_Account</fullName>
    <active>true</active>
    <label>Organization Account</label>
    <description>For corporate and foundation giving</description>
</RecordType>
EOF
```

**Opportunity Record Types**

```bash
mkdir -p force-app/main/default/objects/Opportunity/recordTypes

cat > force-app/main/default/objects/Opportunity/recordTypes/One_Time_Donation.recordType-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<RecordType xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>One_Time_Donation</fullName>
    <active>true</active>
    <label>One-Time Donation</label>
    <description>Single, one-time donation</description>
</RecordType>
EOF

# Create remaining Opportunity record types
```

#### Step 1.4: Create Custom Objects

**Recurring_Donation__c**

```bash
mkdir -p force-app/main/default/objects/Recurring_Donation__c

cat > force-app/main/default/objects/Recurring_Donation__c/Recurring_Donation__c.object-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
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
    <enableActivities>true</enableActivities>
    <enableBulkApi>true</enableBulkApi>
    <enableReports>true</enableReports>
    <enableHistory>true</enableHistory>
    <enableSearch>true</enableSearch>
</CustomObject>
EOF

# Create fields directory for Recurring_Donation__c
mkdir -p force-app/main/default/objects/Recurring_Donation__c/fields

# Create Contact__c lookup field
cat > force-app/main/default/objects/Recurring_Donation__c/fields/Contact__c.field-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Contact__c</fullName>
    <label>Donor</label>
    <referenceTo>Contact</referenceTo>
    <relationshipLabel>Recurring Donations</relationshipLabel>
    <relationshipName>Recurring_Donations</relationshipName>
    <required>true</required>
    <type>Lookup</type>
</CustomField>
EOF

# Continue creating all fields for Recurring_Donation__c
```

**Campaign_Participant__c**

```bash
mkdir -p force-app/main/default/objects/Campaign_Participant__c

cat > force-app/main/default/objects/Campaign_Participant__c/Campaign_Participant__c.object-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>Campaign Participant</label>
    <pluralLabel>Campaign Participants</pluralLabel>
    <nameField>
        <label>Participant Name</label>
        <type>Text</type>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>ControlledByParent</sharingModel>
    <enableActivities>true</enableActivities>
    <enableBulkApi>true</enableBulkApi>
    <enableReports>true</enableReports>
    <enableHistory>true</enableHistory>
    <enableSearch>true</enableSearch>
</CustomObject>
EOF

mkdir -p force-app/main/default/objects/Campaign_Participant__c/fields

# Create Campaign__c Master-Detail field
cat > force-app/main/default/objects/Campaign_Participant__c/fields/Campaign__c.field-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Campaign__c</fullName>
    <label>Campaign</label>
    <referenceTo>Campaign</referenceTo>
    <relationshipLabel>Campaign Participants</relationshipLabel>
    <relationshipName>Campaign_Participants</relationshipName>
    <relationshipOrder>0</relationshipOrder>
    <reparentableMasterDetail>false</reparentableMasterDetail>
    <required>true</required>
    <type>MasterDetail</type>
    <writeRequiresMasterRead>false</writeRequiresMasterRead>
</CustomField>
EOF

# Create remaining fields
```

**Payment_Transaction__c**

```bash
mkdir -p force-app/main/default/objects/Payment_Transaction__c

# Follow same pattern as above
```

#### Step 1.5: Deploy Metadata to Org

```bash
# Deploy all metadata
sf project deploy start --source-dir force-app --target-org ai-dev

# Verify deployment
sf project deploy report --target-org ai-dev
```

#### Step 1.6: Configure Security

**Create Permission Sets**

```bash
mkdir -p force-app/main/default/permissionsets

cat > force-app/main/default/permissionsets/Campaign_Manager.permissionset-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>Campaign Manager</label>
    <hasActivationRequired>false</hasActivationRequired>
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Campaign</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Campaign_Participant__c</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>
</PermissionSet>
EOF

# Deploy permission set
sf project deploy start --source-dir force-app/main/default/permissionsets --target-org ai-dev
```

**Set Organization-Wide Defaults**

```bash
# Using Salesforce UI (Setup > Sharing Settings):
# - Contact: Private
# - Account: Private
# - Opportunity: Private
# - Campaign: Public Read Only
# - Campaign_Participant__c: Controlled by Parent
# - Recurring_Donation__c: Private
```

---

### Phase 2: Payment Gateway Integration (Week 3-4)

#### Step 2.1: Set Up Stripe Account

1. Create Stripe account at https://stripe.com
2. Obtain API keys (Test mode initially)
3. Configure webhook endpoints

#### Step 2.2: Create Custom Metadata Type for Payment Gateway Config

```bash
mkdir -p force-app/main/default/customMetadata

cat > force-app/main/default/customMetadata/Payment_Gateway_Config.Stripe_Test.md-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomMetadata xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>Stripe Test</label>
    <protected>false</protected>
    <values>
        <field>Gateway_Name__c</field>
        <value xsi:type="xsd:string">Stripe</value>
    </values>
    <values>
        <field>Is_Active__c</field>
        <value xsi:type="xsd:boolean">true</value>
    </values>
    <values>
        <field>Default_Gateway__c</field>
        <value xsi:type="xsd:boolean">true</value>
    </values>
    <values>
        <field>Endpoint_URL__c</field>
        <value xsi:type="xsd:string">https://api.stripe.com</value>
    </values>
</CustomMetadata>
EOF
```

#### Step 2.3: Create PaymentGatewayService Interface

```bash
mkdir -p force-app/main/default/classes

cat > force-app/main/default/classes/PaymentGatewayService.cls << 'EOF'
public interface PaymentGatewayService {
    PaymentResult processPayment(PaymentRequest request);
    String tokenizePaymentMethod(PaymentMethodInfo method);
    RefundResult refundPayment(String transactionId, Decimal amount);
}
EOF

cat > force-app/main/default/classes/PaymentGatewayService.cls-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<ApexClass xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>65.0</apiVersion>
    <status>Active</status>
</ApexClass>
EOF
```

#### Step 2.4: Implement Stripe Service

```bash
cat > force-app/main/default/classes/StripeGatewayService.cls << 'EOF'
public class StripeGatewayService implements PaymentGatewayService {

    private static final String API_VERSION = 'v1';
    private String apiKey;
    private String endpoint;

    public StripeGatewayService() {
        // Load config from Custom Metadata
        Payment_Gateway_Config__mdt config = [
            SELECT API_Key__c, Endpoint_URL__c
            FROM Payment_Gateway_Config__mdt
            WHERE Gateway_Name__c = 'Stripe'
            AND Is_Active__c = true
            LIMIT 1
        ];
        this.apiKey = config.API_Key__c;
        this.endpoint = config.Endpoint_URL__c;
    }

    public PaymentResult processPayment(PaymentRequest request) {
        PaymentResult result = new PaymentResult();

        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(this.endpoint + '/v1/charges');
            req.setMethod('POST');
            req.setHeader('Authorization', 'Bearer ' + this.apiKey);
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');

            String body = 'amount=' + String.valueOf((request.amount * 100).intValue());
            body += '&currency=usd';
            body += '&source=' + EncodingUtil.urlEncode(request.paymentToken, 'UTF-8');
            body += '&description=' + EncodingUtil.urlEncode(request.description, 'UTF-8');

            req.setBody(body);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

                result.success = true;
                result.transactionId = (String) responseMap.get('id');
                result.amount = request.amount;
                result.status = 'Completed';
                result.message = 'Payment processed successfully';
            } else {
                result.success = false;
                result.status = 'Failed';
                result.message = 'Payment failed: ' + res.getBody();
            }

        } catch (Exception e) {
            result.success = false;
            result.status = 'Failed';
            result.message = 'Payment error: ' + e.getMessage();
        }

        return result;
    }

    public String tokenizePaymentMethod(PaymentMethodInfo method) {
        // Stripe tokenization happens client-side via Stripe.js
        // This method would validate the token
        return method.token;
    }

    public RefundResult refundPayment(String transactionId, Decimal amount) {
        RefundResult result = new RefundResult();

        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(this.endpoint + '/v1/refunds');
            req.setMethod('POST');
            req.setHeader('Authorization', 'Bearer ' + this.apiKey);
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');

            String body = 'charge=' + EncodingUtil.urlEncode(transactionId, 'UTF-8');
            if (amount != null) {
                body += '&amount=' + String.valueOf((amount * 100).intValue());
            }

            req.setBody(body);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

                result.success = true;
                result.refundId = (String) responseMap.get('id');
                result.amount = amount;
                result.message = 'Refund processed successfully';
            } else {
                result.success = false;
                result.message = 'Refund failed: ' + res.getBody();
            }

        } catch (Exception e) {
            result.success = false;
            result.message = 'Refund error: ' + e.getMessage();
        }

        return result;
    }

    // Inner classes for request/response
    public class PaymentResult {
        public Boolean success { get; set; }
        public String transactionId { get; set; }
        public Decimal amount { get; set; }
        public String status { get; set; }
        public String message { get; set; }
    }

    public class RefundResult {
        public Boolean success { get; set; }
        public String refundId { get; set; }
        public Decimal amount { get; set; }
        public String message { get; set; }
    }
}
EOF

cat > force-app/main/default/classes/StripeGatewayService.cls-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<ApexClass xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>65.0</apiVersion>
    <status>Active</status>
</ApexClass>
EOF
```

#### Step 2.5: Configure Remote Site Settings

```bash
# Via Salesforce UI (Setup > Remote Site Settings):
# Name: Stripe_API
# URL: https://api.stripe.com
# Active: Checked
```

---

### Phase 3: Core Donation Logic (Week 5-6)

#### Step 3.1: Create DonationService Apex Class

```bash
cat > force-app/main/default/classes/DonationService.cls << 'EOF'
public with sharing class DonationService {

    public class DonationRequest {
        @AuraEnabled public String firstName { get; set; }
        @AuraEnabled public String lastName { get; set; }
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String phone { get; set; }
        @AuraEnabled public Decimal amount { get; set; }
        @AuraEnabled public String campaignId { get; set; }
        @AuraEnabled public String participantId { get; set; }
        @AuraEnabled public String paymentToken { get; set; }
        @AuraEnabled public String paymentMethod { get; set; }
        @AuraEnabled public Boolean isAnonymous { get; set; }
        @AuraEnabled public Boolean isRecurring { get; set; }
        @AuraEnabled public String recurringFrequency { get; set; }
        @AuraEnabled public String comments { get; set; }
        @AuraEnabled public String tributeType { get; set; }
        @AuraEnabled public String tributeName { get; set; }
    }

    public class DonationResult {
        @AuraEnabled public Boolean success { get; set; }
        @AuraEnabled public String opportunityId { get; set; }
        @AuraEnabled public String recurringDonationId { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public String transactionId { get; set; }
    }

    @AuraEnabled
    public static DonationResult createDonation(DonationRequest request) {
        DonationResult result = new DonationResult();

        try {
            // 1. Create or update Contact
            Contact donor = createOrUpdateContact(request);

            // 2. Process payment
            StripeGatewayService.PaymentRequest paymentReq = new StripeGatewayService.PaymentRequest();
            paymentReq.amount = request.amount;
            paymentReq.paymentToken = request.paymentToken;
            paymentReq.description = 'Donation from ' + donor.Name;

            StripeGatewayService gateway = new StripeGatewayService();
            StripeGatewayService.PaymentResult paymentResult = gateway.processPayment(paymentReq);

            // 3. Create Opportunity
            Opportunity opp = new Opportunity();
            opp.Name = donor.Name + ' - ' + Date.today().format();
            opp.ContactId = donor.Id;
            opp.Amount = request.amount;
            opp.CloseDate = Date.today();
            opp.CampaignId = request.campaignId;
            opp.Donation_Type__c = request.isRecurring ? 'Recurring' : 'One-Time';
            opp.Payment_Method__c = request.paymentMethod;
            opp.Payment_Gateway__c = 'Stripe';
            opp.Is_Anonymous__c = request.isAnonymous != null ? request.isAnonymous : false;
            opp.Donor_Comments__c = request.comments;
            opp.Tribute_Type__c = request.tributeType;
            opp.Tribute_Name__c = request.tributeName;

            if (paymentResult.success) {
                opp.StageName = 'Received';
                opp.Payment_Status__c = 'Completed';
                opp.Payment_Gateway_Transaction_ID__c = paymentResult.transactionId;
            } else {
                opp.StageName = 'Declined';
                opp.Payment_Status__c = 'Failed';
            }

            if (request.participantId != null) {
                opp.Campaign_Participant__c = request.participantId;
            }

            insert opp;

            // 4. Log transaction
            Payment_Transaction__c txn = new Payment_Transaction__c();
            txn.Opportunity__c = opp.Id;
            txn.Transaction_Date__c = Datetime.now();
            txn.Amount__c = request.amount;
            txn.Payment_Gateway__c = 'Stripe';
            txn.Gateway_Transaction_ID__c = paymentResult.transactionId;
            txn.Gateway_Status__c = paymentResult.status;
            txn.Transaction_Type__c = paymentResult.success ? 'Charge' : 'Failed Charge';
            insert txn;

            // 5. Handle recurring if needed
            if (request.isRecurring && paymentResult.success) {
                Recurring_Donation__c recurring = new Recurring_Donation__c();
                recurring.Contact__c = donor.Id;
                recurring.Campaign__c = request.campaignId;
                recurring.Recurring_Amount__c = request.amount;
                recurring.Recurring_Frequency__c = request.recurringFrequency;
                recurring.Start_Date__c = Date.today();
                recurring.Status__c = 'Active';
                recurring.Payment_Method__c = request.paymentMethod;
                recurring.Payment_Gateway__c = 'Stripe';
                recurring.Payment_Token__c = request.paymentToken;
                recurring.Next_Installment_Date__c = calculateNextDate(Date.today(), request.recurringFrequency);
                insert recurring;

                // Link opportunity to recurring schedule
                opp.Parent_Recurring_Donation__c = recurring.Id;
                update opp;

                result.recurringDonationId = recurring.Id;
            }

            result.success = paymentResult.success;
            result.opportunityId = opp.Id;
            result.transactionId = paymentResult.transactionId;
            result.message = paymentResult.message;

        } catch (Exception e) {
            result.success = false;
            result.message = 'Error processing donation: ' + e.getMessage();
        }

        return result;
    }

    private static Contact createOrUpdateContact(DonationRequest request) {
        // Check for existing contact by email
        List<Contact> existingContacts = [
            SELECT Id, Total_Lifetime_Donations__c
            FROM Contact
            WHERE Email = :request.email
            LIMIT 1
        ];

        Contact con;
        if (!existingContacts.isEmpty()) {
            con = existingContacts[0];
        } else {
            con = new Contact();
            con.FirstName = request.firstName;
            con.LastName = request.lastName;
            con.Email = request.email;
            con.Phone = request.phone;
            con.Donor_Type__c = 'Individual';
            upsert con;
        }

        return con;
    }

    private static Date calculateNextDate(Date startDate, String frequency) {
        if (frequency == 'Monthly') {
            return startDate.addMonths(1);
        } else if (frequency == 'Quarterly') {
            return startDate.addMonths(3);
        } else if (frequency == 'Annual') {
            return startDate.addYears(1);
        }
        return startDate.addMonths(1); // Default to monthly
    }
}
EOF
```

#### Step 3.2: Create Opportunity Trigger

```bash
mkdir -p force-app/main/default/triggers

cat > force-app/main/default/triggers/OpportunityTrigger.trigger << 'EOF'
trigger OpportunityTrigger on Opportunity (after insert, after update) {
    OpportunityTriggerHandler.handle(Trigger.new, Trigger.oldMap, Trigger.operationType);
}
EOF

cat > force-app/main/default/triggers/OpportunityTrigger.trigger-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<ApexTrigger xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>65.0</apiVersion>
    <status>Active</status>
</ApexTrigger>
EOF

# Create trigger handler
cat > force-app/main/default/classes/OpportunityTriggerHandler.cls << 'EOF'
public class OpportunityTriggerHandler {

    public static void handle(List<Opportunity> newRecords, Map<Id, Opportunity> oldMap, System.TriggerOperation operation) {

        if (operation == System.TriggerOperation.AFTER_INSERT) {
            handleAfterInsert(newRecords);
        } else if (operation == System.TriggerOperation.AFTER_UPDATE) {
            handleAfterUpdate(newRecords, oldMap);
        }
    }

    private static void handleAfterInsert(List<Opportunity> newRecords) {
        Set<Id> campaignIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        List<CampaignMember> membersToCreate = new List<CampaignMember>();

        for (Opportunity opp : newRecords) {
            if (opp.StageName == 'Received' && opp.CampaignId != null) {
                campaignIds.add(opp.CampaignId);
                if (opp.ContactId != null) {
                    contactIds.add(opp.ContactId);
                }
            }
        }

        // Create campaign members if needed
        if (!campaignIds.isEmpty() && !contactIds.isEmpty()) {
            Map<String, CampaignMember> existingMembers = new Map<String, CampaignMember>();
            for (CampaignMember cm : [SELECT Id, CampaignId, ContactId FROM CampaignMember
                                      WHERE CampaignId IN :campaignIds AND ContactId IN :contactIds]) {
                existingMembers.put(cm.CampaignId + '-' + cm.ContactId, cm);
            }

            for (Opportunity opp : newRecords) {
                if (opp.CampaignId != null && opp.ContactId != null) {
                    String key = opp.CampaignId + '-' + opp.ContactId;
                    if (!existingMembers.containsKey(key)) {
                        CampaignMember cm = new CampaignMember();
                        cm.CampaignId = opp.CampaignId;
                        cm.ContactId = opp.ContactId;
                        cm.Status = 'Responded';
                        membersToCreate.add(cm);
                    }
                }
            }

            if (!membersToCreate.isEmpty()) {
                insert membersToCreate;
            }
        }

        // Update campaign stats asynchronously
        if (!campaignIds.isEmpty()) {
            CampaignStatsAggregator.updateCampaignStatsAsync(campaignIds);
        }

        // Update contact rollups
        if (!contactIds.isEmpty()) {
            updateContactRollups(contactIds);
        }
    }

    private static void handleAfterUpdate(List<Opportunity> newRecords, Map<Id, Opportunity> oldMap) {
        Set<Id> campaignIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();

        for (Opportunity opp : newRecords) {
            Opportunity oldOpp = oldMap.get(opp.Id);

            // Check if stage changed to Received
            if (opp.StageName == 'Received' && oldOpp.StageName != 'Received') {
                if (opp.CampaignId != null) {
                    campaignIds.add(opp.CampaignId);
                }
                if (opp.ContactId != null) {
                    contactIds.add(opp.ContactId);
                }
            }

            // Check if amount changed
            if (opp.Amount != oldOpp.Amount && opp.StageName == 'Received') {
                if (opp.CampaignId != null) {
                    campaignIds.add(opp.CampaignId);
                }
                if (opp.ContactId != null) {
                    contactIds.add(opp.ContactId);
                }
            }
        }

        if (!campaignIds.isEmpty()) {
            CampaignStatsAggregator.updateCampaignStatsAsync(campaignIds);
        }

        if (!contactIds.isEmpty()) {
            updateContactRollups(contactIds);
        }
    }

    private static void updateContactRollups(Set<Id> contactIds) {
        // This would typically be done via a queueable or future method
        // For now, implementing synchronously

        List<Contact> contactsToUpdate = new List<Contact>();

        for (AggregateResult ar : [
            SELECT ContactId,
                   SUM(Amount) totalAmount,
                   COUNT(Id) donationCount,
                   MIN(CloseDate) firstDonation,
                   MAX(CloseDate) lastDonation,
                   MAX(Amount) largestDonation
            FROM Opportunity
            WHERE ContactId IN :contactIds
            AND StageName = 'Received'
            GROUP BY ContactId
        ]) {
            Contact con = new Contact(Id = (Id)ar.get('ContactId'));
            con.Total_Lifetime_Donations__c = (Decimal)ar.get('totalAmount');
            con.Total_Donation_Count__c = (Decimal)ar.get('donationCount');
            con.First_Donation_Date__c = (Date)ar.get('firstDonation');
            con.Last_Donation_Date__c = (Date)ar.get('lastDonation');
            con.Largest_Donation_Amount__c = (Decimal)ar.get('largestDonation');
            contactsToUpdate.add(con);
        }

        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }
}
EOF
```

---

## Testing Instructions

### Unit Testing

```bash
# Run all tests
sf apex run test --test-level RunLocalTests --target-org ai-dev --result-format human

# Run specific test class
sf apex run test --tests DonationServiceTest --target-org ai-dev --result-format human

# Get code coverage
sf apex get test --code-coverage --target-org ai-dev
```

### Manual Testing Checklist

1. **Donation Submission**
   - [ ] Submit one-time donation as guest user
   - [ ] Submit recurring donation
   - [ ] Submit anonymous donation
   - [ ] Submit tribute donation
   - [ ] Verify payment processing
   - [ ] Verify email receipts

2. **Campaign Management**
   - [ ] Create new campaign
   - [ ] View campaign statistics
   - [ ] View donor list
   - [ ] View leaderboard

3. **P2P Functionality**
   - [ ] Register as participant
   - [ ] Submit donation to participant
   - [ ] Verify attribution

---

## Deployment to Production

```bash
# 1. Create deployment package
sf project deploy start --source-dir force-app --target-org production-org

# 2. Run deployment validation
sf project deploy validate --source-dir force-app --test-level RunLocalTests --target-org production-org

# 3. Deploy with tests
sf project deploy start --source-dir force-app --test-level RunLocalTests --target-org production-org

# 4. Monitor deployment
sf project deploy report --target-org production-org
```

---

**Document Version**: 1.0
**Last Updated**: 2025-11-05
