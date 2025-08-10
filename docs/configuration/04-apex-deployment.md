# Apex Deployment and Testing Configuration Guide

This document provides step-by-step instructions for deploying and testing the Apex code components of the RePlastix Innovations automation project.

## Overview

The automation system includes several Apex classes that work together to provide comprehensive inventory management functionality:
1. **InventoryTrigger** - Main trigger for Product2 object
2. **InventoryTriggerHandler** - Business logic handler for inventory operations
3. **ReplenishmentHandler** - Manages replenishment request lifecycle
4. **EmailNotificationService** - Handles all email communications
5. **Test Classes** - Comprehensive testing for all functionality

## 1. Pre-Deployment Checklist

### Prerequisites
- [ ] Salesforce org with Developer Edition or higher
- [ ] API access enabled
- [ ] Custom objects and fields created (see Object Setup Guide)
- **Profiles and roles configured (see Profile Setup Guide)**
- **Flows configured (see Flow Builder Setup Guide)**
- **Developer Console access**
- **Test data prepared for testing**

### Required Permissions
- **Profile:** System Administrator or Customize Application permission
- **User License:** Salesforce or Salesforce Platform
- **API Access:** Enabled
- **Debug Mode:** Enabled (for testing)

## 2. Deployment Methods

### Method 1: Developer Console (Recommended for Development)

#### Step 1: Access Developer Console
1. Navigate to **Setup > Developer Console**
2. Click **Open Developer Console**
3. Wait for console to load

#### Step 2: Create Apex Classes
1. In Developer Console, go to **File > New > Apex Class**
2. Create each class in the following order:

**InventoryTrigger.cls**
- Copy the complete code from `src/apex/InventoryTrigger.cls`
- Click **Save**

**InventoryTriggerHandler.cls**
- Create new Apex class
- Copy the complete code from `src/apex/InventoryTriggerHandler.cls`
- Click **Save**

**ReplenishmentHandler.cls**
- Create new Apex class
- Copy the complete code from `src/apex/ReplenishmentHandler.cls`
- Click **Save**

**EmailNotificationService.cls**
- Create new Apex class
- Copy the complete code from `src/apex/EmailNotificationService.cls`
- Click **Save**

#### Step 3: Create Test Classes
1. Create **InventoryTriggerTest.cls**
- Copy the complete code from `src/apex/InventoryTriggerTest.cls`
- Click **Save**

2. Create **ReplenishmentHandlerTest.cls**
- Copy the complete code from `src/apex/ReplenishmentHandlerTest.cls`
- Click **Save**

### Method 2: Metadata API (Recommended for Production)

#### Step 1: Prepare Deployment Package
1. Create a directory structure matching the source code
2. Ensure all `.cls` files are properly formatted
3. Create `package.xml` manifest file

#### Step 2: Deploy via Workbench or CLI
1. **Salesforce Workbench:**
   - Go to [workbench.developerforce.com](https://workbench.developerforce.com)
   - Login with org credentials
   - Navigate to **Migration > Deploy**
   - Upload ZIP file containing Apex classes

2. **Salesforce CLI:**
   ```bash
   sfdx force:source:deploy -p src/apex/
   ```

## 3. Deployment Verification

### Step 1: Check Compilation
1. In Developer Console, go to **Debug > Open Execute Anonymous Window**
2. Run simple test:
   ```apex
   System.debug('Apex deployment successful');
   ```
3. Check debug logs for any compilation errors

### Step 2: Verify Class Deployment
1. Go to **Setup > Apex Classes**
2. Verify all classes are listed:
   - InventoryTrigger
   - InventoryTriggerHandler
   - ReplenishmentHandler
   - EmailNotificationService
   - InventoryTriggerTest
   - ReplenishmentHandlerTest

### Step 3: Check Trigger Deployment
1. Go to **Setup > Apex Triggers**
2. Verify **InventoryTrigger** is listed and active
3. Check trigger details and object association

## 4. Testing Configuration

### Test Data Setup

#### Step 1: Create Test Users
1. Navigate to **Setup > Users**
2. Create test users for each profile:
   - **Test Warehouse Manager**
   - **Test Product Owner**
   - **Test Approver**

#### Step 2: Create Test Products
1. Go to **Products** tab
2. Create test products with:
   - **Name:** Test Product 1
   - **Stock_Level__c:** 15
   - **Stock_Threshold__c:** 10
   - **Product_Owner__c:** [Test Product Owner User]

#### Step 3: Create Test Orders
1. Go to **Orders** tab
2. Create test orders linked to test products
3. Ensure orders have proper account associations

### Running Tests

#### Step 1: Individual Test Execution
1. In Developer Console, go to **Test > New Run**
2. Select specific test classes:
   - **InventoryTriggerTest**
   - **ReplenishmentHandlerTest**
3. Click **Run**

#### Step 2: Bulk Test Execution
1. Go to **Setup > Apex Test Execution**
2. Click **Select Tests**
3. Choose **Run All Tests**
4. Click **Run**

#### Step 3: Monitor Test Results
1. Check test execution status
2. Review test coverage (should be >75%)
3. Examine any test failures

## 5. Test Scenarios

### Inventory Management Tests

#### Test 1: Stock Threshold Detection
1. **Setup:** Product with Stock_Level__c = 15, Stock_Threshold__c = 10
2. **Action:** Update Stock_Level__c to 5
3. **Expected Result:** Task created for Product Owner
4. **Verification:** Check Tasks tab for new task

#### Test 2: Bulk Stock Updates
1. **Setup:** Multiple products with varying stock levels
2. **Action:** Update stock levels in bulk
3. **Expected Result:** Tasks created for products below threshold
4. **Verification:** Count of tasks matches expected count

#### Test 3: Stock Validation
1. **Setup:** Product with Stock_Threshold__c = 10
2. **Action:** Try to set Stock_Level__c to -5
3. **Expected Result:** Validation error prevents save
4. **Verification:** Error message displayed

### Replenishment Management Tests

#### Test 1: Replenishment Request Creation
1. **Setup:** Product with low stock
2. **Action:** Create replenishment request
3. **Expected Result:** Replenishment_Request__c record created
4. **Verification:** Check Replenishment Requests tab

#### Test 2: Approval Process
1. **Setup:** Replenishment request in "Pending Approval" status
2. **Action:** Update status to "Approved"
3. **Expected Result:** Order status updated
4. **Verification:** Check Order record for status change

#### Test 3: Rejection Process
1. **Setup:** Replenishment request in "Pending Approval" status
2. **Action:** Update status to "Rejected" with reason
3. **Expected Result:** Email notification sent
4. **Verification:** Check email logs or debug output

### Email Notification Tests

#### Test 1: Low Stock Alerts
1. **Setup:** Product below stock threshold
2. **Action:** Trigger low stock condition
3. **Expected Result:** Email sent to warehouse manager
4. **Verification:** Check email service logs

#### Test 2: Approval Notifications
1. **Setup:** Replenishment request requiring approval
2. **Action:** Send approval notification
3. **Expected Result:** Email sent to approver
4. **Verification:** Check email content and recipients

## 6. Performance Testing

### Bulk Operations Test
1. **Setup:** Create 200+ test products
2. **Action:** Update stock levels in bulk
3. **Expected Result:** All operations complete within governor limits
4. **Verification:** Check debug logs for timing

### Trigger Performance Test
1. **Setup:** Products with various stock levels
2. **Action:** Mass update stock levels
3. **Expected Result:** Trigger execution time < 100ms per record
4. **Verification:** Monitor debug logs and execution times

## 7. Error Handling Tests

### Test 1: Invalid Data Handling
1. **Setup:** Product with missing required fields
2. **Action:** Attempt to save invalid record
3. **Expected Result:** Appropriate error message displayed
4. **Verification:** Check error handling in trigger

### Test 2: Exception Handling
1. **Setup:** Mock external service failure
2. **Action:** Trigger operation that calls external service
3. **Expected Result:** Exception caught and logged
4. **Verification:** Check debug logs for exception details

## 8. Integration Testing

### Flow Integration Test
1. **Setup:** Configure flows to work with Apex triggers
2. **Action:** Trigger automation through flow
3. **Expected Result:** Apex code executes properly
4. **Verification:** Check both flow and Apex execution logs

### Email Service Integration Test
1. **Setup:** Configure email templates and services
2. **Action:** Trigger email sending through Apex
3. **Expected Result:** Emails sent successfully
4. **Verification:** Check email delivery and content

## 9. Troubleshooting

### Common Deployment Issues

#### Compilation Errors
1. **Check syntax** in all Apex classes
2. **Verify field references** match object schema
3. **Check API version** compatibility
4. **Review governor limit** considerations

#### Test Failures
1. **Check test data setup** and relationships
2. **Verify user permissions** for test execution
3. **Review test isolation** and data cleanup
4. **Check for hardcoded IDs** in test methods

#### Runtime Errors
1. **Enable debug logging** for detailed error information
2. **Check field-level security** and object permissions
3. **Verify trigger execution order** and recursion prevention
4. **Review bulk operation** handling

### Debug Steps

#### Step 1: Enable Debug Logging
1. Go to **Setup > Debug Logs**
2. Click **New**
3. Select user and set trace flags
4. Reproduce the issue
5. Check debug logs for detailed information

#### Step 2: Check Error Logs
1. Go to **Setup > Apex Exception Email**
2. Configure exception notifications
3. Monitor email alerts for runtime errors
4. Review error details and stack traces

#### Step 3: Use Developer Console
1. Open **Developer Console**
2. Go to **Debug > Change Log Levels**
3. Set appropriate log levels for classes
4. Run operations and review logs

## 10. Best Practices

### Code Quality
1. **Follow Apex best practices** and coding standards
2. **Use meaningful variable names** and comments
3. **Implement proper error handling** and logging
4. **Test thoroughly** before deployment

### Performance
1. **Optimize SOQL queries** and avoid nested loops
2. **Use bulk patterns** for trigger operations
3. **Implement governor limit** monitoring
4. **Cache frequently used data** when possible

### Security
1. **Implement proper CRUD checks** in code
2. **Use parameterized queries** to prevent injection
3. **Validate all input data** before processing
4. **Follow principle of least privilege**

## 11. Monitoring and Maintenance

### Regular Monitoring
1. **Check debug logs** for errors and performance issues
2. **Monitor test coverage** and maintain >75%
3. **Review automation execution** logs
4. **Track user feedback** and reported issues

### Maintenance Tasks
1. **Update API versions** as needed
2. **Review and optimize** trigger logic
3. **Update test methods** for new requirements
4. **Document changes** and maintain code comments

## 12. Next Steps

After successful deployment and testing:

1. **Train users** on new automation features
2. **Monitor system performance** and user adoption
3. **Gather feedback** and plan improvements
4. **Create documentation** for end users
5. **Plan future enhancements** and scalability improvements

## Support Resources

- **Salesforce Developer Documentation**
- **Apex Developer Guide**
- **Trailhead: Apex Development modules**
- **Developer Console Help**
- **Salesforce Community forums**
- **Salesforce Developer Support**

## Emergency Procedures

### Rollback Plan
1. **Keep backup** of previous working version
2. **Document deployment** steps for rollback
3. **Test rollback procedure** in sandbox
4. **Maintain contact list** for emergency support

### Critical Issue Response
1. **Immediate assessment** of issue impact
2. **Temporary workaround** implementation
3. **Root cause analysis** and fix development
4. **Testing and validation** before redeployment
5. **Communication** to affected users
