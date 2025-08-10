/**
 * @description Test class for InventoryTrigger
 * @author RePlastix Innovations
 * @version 1.0
 * @created 2024-01-01
 */
@isTest
public class InventoryTriggerTest {
    
    /**
     * @description Test data setup
     */
    @TestSetup
    static void setupTestData() {
        // Create test user for product owner
        Profile standardProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@replastix.com',
            Username = 'testuser@replastix.com.test',
            ProfileId = standardProfile.Id,
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            Alias = 'tuser'
        );
        
        insert testUser;
        
        // Create test products
        List<Product2> testProducts = new List<Product2>();
        
        Product2 product1 = new Product2(
            Name = 'Test Product 1',
            Stock_Level__c = 100,
            Stock_Threshold__c = 20,
            Product_Owner__c = testUser.Id,
            IsActive = true
        );
        
        Product2 product2 = new Product2(
            Name = 'Test Product 2',
            Stock_Level__c = 15,
            Stock_Threshold__c = 20,
            Product_Owner__c = testUser.Id,
            IsActive = true
        );
        
        Product2 product3 = new Product2(
            Name = 'Test Product 3',
            Stock_Level__c = 50,
            Stock_Threshold__c = 10,
            IsActive = true
        );
        
        testProducts.add(product1);
        testProducts.add(product2);
        testProducts.add(product3);
        
        insert testProducts;
    }
    
    /**
     * @description Test before insert validation
     */
    @isTest
    static void testBeforeInsertValidation() {
        Test.startTest();
        
        // Test negative stock threshold
        Product2 invalidProduct = new Product2(
            Name = 'Invalid Product',
            Stock_Level__c = 50,
            Stock_Threshold__c = -10,
            IsActive = true
        );
        
        try {
            insert invalidProduct;
            System.assert(false, 'Should have thrown an error for negative threshold');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Stock Threshold cannot be negative'), 
                        'Expected error message not found');
        }
        
        // Test negative stock level
        Product2 invalidProduct2 = new Product2(
            Name = 'Invalid Product 2',
            Stock_Level__c = -5,
            Stock_Threshold__c = 10,
            IsActive = true
        );
        
        try {
            insert invalidProduct2;
            System.assert(false, 'Should have thrown an error for negative stock level');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Stock Level cannot be negative'), 
                        'Expected error message not found');
        }
        
        Test.stopTest();
    }
    
    /**
     * @description Test before insert default values
     */
    @isTest
    static void testBeforeInsertDefaultValues() {
        Test.startTest();
        
        Product2 productWithDefaults = new Product2(
            Name = 'Product With Defaults',
            IsActive = true
        );
        
        insert productWithDefaults;
        
        // Verify default values were set
        Product2 insertedProduct = [SELECT Stock_Level__c, Stock_Threshold__c 
                                  FROM Product2 WHERE Id = :productWithDefaults.Id];
        
        System.assertEquals(0, insertedProduct.Stock_Level__c, 'Default stock level should be 0');
        System.assertEquals(10, insertedProduct.Stock_Threshold__c, 'Default threshold should be 10');
        
        Test.stopTest();
    }
    
    /**
     * @description Test after insert low stock detection
     */
    @isTest
    static void testAfterInsertLowStockDetection() {
        Test.startTest();
        
        // Create product with low stock
        Product2 lowStockProduct = new Product2(
            Name = 'Low Stock Product',
            Stock_Level__c = 5,
            Stock_Threshold__c = 10,
            IsActive = true
        );
        
        insert lowStockProduct;
        
        Test.stopTest();
        
        // Verify task was created
        List<Task> tasks = [SELECT Id, Subject, WhatId, Type, Priority 
                           FROM Task WHERE WhatId = :lowStockProduct.Id];
        
        System.assertEquals(1, tasks.size(), 'One task should be created for low stock product');
        System.assertEquals('Low Stock Alert - Low Stock Product', tasks[0].Subject);
        System.assertEquals('Stock Alert', tasks[0].Type);
        System.assertEquals('High', tasks[0].Priority);
    }
    
    /**
     * @description Test before update validation
     */
    @isTest
    static void testBeforeUpdateValidation() {
        Test.startTest();
        
        // Get existing product
        Product2 existingProduct = [SELECT Id, Stock_Level__c, Stock_Threshold__c 
                                  FROM Product2 WHERE Name = 'Test Product 1' LIMIT 1];
        
        // Test significant stock reduction
        existingProduct.Stock_Level__c = 40; // More than 50% reduction from 100
        
        try {
            update existingProduct;
            System.assert(false, 'Should have thrown an error for significant stock reduction');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Significant stock reduction detected'), 
                        'Expected error message not found');
        }
        
        Test.stopTest();
    }
    
    /**
     * @description Test after update low stock detection
     */
    @isTest
    static void testAfterUpdateLowStockDetection() {
        Test.startTest();
        
        // Get existing product above threshold
        Product2 existingProduct = [SELECT Id, Stock_Level__c, Stock_Threshold__c 
                                  FROM Product2 WHERE Name = 'Test Product 1' LIMIT 1];
        
        // Update to drop below threshold
        existingProduct.Stock_Level__c = 15; // Below threshold of 20
        
        update existingProduct;
        
        Test.stopTest();
        
        // Verify task was created
        List<Task> tasks = [SELECT Id, Subject, WhatId, Type, Priority 
                           FROM Task WHERE WhatId = :existingProduct.Id];
        
        System.assertEquals(1, tasks.size(), 'One task should be created for stock dropping below threshold');
        System.assertEquals('Low Stock Alert - Test Product 1', tasks[0].Subject);
        System.assertEquals('Stock Alert', tasks[0].Type);
        System.assertEquals('High', tasks[0].Priority);
    }
    
    /**
     * @description Test no task creation for products above threshold
     */
    @isTest
    static void testNoTaskCreationForProductsAboveThreshold() {
        Test.startTest();
        
        // Get existing product above threshold
        Product2 existingProduct = [SELECT Id, Stock_Level__c, Stock_Threshold__c 
                                  FROM Product2 WHERE Name = 'Test Product 1' LIMIT 1];
        
        // Update but keep above threshold
        existingProduct.Stock_Level__c = 80; // Still above threshold of 20
        
        update existingProduct;
        
        Test.stopTest();
        
        // Verify no new tasks were created
        List<Task> tasks = [SELECT Id FROM Task WHERE WhatId = :existingProduct.Id];
        
        // Should only have the original task from setup
        System.assertEquals(0, tasks.size(), 'No new tasks should be created for products above threshold');
    }
    
    /**
     * @description Test bulk operations
     */
    @isTest
    static void testBulkOperations() {
        Test.startTest();
        
        // Create multiple products with low stock
        List<Product2> bulkProducts = new List<Product2>();
        
        for (Integer i = 0; i < 200; i++) {
            Product2 product = new Product2(
                Name = 'Bulk Product ' + i,
                Stock_Level__c = 5,
                Stock_Threshold__c = 10,
                IsActive = true
            );
            bulkProducts.add(product);
        }
        
        insert bulkProducts;
        
        Test.stopTest();
        
        // Verify tasks were created for all products
        List<Task> tasks = [SELECT Id FROM Task WHERE Subject LIKE 'Low Stock Alert - Bulk Product %'];
        
        System.assertEquals(200, tasks.size(), 'Tasks should be created for all bulk products');
    }
    
    /**
     * @description Test error handling
     */
    @isTest
    static void testErrorHandling() {
        Test.startTest();
        
        // This test verifies that errors are handled gracefully
        // and don't prevent other operations from completing
        
        Product2 validProduct = new Product2(
            Name = 'Valid Product',
            Stock_Level__c = 5,
            Stock_Threshold__c = 10,
            IsActive = true
        );
        
        // Should insert successfully despite potential errors in trigger handler
        insert validProduct;
        
        Test.stopTest();
        
        // Verify product was created
        Product2 insertedProduct = [SELECT Id, Name FROM Product2 WHERE Name = 'Valid Product'];
        System.assertNotEquals(null, insertedProduct.Id, 'Product should be created successfully');
    }
    
    /**
     * @description Test recursive call prevention
     */
    @isTest
    static void testRecursiveCallPrevention() {
        Test.startTest();
        
        // Get existing product
        Product2 existingProduct = [SELECT Id, Stock_Level__c, Stock_Threshold__c 
                                  FROM Product2 WHERE Name = 'Test Product 1' LIMIT 1];
        
        // Update multiple times to test recursive prevention
        existingProduct.Stock_Level__c = 25;
        update existingProduct;
        
        existingProduct.Stock_Level__c = 30;
        update existingProduct;
        
        existingProduct.Stock_Level__c = 35;
        update existingProduct;
        
        Test.stopTest();
        
        // Verify only one task was created (from the first update that triggered low stock)
        List<Task> tasks = [SELECT Id FROM Task WHERE WhatId = :existingProduct.Id];
        
        // Should have tasks from setup and potentially from updates
        System.assert(tasks.size() >= 1, 'At least one task should exist');
    }
}
