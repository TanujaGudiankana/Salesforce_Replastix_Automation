# Profile and Role Setup Configuration Guide

This document provides step-by-step instructions for setting up Salesforce profiles and roles for the RePlastix Innovations automation project.

## Overview

The automation system requires specific user profiles and roles to ensure proper data access and security. This setup creates a hierarchical structure that controls who can view, edit, and manage different aspects of the inventory and order management system.

## 1. Role Hierarchy Setup

### Role Structure
```
CEO
├── Operations Manager
    ├── Warehouse Manager
    └── Product Owner
```

### Creating Roles

#### Step 1: CEO Role
1. Navigate to **Setup > Users > Roles**
2. Click **Add Role**
3. Configure the role:
   - **Role Name:** CEO
   - **Role Name in Hierarchy:** CEO
   - **Parent Role:** (Leave blank - this is the top role)
   - **Description:** Chief Executive Officer with full system access
   - **Opportunity Access for Users in This Role:** All
   - **Case Access for Users in This Role:** All
   - **Contact Access for Users in This Role:** All

#### Step 2: Operations Manager Role
1. Click **Add Role**
2. Configure the role:
   - **Role Name:** Operations Manager
   - **Role Name in Hierarchy:** Operations Manager
   - **Parent Role:** CEO
   - **Description:** Manages warehouse operations and product management
   - **Opportunity Access for Users in This Role:** All
   - **Case Access for Users in This Role:** All
   - **Contact Access for Users in This Role:** All

#### Step 3: Warehouse Manager Role
1. Click **Add Role**
2. Configure the role:
   - **Role Name:** Warehouse Manager
   - **Role Name in Hierarchy:** Warehouse Manager
   - **Parent Role:** Operations Manager
   - **Description:** Manages warehouse inventory and replenishment
   - **Opportunity Access for Users in This Role:** All
   - **Case Access for Users in This Role:** All
   - **Contact Access for Users in This Role:** All

#### Step 4: Product Owner Role
1. Click **Add Role**
2. Configure the role:
   - **Role Name:** Product Owner
   - **Role Name in Hierarchy:** Product Owner
   - **Parent Role:** Operations Manager
   - **Description:** Manages specific products and receives stock alerts
   - **Opportunity Access for Users in This Role:** All
   - **Case Access for Users in This Role:** All
   - **Contact Access for Users in This Role:** All

## 2. Profile Setup

### Creating Custom Profiles

#### Step 1: Warehouse Manager Profile
1. Navigate to **Setup > Profiles**
2. Click **New Profile**
3. Select **Admin** as the starting profile
4. Configure the profile:

**Profile Information:**
- **Profile Name:** Warehouse Manager
- **Description:** Profile for warehouse managers with inventory control access

**User Permissions:**
- **View Setup and Configuration:** ✓
- **Customize Application:** ✓
- **Create and Customize Dashboards:** ✓
- **Run Reports:** ✓
- **Export Reports:** ✓
- **Schedule Reports:** ✓

**Object Permissions:**

**Product2:**
- **Read:** ✓
- **Create:** ✓
- **Edit:** ✓
- **Delete:** ✓
- **View All:** ✓
- **Modify All:** ✓

**Order:**
- **Read:** ✓
- **Create:** ✓
- **Edit:** ✓
- **Delete:** ✓
- **View All:** ✓
- **Modify All:** ✓

**Task:**
- **Read:** ✓
- **Create:** ✓
- **Edit:** ✓
- **Delete:** ✓
- **View All:** ✓
- **Modify All:** ✓

**Replenishment_Request__c:**
- **Read:** ✓
- **Create:** ✓
- **Edit:** ✓
- **Delete:** ✓
- **View All:** ✓
- **Modify All:** ✓

**User:**
- **Read:** ✓
- **Edit:** ✓

#### Step 2: Product Owner Profile
1. Click **New Profile**
2. Select **Standard User** as the starting profile
3. Configure the profile:

**Profile Information:**
- **Profile Name:** Product Owner
- **Description:** Profile for product owners with limited access

**User Permissions:**
- **Run Reports:** ✓
- **Export Reports:** ✓
- **Schedule Reports:** ✓

**Object Permissions:**

**Product2:**
- **Read:** ✓
- **Edit:** ✓
- **View All:** ✓

**Order:**
- **Read:** ✓

**Task:**
- **Read:** ✓
- **Create:** ✓
- **Edit:** ✓

**Replenishment_Request__c:**
- **Read:** ✓
- **Edit:** ✓

**User:**
- **Read:** ✓

## 3. Field-Level Security Configuration

### Warehouse Manager Profile - Field Access

#### Product2 Object
- **Stock_Level__c:** Read ✓, Edit ✓
- **Stock_Threshold__c:** Read ✓, Edit ✓
- **Product_Owner__c:** Read ✓, Edit ✓
- **Last_Replenishment_Date__c:** Read ✓, Edit ✓

#### Order Object
- **Replenishment_Status__c:** Read ✓, Edit ✓
- **Low_Stock_Alert__c:** Read ✓, Edit ✓
- **Replenishment_Request_Date__c:** Read ✓, Edit ✓

#### Task Object
- **Related_Product__c:** Read ✓, Edit ✓
- **Task_Type__c:** Read ✓, Edit ✓

#### Replenishment_Request__c Object
- **Product__c:** Read ✓, Edit ✓
- **Quantity__c:** Read ✓, Edit ✓
- **Requested_By__c:** Read ✓, Edit ✓
- **Status__c:** Read ✓, Edit ✓
- **Approver__c:** Read ✓, Edit ✓
- **Approval_Date__c:** Read ✓, Edit ✓
- **Rejection_Reason__c:** Read ✓, Edit ✓
- **Order__c:** Read ✓, Edit ✓

### Product Owner Profile - Field Access

#### Product2 Object
- **Stock_Level__c:** Read ✓, Edit ✓
- **Stock_Threshold__c:** Read ✓, Edit ✓
- **Product_Owner__c:** Read ✓, Edit ✓
- **Last_Replenishment_Date__c:** Read ✓

#### Order Object
- **Replenishment_Status__c:** Read ✓
- **Low_Stock_Alert__c:** Read ✓
- **Replenishment_Request_Date__c:** Read ✓

#### Task Object
- **Related_Product__c:** Read ✓, Edit ✓
- **Task_Type__c:** Read ✓, Edit ✓

#### Replenishment_Request__c Object
- **Product__c:** Read ✓
- **Quantity__c:** Read ✓
- **Requested_By__c:** Read ✓
- **Status__c:** Read ✓, Edit ✓
- **Approval_Date__c:** Read ✓, Edit ✓
- **Rejection_Reason__c:** Read ✓
- **Order__c:** Read ✓

## 4. Page Layout Assignment

### Assigning Page Layouts to Profiles

#### Warehouse Manager Profile
1. Navigate to **Setup > Profiles**
2. Click **Warehouse Manager** profile
3. Go to **Page Layouts** section
4. Assign the following layouts:
   - **Product2:** Product2 Layout (with custom fields)
   - **Order:** Order Layout (with custom fields)
   - **Task:** Task Layout (with custom fields)
   - **Replenishment_Request__c:** Replenishment Request Layout

#### Product Owner Profile
1. Click **Product Owner** profile
2. Go to **Page Layouts** section
3. Assign the following layouts:
   - **Product2:** Product2 Layout (with custom fields)
   - **Order:** Order Layout (read-only)
   - **Task:** Task Layout (with custom fields)
   - **Replenishment_Request__c:** Replenishment Request Layout (limited)

## 5. User Assignment

### Creating and Assigning Users

#### Step 1: Create Warehouse Manager User
1. Navigate to **Setup > Users**
2. Click **New User**
3. Configure the user:
   - **First Name:** [First Name]
   - **Last Name:** [Last Name]
   - **Email:** [Email Address]
   - **Username:** [Username]
   - **Profile:** Warehouse Manager
   - **Role:** Warehouse Manager
   - **User License:** Salesforce

#### Step 2: Create Product Owner User
1. Click **New User**
2. Configure the user:
   - **First Name:** [First Name]
   - **Last Name:** [Last Name]
   - **Email:** [Email Address]
   - **Username:** [Username]
   - **Profile:** Product Owner
   - **Role:** Product Owner
   - **User License:** Salesforce

## 6. Permission Sets (Optional Enhancement)

### Creating Permission Sets for Additional Access

#### Inventory Management Permission Set
1. Navigate to **Setup > Permission Sets**
2. Click **New**
3. Configure:
   - **Label:** Inventory Management
   - **API Name:** Inventory_Management
   - **Description:** Additional permissions for inventory management

**Object Permissions:**
- **Product2:** Read, Create, Edit, Delete
- **Order:** Read, Create, Edit
- **Task:** Read, Create, Edit, Delete

**Field Permissions:**
- All custom fields: Read, Edit

**System Permissions:**
- **View Setup and Configuration:** ✓
- **Create and Customize Dashboards:** ✓

## 7. Testing the Setup

### Verification Steps

1. **Login as Warehouse Manager:**
   - Verify access to all objects and fields
   - Test creating and editing records
   - Confirm dashboard access

2. **Login as Product Owner:**
   - Verify limited access to objects
   - Test field-level security restrictions
   - Confirm task creation capabilities

3. **Role Hierarchy Test:**
   - Create test records as different users
   - Verify sharing rules work correctly
   - Test record visibility across roles

## 8. Troubleshooting

### Common Issues

1. **User cannot see records:**
   - Check role hierarchy
   - Verify profile permissions
   - Review field-level security

2. **Page layout not displaying:**
   - Confirm page layout assignment
   - Check field-level security
   - Verify profile settings

3. **Permission errors:**
   - Review object permissions
   - Check field-level security
   - Verify user license type

### Support Resources

- Salesforce Help & Training
- Trailhead: User Management modules
- Salesforce Developer documentation
- Community forums for specific issues

## 9. Next Steps

After completing profile and role setup:

1. **Test user access** with sample data
2. **Configure sharing rules** if needed
3. **Set up validation rules** for data integrity
4. **Proceed to Flow Builder** configuration
5. **Deploy Apex code** and test automation

## Security Best Practices

1. **Principle of Least Privilege:** Only grant necessary permissions
2. **Regular Review:** Periodically review user permissions
3. **Audit Trail:** Monitor user activity and access
4. **Documentation:** Keep detailed records of all changes
5. **Testing:** Always test changes in a sandbox first
