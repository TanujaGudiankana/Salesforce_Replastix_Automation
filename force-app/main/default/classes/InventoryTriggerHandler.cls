/**
 * @description Handler class for InventoryTrigger with business logic
 * @author RePlastix Innovations
 * @version 1.0
 * @created 2024-01-01
 */
public class InventoryTriggerHandler {
    
    // Static variables to prevent recursive calls
    private static Boolean isExecuting = false;
    
    /**
     * @description Handle before insert operations
     * @param newProducts List of new Product2 records
     */
    public static void handleBeforeInsert(List<Product2> newProducts) {
        if (isExecuting) return;
        isExecuting = true;
        
        try {
            // Validate stock threshold values
            validateStockThresholds(newProducts);
            
            // Set default values if not provided
            setDefaultValues(newProducts);
            
        } catch (Exception e) {
            // Log error and add to record
            handleError(e, 'Before Insert');
        } finally {
            isExecuting = false;
        }
    }
    
    /**
     * @description Handle before update operations
     * @param newProducts List of updated Product2 records
     * @param oldProductsMap Map of old Product2 records
     */
    public static void handleBeforeUpdate(List<Product2> newProducts, Map<Id, Product2> oldProductsMap) {
        if (isExecuting) return;
        isExecuting = true;
        
        try {
            // Validate stock threshold values
            validateStockThresholds(newProducts);
            
            // Check for significant stock changes
            checkStockChanges(newProducts, oldProductsMap);
            
        } catch (Exception e) {
            // Log error and add to record
            handleError(e, 'Before Update');
        } finally {
            isExecuting = false;
        }
    }
    
    /**
     * @description Handle after insert operations
     * @param newProducts List of new Product2 records
     */
    public static void handleAfterInsert(List<Product2> newProducts) {
        if (isExecuting) return;
        isExecuting = true;
        
        try {
            // Check if any new products have low stock
            checkLowStockProducts(newProducts);
            
        } catch (Exception e) {
            // Log error
            handleError(e, 'After Insert');
        } finally {
            isExecuting = false;
        }
    }
    
    /**
     * @description Handle after update operations
     * @param newProducts List of updated Product2 records
     * @param oldProductsMap Map of old Product2 records
     */
    public static void handleAfterUpdate(List<Product2> newProducts, Map<Id, Product2> oldProductsMap) {
        if (isExecuting) return;
        isExecuting = true;
        
        try {
            // Check for low stock products that need attention
            List<Product2> lowStockProducts = new List<Product2>();
            
            for (Product2 newProduct : newProducts) {
                Product2 oldProduct = oldProductsMap.get(newProduct.Id);
                
                // Check if stock level dropped below threshold
                if (oldProduct != null && 
                    oldProduct.Stock_Level__c > oldProduct.Stock_Threshold__c &&
                    newProduct.Stock_Level__c <= newProduct.Stock_Threshold__c) {
                    
                    lowStockProducts.add(newProduct);
                }
            }
            
            // Process low stock products
            if (!lowStockProducts.isEmpty()) {
                processLowStockProducts(lowStockProducts);
            }
            
        } catch (Exception e) {
            // Log error
            handleError(e, 'After Update');
        } finally {
            isExecuting = false;
        }
    }
    
    /**
     * @description Validate stock threshold values
     * @param products List of Product2 records to validate
     */
    private static void validateStockThresholds(List<Product2> products) {
        for (Product2 product : products) {
            // Ensure stock threshold is not negative
            if (product.Stock_Threshold__c != null && product.Stock_Threshold__c < 0) {
                product.addError('Stock Threshold cannot be negative');
            }
            
            // Ensure stock level is not negative
            if (product.Stock_Level__c != null && product.Stock_Level__c < 0) {
                product.addError('Stock Level cannot be negative');
            }
        }
    }
    
    /**
     * @description Set default values for new products
     * @param products List of Product2 records
     */
    private static void setDefaultValues(List<Product2> products) {
        for (Product2 product : products) {
            // Set default stock threshold if not provided
            if (product.Stock_Threshold__c == null) {
                product.Stock_Threshold__c = 10; // Default threshold
            }
            
            // Set default stock level if not provided
            if (product.Stock_Level__c == null) {
                product.Stock_Level__c = 0; // Default stock level
            }
        }
    }
    
    /**
     * @description Check for significant stock changes
     * @param newProducts List of updated Product2 records
     * @param oldProductsMap Map of old Product2 records
     */
    private static void checkStockChanges(List<Product2> newProducts, Map<Id, Product2> oldProductsMap) {
        for (Product2 newProduct : newProducts) {
            Product2 oldProduct = oldProductsMap.get(newProduct.Id);
            
            if (oldProduct != null) {
                // Check for significant stock reduction (more than 50%)
                if (oldProduct.Stock_Level__c > 0 && 
                    newProduct.Stock_Level__c < (oldProduct.Stock_Level__c * 0.5)) {
                    
                    // Add warning to record
                    newProduct.addError('Significant stock reduction detected. Please verify this change.');
                }
            }
        }
    }
    
    /**
     * @description Check for low stock products
     * @param products List of Product2 records to check
     */
    private static void checkLowStockProducts(List<Product2> products) {
        List<Product2> lowStockProducts = new List<Product2>();
        
        for (Product2 product : products) {
            if (product.Stock_Level__c != null && 
                product.Stock_Threshold__c != null &&
                product.Stock_Level__c <= product.Stock_Threshold__c) {
                
                lowStockProducts.add(product);
            }
        }
        
        if (!lowStockProducts.isEmpty()) {
            processLowStockProducts(lowStockProducts);
        }
    }
    
    /**
     * @description Process low stock products by creating tasks and notifications
     * @param lowStockProducts List of Product2 records with low stock
     */
    private static void processLowStockProducts(List<Product2> lowStockProducts) {
        try {
            // Create tasks for low stock products
            List<Task> tasksToCreate = new List<Task>();
            
            for (Product2 product : lowStockProducts) {
                Task stockTask = new Task(
                    Subject = 'Low Stock Alert - ' + product.Name,
                    WhatId = product.Id,
                    Status = 'Open',
                    Priority = 'High',
                    Type = 'Stock Alert',
                    Description = 'Product stock level (' + product.Stock_Level__c + 
                                ') is below threshold (' + product.Stock_Threshold__c + ')',
                    OwnerId = product.Product_Owner__c != null ? product.Product_Owner__c : UserInfo.getUserId()
                );
                
                tasksToCreate.add(stockTask);
            }
            
            // Insert tasks
            if (!tasksToCreate.isEmpty()) {
                insert tasksToCreate;
                
                // Send email notifications
                EmailNotificationService.sendLowStockNotifications(lowStockProducts);
            }
            
        } catch (Exception e) {
            // Log error
            System.debug('Error processing low stock products: ' + e.getMessage());
            handleError(e, 'Process Low Stock Products');
        }
    }
    
    /**
     * @description Handle errors during trigger execution
     * @param e Exception that occurred
     * @param operation Operation being performed
     */
    private static void handleError(Exception e, String operation) {
        // Log error
        System.debug('Error in InventoryTriggerHandler.' + operation + ': ' + e.getMessage());
        System.debug('Stack trace: ' + e.getStackTraceString());
        
        // Create error log record (if custom object exists)
        // ErrorLogService.logError('InventoryTriggerHandler', operation, e);
    }
}
