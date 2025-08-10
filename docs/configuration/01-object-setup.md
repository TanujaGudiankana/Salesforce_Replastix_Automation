# Object Setup Configuration Guide

This document provides step-by-step instructions for setting up the required Salesforce objects and custom fields for the RePlastix Innovations automation project.

## Overview

The automation system requires three main objects:
1. **Product2** (Standard Object) - Enhanced with custom fields for inventory management
2. **Order** (Standard Object) - Enhanced with custom fields for replenishment tracking
3. **Task** (Standard Object) - Enhanced with custom fields for stock alerts

## 1. Product2 Object Configuration

### Custom Fields to Create

#### Stock_Level__c
- **Field Type:** Number
- **Length:** 18
- **Decimal Places:** 2
- **Description:** Current stock level of the product
- **Help Text:** Enter the current quantity available in stock
- **Required:** Yes
- **Unique:** No
- **Default Value:** 0

#### Stock_Threshold__c
- **Field Type:** Number
- **Length:** 18
- **Decimal Places:** 2
- **Description:** Minimum stock level before triggering alerts
- **Help Text:** Stock level at which low stock alerts are triggered
- **Required:** Yes
- **Unique:** No
- **Default Value:** 10

#### Product_Owner__c
- **Field Type:** Lookup(User)
- **Description:** User responsible for managing this product
- **Help Text:** Select the user who should receive stock alerts
- **Required:** Yes
- **Unique:** No

#### Last_Replenishment_Date__c
- **Field Type:** Date/Time
- **Description:** Date and time of last stock replenishment
- **Help Text:** Automatically updated when stock is replenished
- **Required:** No
- **Unique:** No

### Page Layout Modifications
1. Add all custom fields to the Product2 page layout
2. Group related fields together (e.g., "Inventory Management" section)
3. Ensure Product_Owner__c is prominently displayed

## 2. Order Object Configuration

### Custom Fields to Create

#### Replenishment_Status__c
- **Field Type:** Picklist
- **Values:** 
  - Pending
  - Approved
  - Rejected
  - Completed
- **Description:** Current status of replenishment request
- **Help Text:** Tracks the approval and completion status
- **Required:** No
- **Default Value:** Pending

#### Low_Stock_Alert__c
- **Field Type:** Checkbox
- **Description:** Indicates if order was affected by low stock
- **Help Text:** Checkbox to track low stock impact
- **Required:** No
- **Default Value:** False

#### Replenishment_Request_Date__c
- **Field Type:** Date/Time
- **Description:** Date when replenishment was requested
- **Help Text:** Automatically set when low stock is detected
- **Required:** No

### Page Layout Modifications
1. Add custom fields to the Order page layout
2. Create a "Replenishment" section for the new fields
3. Ensure fields are visible to relevant user profiles

## 3. Task Object Configuration

### Custom Fields to Create

#### Related_Product__c
- **Field Type:** Lookup(Product2)
- **Description:** Product associated with this task
- **Help Text:** Links task to specific product for stock alerts
- **Required:** No
- **Unique:** No

#### Task_Type__c
- **Field Type:** Picklist
- **Values:**
  - Stock Alert
  - Replenishment Request
  - Approval Required
  - General
- **Description:** Categorizes the type of task
- **Help Text:** Helps organize and filter tasks
- **Required:** No
- **Default Value:** General

### Page Layout Modifications
1. Add custom fields to the Task page layout
2. Ensure Related_Product__c is visible for product-related tasks
3. Add Task_Type__c to task list views for filtering

## 4. Custom Object: Replenishment_Request__c

### Object Properties
- **Label:** Replenishment Request
- **Object Name:** Replenishment_Request__c
- **Description:** Tracks product replenishment requests and approvals
- **Deployment Status:** Deployed

### Custom Fields

#### Product__c
- **Field Type:** Lookup(Product2)
- **Description:** Product requiring replenishment
- **Required:** Yes

#### Quantity__c
- **Field Type:** Number
- **Length:** 18
- **Decimal Places:** 2
- **Description:** Quantity requested for replenishment
- **Required:** Yes

#### Requested_By__c
- **Field Type:** Lookup(User)
- **Description:** User who requested the replenishment
- **Required:** Yes

#### Status__c
- **Field Type:** Picklist
- **Values:**
  - Pending Approval
  - Approved
  - Rejected
  - Completed
- **Description:** Current status of the request
- **Default Value:** Pending Approval

#### Approver__c
- **Field Type:** Lookup(User)
- **Description:** User responsible for approving the request
- **Required:** No

#### Approval_Date__c
- **Field Type:** Date/Time
- **Description:** Date when request was approved/rejected
- **Required:** No

#### Rejection_Reason__c
- **Field Type:** Long Text Area
- **Length:** 32768
- **Description:** Reason for rejection if applicable
- **Required:** No

#### Order__c
- **Field Type:** Lookup(Order)
- **Description:** Related order that triggered the request
- **Required:** No

### Page Layout
1. Create a new page layout for Replenishment_Request__c
2. Organize fields in logical sections:
   - Request Details
   - Approval Information
   - Related Records

## 5. Validation Rules

### Product2 Validation Rules

#### Stock_Level_Negative
- **Error Condition:** Stock_Level__c < 0
- **Error Message:** Stock level cannot be negative. Please enter a valid quantity.

#### Stock_Threshold_Negative
- **Error Condition:** Stock_Threshold__c < 0
- **Error Message:** Stock threshold cannot be negative. Please enter a valid threshold.

### Order Validation Rules

#### Replenishment_Status_Validation
- **Error Condition:** Low_Stock_Alert__c = true AND ISBLANK(Replenishment_Status__c)
- **Error Message:** Replenishment status must be set when low stock alert is active.

## 6. Field-Level Security

### Profile Permissions
Ensure the following profiles have access to custom fields:

#### Warehouse Manager Profile
- **Product2:** Read, Edit (all custom fields)
- **Order:** Read, Edit (all custom fields)
- **Task:** Read, Edit (all custom fields)
- **Replenishment_Request__c:** Read, Edit, Create, Delete

#### Product Owner Profile
- **Product2:** Read, Edit (Stock_Level__c, Stock_Threshold__c, Product_Owner__c)
- **Order:** Read (all fields)
- **Task:** Read, Edit (Related_Product__c, Task_Type__c)
- **Replenishment_Request__c:** Read, Edit (Status__c, Approval_Date__c)

## 7. Next Steps

After completing the object setup:

1. **Create Page Layouts** for all objects
2. **Set up Validation Rules** to ensure data integrity
3. **Configure Field-Level Security** for user profiles
4. **Test the setup** by creating sample records
5. **Proceed to Flow Builder** configuration

## Troubleshooting

### Common Issues

1. **Field not visible on page layout**
   - Check field-level security settings
   - Verify page layout assignment to user profile

2. **Validation rule errors**
   - Test validation rules with sample data
   - Ensure error conditions are correctly written

3. **Lookup field not working**
   - Verify target object exists and is accessible
   - Check relationship field configuration

### Support

For additional help with object setup, refer to:
- Salesforce Object Manager documentation
- Trailhead modules on custom objects and fields
- Salesforce Developer documentation
