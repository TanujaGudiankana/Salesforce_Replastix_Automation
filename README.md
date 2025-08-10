# RePlastix Innovations - Salesforce Automation Project

## Project Overview

RePlastix Innovations is a plastic waste recycling company that leverages Salesforce automation to streamline their operations. This project demonstrates comprehensive automation solutions for inventory management, order processing, and workflow management.

### Key Automation Features

1. **Inventory Management Automation**
   - Automatic stock threshold monitoring
   - Task creation for low stock items
   - Real-time inventory alerts

2. **Order Management System**
   - Automated order status updates
   - Low stock replenishment requests
   - Order workflow automation

3. **Email Notification System**
   - Automated replenishment approval notifications
   - Warehouse manager alerts
   - Custom email templates

4. **Data Security & Access Control**
   - Role-based access control
   - Profile-based permissions
   - Data visibility rules

5. **Reporting & Analytics**
   - KPI dashboards
   - Sustainability metrics
   - Operational reports

## Project Structure

```
salesforce-replastix-automation/
├── README.md
├── src/
│   ├── apex/
│   │   ├── InventoryTrigger.cls
│   │   ├── InventoryTriggerHandler.cls
│   │   ├── InventoryTriggerTest.cls
│   │   ├── ReplenishmentHandler.cls
│   │   ├── ReplenishmentHandlerTest.cls
│   │   └── EmailNotificationService.cls
│   └── flows/
│       ├── StockThresholdFlow.json
│       ├── ReplenishmentApprovalFlow.json
│       └── OrderStatusUpdateFlow.json
└── docs/
    ├── screenshots/
    │   ├── 01-object-setup.png
    │   ├── 02-profile-setup.png
    │   ├── 03-role-hierarchy.png
    │   ├── 04-stock-threshold-flow.png
    │   ├── 05-replenishment-approval-flow.png
    │   ├── 06-apex-deployment.png
    │   ├── 07-test-execution.png
    │   └── 08-dashboard-overview.png
    └── configuration/
        ├── 01-object-setup.md
        ├── 02-profile-setup.md
        ├── 03-flow-builder-setup.md
        └── 04-apex-deployment.md
```

## Prerequisites

- Salesforce Developer Edition org
- System Administrator access
- Basic understanding of Salesforce administration
- Developer Console access

## Quick Start Guide

### 1. Clone and Setup
```bash
git clone <repository-url>
cd salesforce-replastix-automation
```

### 2. Deploy Components
Follow the deployment instructions in the [Apex Deployment Guide](docs/configuration/04-apex-deployment.md)

### 3. Configure Flows
Set up automation flows using the [Flow Builder Setup Guide](docs/configuration/03-flow-builder-setup.md)

### 4. Test the System
Run the test classes to verify everything is working correctly

## Salesforce Setup Instructions

### 1. Object Setup

#### Product Object
- **API Name**: `Product2`
- **Label**: Product
- **Fields to Add**:
  - `Stock_Level__c` (Number, 18, 0)
  - `Stock_Threshold__c` (Number, 18, 0)
  - `Product_Owner__c` (Lookup to User)
  - `Last_Replenishment_Date__c` (Date/Time)

#### Order Object
- **API Name**: `Order`
- **Fields to Add**:
  - `Replenishment_Status__c` (Picklist: Pending, Approved, Rejected, Completed)
  - `Low_Stock_Alert__c` (Checkbox)
  - `Replenishment_Request_Date__c` (Date/Time)

#### Task Object
- **API Name**: `Task`
- **Fields to Add**:
  - `Related_Product__c` (Lookup to Product2)
  - `Task_Type__c` (Picklist: Stock Alert, Replenishment, General)

### 2. Field Configuration

#### Product2 Object Fields
```xml
<fields>
    <fullName>Stock_Level__c</fullName>
    <externalId>false</externalId>
    <label>Stock Level</label>
    <precision>18</precision>
    <required>false</required>
    <scale>0</scale>
    <type>Number</type>
    <unique>false</unique>
</fields>

<fields>
    <fullName>Stock_Threshold__c</fullName>
    <externalId>false</externalId>
    <label>Stock Threshold</label>
    <precision>18</precision>
    <required>false</required>
    <scale>0</scale>
    <type>Number</type>
    <unique>false</unique>
</fields>
```

### 3. Profile Setup

#### Warehouse Manager Profile
- **Object Permissions**:
  - Product2: Read, Create, Edit, Delete
  - Order: Read, Create, Edit
  - Task: Read, Create, Edit
- **Field Permissions**:
  - All custom fields: Read, Edit
- **System Permissions**:
  - View Setup and Configuration
  - Run Reports

#### Product Owner Profile
- **Object Permissions**:
  - Product2: Read, Edit
  - Task: Read, Create, Edit
- **Field Permissions**:
  - Stock_Level__c: Read, Edit
  - Stock_Threshold__c: Read, Edit

### 4. Role Hierarchy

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
