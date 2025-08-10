# Flow Builder Setup Configuration Guide

This document provides step-by-step instructions for setting up the three main flows in Salesforce Flow Builder for the RePlastix Innovations automation project.

## Overview

The automation system uses three key flows to handle different aspects of inventory management:
1. **Stock Threshold Flow** - Monitors product stock levels and creates tasks
2. **Replenishment Approval Flow** - Handles approval process for replenishment requests
3. **Order Status Update Flow** - Updates order status when stock is low

## 1. Stock Threshold Flow Setup

### Flow Purpose
Automatically creates a task for the product owner when a product's stock level falls below the defined threshold.

### Step-by-Step Setup

#### Step 1: Create New Flow
1. Navigate to **Setup > Flows**
2. Click **New Flow**
3. Select **Record-Triggered Flow**
4. Click **Next**

#### Step 2: Configure Flow Properties
- **Flow Label:** Stock Threshold Flow
- **Flow API Name:** Stock_Threshold_Flow
- **Description:** Creates tasks when product stock falls below threshold
- **Trigger:** After Update
- **Object:** Product2
- **Optimization:** Run only when specified conditions are met
- **Condition:** Stock_Level__c <= Stock_Threshold__c

#### Step 3: Add Decision Element
1. Drag **Decision** element to canvas
2. Configure:
   - **Label:** Is Stock Below Threshold?
   - **API Name:** Decision_Stock_Check
   - **Outcome Label:** Stock Below Threshold
   - **Condition:** Stock_Level__c <= Stock_Threshold__c
   - **Default Outcome:** No

#### Step 4: Add Create Records Element
1. Drag **Create Records** element to canvas
2. Configure:
   - **Label:** Create Task
   - **API Name:** Create_Task
   - **Object:** Task
   - **Field Values:**
     - **Subject:** Low Stock Alert - {!Product2.Name}
     - **WhatId:** {!Product2.Id}
     - **Status:** Open
     - **Priority:** High
     - **Type:** Stock Alert
     - **Description:** Product stock level ({!Product2.Stock_Level__c}) is below threshold ({!Product2.Stock_Threshold__c})
     - **OwnerId:** {!Product2.Product_Owner__c}
     - **Related_Product__c:** {!Product2.Id}
     - **Task_Type__c:** Stock Alert

#### Step 5: Connect Elements
1. Connect **Start** to **Decision**
2. Connect **Decision** "Stock Below Threshold" outcome to **Create Task**
3. Connect **Create Task** to **End**

#### Step 6: Save and Activate
1. Click **Save**
2. Click **Activate**
3. Confirm activation

### Flow Logic Summary
```
Start → Decision (Stock <= Threshold?) → Create Task → End
```

## 2. Replenishment Approval Flow Setup

### Flow Purpose
Handles the approval process for replenishment requests and sends appropriate notifications.

### Step-by-Step Setup

#### Step 1: Create New Flow
1. Navigate to **Setup > Flows**
2. Click **New Flow**
3. Select **Record-Triggered Flow**
4. Click **Next**

#### Step 2: Configure Flow Properties
- **Flow Label:** Replenishment Approval Flow
- **Flow API Name:** Replenishment_Approval_Flow
- **Description:** Processes replenishment request approvals and notifications
- **Trigger:** After Update
- **Object:** Replenishment_Request__c
- **Optimization:** Run only when specified conditions are met
- **Condition:** Status__c is changed

#### Step 3: Add Decision Element
1. Drag **Decision** element to canvas
2. Configure:
   - **Label:** Approval Status
   - **API Name:** Decision_Approval_Status
   - **Outcome Label:** Approved
   - **Condition:** Status__c = "Approved"
   - **Default Outcome:** Rejected

#### Step 4: Add Update Records Element (Approved Path)
1. Drag **Update Records** element to canvas
2. Configure:
   - **Label:** Update Order Status
   - **API Name:** Update_Order_Status
   - **Object:** Order
   - **Filter:** Id = {!Replenishment_Request__c.Order__c}
   - **Field Values:**
     - **Status:** Pending Replenishment
     - **Replenishment_Status__c:** Approved

#### Step 5: Add Send Email Element (Rejected Path)
1. Drag **Send Email** element to canvas
2. Configure:
   - **Label:** Send Rejection Email
   - **API Name:** Send_Rejection_Email
   - **Email Template:** (Create custom template)
   - **Recipients:** {!Replenishment_Request__c.Requested_By__c}
   - **Subject:** Replenishment Request Rejected - {!Replenishment_Request__c.Product__r.Name}
   - **Body:** Your replenishment request has been rejected. Product: {!Replenishment_Request__c.Product__r.Name}, Quantity: {!Replenishment_Request__c.Quantity__c}, Reason: {!Replenishment_Request__c.Rejection_Reason__c}

#### Step 6: Connect Elements
1. Connect **Start** to **Decision**
2. Connect **Decision** "Approved" outcome to **Update Order Status**
3. Connect **Decision** "Rejected" outcome to **Send Rejection Email**
4. Connect both paths to **End**

#### Step 7: Save and Activate
1. Click **Save**
2. Click **Activate**
3. Confirm activation

### Flow Logic Summary
```
Start → Decision (Status?) → Update Order (Approved) → End
                ↓
            Send Email (Rejected) → End
```

## 3. Order Status Update Flow Setup

### Flow Purpose
Updates order status and creates replenishment requests when stock is low during order creation.

### Step-by-Step Setup

#### Step 1: Create New Flow
1. Navigate to **Setup > Flows**
2. Click **New Flow**
3. Select **Record-Triggered Flow**
4. Click **Next**

#### Step 2: Configure Flow Properties
- **Flow Label:** Order Status Update Flow
- **Flow API Name:** Order_Status_Update_Flow
- **Description:** Updates order status and creates replenishment requests for low stock
- **Trigger:** After Insert
- **Object:** Order
- **Optimization:** Run only when specified conditions are met
- **Condition:** Product__r.Stock_Level__c <= Product__r.Stock_Threshold__c

#### Step 3: Add Decision Element
1. Drag **Decision** element to canvas
2. Configure:
   - **Label:** Is Stock Low?
   - **API Name:** Decision_Low_Stock_Check
   - **Outcome Label:** Stock Below Threshold
   - **Condition:** Product__r.Stock_Level__c <= Product__r.Stock_Threshold__c
   - **Default Outcome:** No

#### Step 4: Add Create Records Element
1. Drag **Create Records** element to canvas
2. Configure:
   - **Label:** Create Replenishment Request
   - **API Name:** Create_Replenishment_Request
   - **Object:** Replenishment_Request__c
   - **Field Values:**
     - **Product__c:** {!Order.Product__c}
     - **Quantity__c:** {!Order.Quantity}
     - **Requested_By__c:** {!Order.CreatedById}
     - **Status__c:** Pending Approval
     - **Order__c:** {!Order.Id}

#### Step 5: Add Update Records Element
1. Drag **Update Records** element to canvas
2. Configure:
   - **Label:** Update Order Fields
   - **API Name:** Update_Order_Fields
   - **Object:** Order
   - **Filter:** Id = {!Order.Id}
   - **Field Values:**
     - **Low_Stock_Alert__c:** true
     - **Replenishment_Status__c:** Pending
     - **Replenishment_Request_Date__c:** {!$Flow.CurrentDateTime}

#### Step 6: Add Send Email Element
1. Drag **Send Email** element to canvas
2. Configure:
   - **Label:** Send Low Stock Notification
   - **API Name:** Send_Low_Stock_Notification
   - **Email Template:** (Create custom template)
   - **Recipients:** warehouse@replastix.com
   - **Subject:** Low Stock Alert - Order {!Order.OrderNumber} Affected
   - **Body:** Order {!Order.OrderNumber} has been affected by low stock. Product: {!Order.Product__r.Name}, Current Stock: {!Order.Product__r.Stock_Level__c}, Threshold: {!Order.Product__r.Stock_Threshold__c}. A replenishment request has been created.

#### Step 7: Connect Elements
1. Connect **Start** to **Decision**
2. Connect **Decision** "Stock Below Threshold" outcome to **Create Replenishment Request**
3. Connect **Create Replenishment Request** to **Update Order Fields**
4. Connect **Update Order Fields** to **Send Low Stock Notification**
5. Connect **Send Low Stock Notification** to **End**

#### Step 8: Save and Activate
1. Click **Save**
2. Click **Activate**
3. Confirm activation

### Flow Logic Summary
```
Start → Decision (Stock Low?) → Create Request → Update Order → Send Email → End
```

## 4. Email Templates Setup

### Creating Custom Email Templates

#### Low Stock Alert Template
1. Navigate to **Setup > Email Templates**
2. Click **New Template**
3. Configure:
   - **Template Type:** Text
   - **Template Name:** Low Stock Alert
   - **Subject:** Low Stock Alert - {!Product2.Name}
   - **Body:** Product {!Product2.Name} stock level ({!Product2.Stock_Level__c}) is below threshold ({!Product2.Stock_Threshold__c}). Please review and take action.

#### Replenishment Approval Template
1. Click **New Template**
2. Configure:
   - **Template Type:** Text
   - **Template Name:** Replenishment Approval Required
   - **Subject:** Replenishment Request Approval Required - {!Replenishment_Request__c.Product__r.Name}
   - **Body:** A replenishment request requires your approval. Product: {!Replenishment_Request__c.Product__r.Name}, Quantity: {!Replenishment_Request__c.Quantity__c}, Requested By: {!Replenishment_Request__c.Requested_By__c}

## 5. Testing the Flows

### Test Scenarios

#### Stock Threshold Flow Test
1. Create a Product2 record with:
   - Stock_Level__c = 5
   - Stock_Threshold__c = 10
   - Product_Owner__c = [User ID]
2. Update Stock_Level__c to 3
3. Verify task creation

#### Replenishment Approval Flow Test
1. Create a Replenishment_Request__c record
2. Update Status__c to "Approved"
3. Verify order status update
4. Update Status__c to "Rejected"
5. Verify email notification

#### Order Status Update Flow Test
1. Create an Order record for a product with low stock
2. Verify replenishment request creation
3. Verify order field updates
4. Verify email notification

## 6. Troubleshooting

### Common Issues

1. **Flow not triggering:**
   - Check trigger conditions
   - Verify object and field references
   - Review flow optimization settings

2. **Email not sending:**
   - Check email template configuration
   - Verify recipient field values
   - Review organization email settings

3. **Records not creating/updating:**
   - Check field-level security
   - Verify object permissions
   - Review validation rules

### Debug Steps

1. **Enable Flow Debug:**
   - Go to Setup > Flows
   - Click on the flow
   - Click **Debug** button
   - Run test scenario

2. **Check Flow History:**
   - Navigate to Setup > Flows
   - Click on the flow
   - Click **History** tab
   - Review execution logs

## 7. Best Practices

### Flow Design
1. **Keep flows simple** - One flow per business process
2. **Use meaningful labels** for all elements
3. **Add descriptions** to document flow purpose
4. **Test thoroughly** before activation

### Performance
1. **Optimize triggers** to run only when necessary
2. **Limit bulk operations** in flows
3. **Use efficient queries** for record lookups
4. **Monitor flow execution** times

### Maintenance
1. **Document all flows** with clear descriptions
2. **Version control** flow changes
3. **Regular testing** after org changes
4. **Monitor error logs** for issues

## 8. Next Steps

After completing flow setup:

1. **Test all flows** with sample data
2. **Deploy Apex code** for additional automation
3. **Create dashboards** to monitor flow execution
4. **Train users** on new automation features
5. **Monitor performance** and optimize as needed

## Support Resources

- Salesforce Flow Builder documentation
- Trailhead: Flow Builder modules
- Salesforce Help & Training
- Community forums for specific flow issues
- Salesforce Developer documentation
