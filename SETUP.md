# RePlastix Innovations - Setup Guide

## Quick Start

This guide will walk you through setting up the RePlastix Innovations Salesforce automation project in your org.

## Prerequisites

- Salesforce Developer Edition org (or higher)
- System Administrator access
- Salesforce CLI installed
- Basic understanding of Salesforce administration

## Installation Steps

### 1. Install Salesforce CLI

#### Windows (PowerShell)
```powershell
# Install via npm
npm install --global @salesforce/cli

# Or download from official site
# https://developer.salesforce.com/tools/sfdxcli
```

#### macOS/Linux
```bash
# Install via npm
npm install --global @salesforce/cli

# Or via Homebrew (macOS)
brew install salesforce-cli
```

### 2. Clone the Project

```bash
git clone <repository-url>
cd salesforce-replastix-automation
```

### 3. Authenticate to Salesforce

```bash
# Login to your org
sf org login web --instance-url https://login.salesforce.com --alias replastix-dev
```

### 4. Deploy Components

#### Option A: Use Deployment Scripts

**Windows:**
```powershell
.\deploy.ps1 -Username "your-email@domain.com" -Password "your-password"
```

**macOS/Linux:**
```bash
chmod +x deploy.sh
./deploy.sh
```

#### Option B: Manual Deployment

```bash
# Deploy Apex classes
sf project deploy start --source-dir src/apex --target-org replastix-dev

# Deploy Flows
sf project deploy start --source-dir src/flows --target-org replastix-dev

# Run tests
sf apex run test --class-names "InventoryTriggerTest,ReplenishmentHandlerTest" --target-org replastix-dev
```

## Configuration Steps

### 1. Set Up Custom Fields

#### Product2 Object
1. Go to **Setup** → **Object Manager** → **Product**
2. Click **Fields & Relationships**
3. Create the following custom fields:

| Field Name | API Name | Type | Description |
|------------|----------|------|-------------|
| Stock Level | Stock_Level__c | Number(18,0) | Current stock quantity |
| Stock Threshold | Stock_Threshold__c | Number(18,0) | Minimum stock level |
| Product Owner | Product_Owner__c | Lookup(User) | User responsible for the product |
| Last Replenishment Date | Last_Replenishment_Date__c | Date/Time | Date of last replenishment |

#### Order Object
1. Go to **Setup** → **Object Manager** → **Order**
2. Click **Fields & Relationships**
3. Create the following custom fields:

| Field Name | API Name | Type | Description |
|------------|----------|------|-------------|
| Replenishment Status | Replenishment_Status__c | Picklist | Pending, Approved, Rejected, Completed |
| Low Stock Alert | Low_Stock_Alert__c | Checkbox | Indicates low stock situation |
| Replenishment Request Date | Replenishment_Request_Date__c | Date/Time | Date of replenishment request |

#### Task Object
1. Go to **Setup** → **Object Manager** → **Task**
2. Click **Fields & Relationships**
3. Create the following custom fields:

| Field Name | API Name | Type | Description |
|------------|----------|------|-------------|
| Related Product | Related_Product__c | Lookup(Product2) | Associated product |
| Task Type | Task_Type__c | Picklist | Stock Alert, Replenishment, General |

### 2. Create Picklist Values

#### Replenishment Status Picklist
- Pending
- Approved
- Rejected
- Completed

#### Task Type Picklist
- Stock Alert
- Replenishment
- General

### 3. Set Up Profiles

#### Warehouse Manager Profile
1. Go to **Setup** → **Profiles**
2. Create or edit the Warehouse Manager profile
3. Set object permissions:
   - Product2: Read, Create, Edit, Delete
   - Order: Read, Create, Edit
   - Task: Read, Create, Edit
4. Set field permissions for all custom fields

#### Product Owner Profile
1. Create or edit the Product Owner profile
2. Set object permissions:
   - Product2: Read, Edit
   - Task: Read, Create, Edit
3. Set field permissions for stock-related fields

### 4. Configure Role Hierarchy

1. Go to **Setup** → **Users** → **Roles**
2. Create the following role hierarchy:
   ```
   CEO
   ├── Operations Manager
   │   ├── Warehouse Manager
   │   │   ├── Warehouse Staff
   │   │   └── Inventory Specialist
   │   └── Product Manager
   │       └── Product Owner
   └── Sales Manager
       └── Sales Representative
   ```

### 5. Set Up Email Templates

1. Go to **Setup** → **Communication Templates** → **Email Templates**
2. Create templates for:
   - Low Stock Alert
   - Replenishment Approval Request
   - Replenishment Status Update

## Testing the Setup

### 1. Create Test Data

#### Test Product
1. Go to **Products** tab
2. Create a new product
3. Set Stock Level to 5
4. Set Stock Threshold to 10
5. Assign a Product Owner

#### Test Order
1. Go to **Orders** tab
2. Create a new order
3. Check the "Low Stock Alert" checkbox
4. Save the order

### 2. Verify Automation

1. **Stock Threshold Flow**: Update the product's stock level to below threshold
2. **Task Creation**: Verify that a task is created
3. **Email Notifications**: Check for email delivery
4. **Approval Process**: Test the replenishment approval workflow

### 3. Run Tests

```bash
# Run all tests
sf apex run test --target-org replastix-dev

# Run specific test classes
sf apex run test --class-names "InventoryTriggerTest,ReplenishmentHandlerTest" --target-org replastix-dev
```

## Troubleshooting

### Common Issues

#### Deployment Errors
- Check API version compatibility
- Verify field references in Apex code
- Ensure proper test coverage (75% minimum)

#### Flow Activation Issues
- Check trigger conditions
- Verify field permissions
- Test flows manually before activation

#### Email Delivery Problems
- Check email deliverability settings
- Verify email template configuration
- Check user email preferences

### Getting Help

1. Check the [Troubleshooting section](README.md#troubleshooting) in the README
2. Review the [Configuration Guides](docs/configuration/) in the docs folder
3. Create an issue in the GitHub repository
4. Contact the development team

## Next Steps

After successful setup:

1. **Customize Flows**: Modify flow logic to match your business requirements
2. **Add Users**: Assign users to appropriate profiles and roles
3. **Configure Dashboards**: Create reports and dashboards for monitoring
4. **Train Users**: Provide training on the new automation features
5. **Monitor Performance**: Track automation execution and performance

## Support

For additional support:
- [Salesforce Developer Documentation](https://developer.salesforce.com/docs/)
- [Salesforce Trailhead](https://trailhead.salesforce.com/)
- [Salesforce Developer Community](https://developer.salesforce.com/forums/)

---

**Last Updated**: December 2024  
**Version**: 1.4.0
