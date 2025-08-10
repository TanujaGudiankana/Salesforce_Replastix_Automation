/**
 * @description Handler class for managing replenishment requests and approvals
 * @author RePlastix Innovations
 * @version 1.0
 * @created 2024-01-01
 */
public class ReplenishmentHandler {
    
    // Static variables
    private static final String STATUS_PENDING = 'Pending';
    private static final String STATUS_APPROVED = 'Approved';
    private static final String STATUS_REJECTED = 'Rejected';
    private static final String STATUS_COMPLETED = 'Completed';
    
    /**
     * @description Create a replenishment request for a product
     * @param productId Product2 record ID
     * @param requestedQuantity Quantity requested for replenishment
     * @param reason Reason for replenishment request
     * @return Id of created replenishment record
     */
    public static Id createReplenishmentRequest(Id productId, Integer requestedQuantity, String reason) {
        try {
            // Validate input parameters
            if (productId == null || requestedQuantity <= 0) {
                throw new IllegalArgumentException('Invalid product ID or quantity');
            }
            
            // Get product information
            Product2 product = [SELECT Id, Name, Stock_Level__c, Stock_Threshold__c, Product_Owner__c 
                              FROM Product2 WHERE Id = :productId LIMIT 1];
            
            if (product == null) {
                throw new IllegalArgumentException('Product not found');
            }
            
            // Create replenishment request record
            Replenishment_Request__c replenishmentRequest = new Replenishment_Request__c(
                Product__c = productId,
                Requested_Quantity__c = requestedQuantity,
                Current_Stock_Level__c = product.Stock_Level__c,
                Stock_Threshold__c = product.Stock_Threshold__c,
                Reason__c = reason,
                Status__c = STATUS_PENDING,
                Requested_By__c = UserInfo.getUserId(),
                Request_Date__c = System.now()
            );
            
            insert replenishmentRequest;
            
            // Create task for approval
            createApprovalTask(replenishmentRequest, product);
            
            // Send notification to approver
            sendApprovalNotification(replenishmentRequest, product);
            
            return replenishmentRequest.Id;
            
        } catch (Exception e) {
            System.debug('Error creating replenishment request: ' + e.getMessage());
            throw new ReplenishmentException('Failed to create replenishment request: ' + e.getMessage());
        }
    }
    
    /**
     * @description Process approval of replenishment request
     * @param replenishmentId Replenishment request record ID
     * @param isApproved Whether the request is approved
     * @param comments Approval/rejection comments
     */
    public static void processApproval(Id replenishmentId, Boolean isApproved, String comments) {
        try {
            // Get replenishment request
            Replenishment_Request__c replenishmentRequest = [
                SELECT Id, Product__c, Requested_Quantity__c, Status__c, Product__r.Name
                FROM Replenishment_Request__c 
                WHERE Id = :replenishmentId 
                LIMIT 1
            ];
            
            if (replenishmentRequest == null) {
                throw new IllegalArgumentException('Replenishment request not found');
            }
            
            // Update status based on approval decision
            if (isApproved) {
                replenishmentRequest.Status__c = STATUS_APPROVED;
                replenishmentRequest.Approved_By__c = UserInfo.getUserId();
                replenishmentRequest.Approval_Date__c = System.now();
                replenishmentRequest.Approval_Comments__c = comments;
                
                // Create purchase order or work order
                createPurchaseOrder(replenishmentRequest);
                
            } else {
                replenishmentRequest.Status__c = STATUS_REJECTED;
                replenishmentRequest.Rejected_By__c = UserInfo.getUserId();
                replenishmentRequest.Rejection_Date__c = System.now();
                replenishmentRequest.Rejection_Comments__c = comments;
            }
            
            update replenishmentRequest;
            
            // Send notification to requester
            sendApprovalResultNotification(replenishmentRequest, isApproved);
            
        } catch (Exception e) {
            System.debug('Error processing approval: ' + e.getMessage());
            throw new ReplenishmentException('Failed to process approval: ' + e.getMessage());
        }
    }
    
    /**
     * @description Complete replenishment request after stock is received
     * @param replenishmentId Replenishment request record ID
     * @param actualQuantityReceived Actual quantity received
     */
    public static void completeReplenishment(Id replenishmentId, Integer actualQuantityReceived) {
        try {
            // Get replenishment request
            Replenishment_Request__c replenishmentRequest = [
                SELECT Id, Product__c, Requested_Quantity__c, Status__c, Product__r.Stock_Level__c
                FROM Replenishment_Request__c 
                WHERE Id = :replenishmentId 
                LIMIT 1
            ];
            
            if (replenishmentRequest == null) {
                throw new IllegalArgumentException('Replenishment request not found');
            }
            
            if (replenishmentRequest.Status__c != STATUS_APPROVED) {
                throw new ReplenishmentException('Only approved requests can be completed');
            }
            
            // Update replenishment request status
            replenishmentRequest.Status__c = STATUS_COMPLETED;
            replenishmentRequest.Actual_Quantity_Received__c = actualQuantityReceived;
            replenishmentRequest.Completion_Date__c = System.now();
            replenishmentRequest.Completed_By__c = UserInfo.getUserId();
            
            update replenishmentRequest;
            
            // Update product stock level
            updateProductStock(replenishmentRequest.Product__c, actualQuantityReceived);
            
            // Send completion notification
            sendCompletionNotification(replenishmentRequest);
            
        } catch (Exception e) {
            System.debug('Error completing replenishment: ' + e.getMessage());
            throw new ReplenishmentException('Failed to complete replenishment: ' + e.getMessage());
        }
    }
    
    /**
     * @description Create approval task for replenishment request
     * @param replenishmentRequest Replenishment request record
     * @param product Product2 record
     */
    private static void createApprovalTask(Replenishment_Request__c replenishmentRequest, Product2 product) {
        try {
            // Find approver (Operations Manager or Product Owner)
            Id approverId = findApprover(product.Product_Owner__c);
            
            Task approvalTask = new Task(
                Subject = 'Replenishment Approval Required - ' + product.Name,
                WhatId = replenishmentRequest.Id,
                Status = 'Open',
                Priority = 'High',
                Type = 'Replenishment',
                Description = 'Replenishment request for ' + product.Name + 
                            '\nRequested Quantity: ' + replenishmentRequest.Requested_Quantity__c +
                            '\nCurrent Stock: ' + replenishmentRequest.Current_Stock_Level__c +
                            '\nThreshold: ' + replenishmentRequest.Stock_Threshold__c +
                            '\nReason: ' + replenishmentRequest.Reason__c,
                OwnerId = approverId
            );
            
            insert approvalTask;
            
        } catch (Exception e) {
            System.debug('Error creating approval task: ' + e.getMessage());
        }
    }
    
    /**
     * @description Find appropriate approver for replenishment request
     * @param productOwnerId Product owner user ID
     * @return Id of approver user
     */
    private static Id findApprover(Id productOwnerId) {
        try {
            // Try to find Operations Manager role
            List<User> operationsManagers = [
                SELECT Id FROM User 
                WHERE Profile.Name = 'Operations Manager' 
                AND IsActive = true 
                LIMIT 1
            ];
            
            if (!operationsManagers.isEmpty()) {
                return operationsManagers[0].Id;
            }
            
            // Fallback to product owner or current user
            return productOwnerId != null ? productOwnerId : UserInfo.getUserId();
            
        } catch (Exception e) {
            System.debug('Error finding approver: ' + e.getMessage());
            return UserInfo.getUserId();
        }
    }
    
    /**
     * @description Create purchase order for approved replenishment
     * @param replenishmentRequest Approved replenishment request
     */
    private static void createPurchaseOrder(Replenishment_Request__c replenishmentRequest) {
        try {
            // This would typically create a Purchase Order record
            // For now, we'll just log the action
            System.debug('Creating purchase order for replenishment: ' + replenishmentRequest.Id);
            
            // In a real implementation, you would:
            // 1. Create Purchase_Order__c record
            // 2. Create Purchase_Order_Line_Item__c records
            // 3. Set up approval process for PO
            // 4. Send notifications to procurement team
            
        } catch (Exception e) {
            System.debug('Error creating purchase order: ' + e.getMessage());
        }
    }
    
    /**
     * @description Update product stock level after replenishment
     * @param productId Product2 record ID
     * @param quantityReceived Quantity received
     */
    private static void updateProductStock(Id productId, Integer quantityReceived) {
        try {
            Product2 product = [SELECT Id, Stock_Level__c FROM Product2 WHERE Id = :productId LIMIT 1];
            
            // Update stock level
            product.Stock_Level__c = (product.Stock_Level__c != null ? product.Stock_Level__c : 0) + quantityReceived;
            product.Last_Replenishment_Date__c = System.now();
            
            update product;
            
        } catch (Exception e) {
            System.debug('Error updating product stock: ' + e.getMessage());
        }
    }
    
    /**
     * @description Send approval notification
     * @param replenishmentRequest Replenishment request record
     * @param product Product2 record
     */
    private static void sendApprovalNotification(Replenishment_Request__c replenishmentRequest, Product2 product) {
        try {
            EmailNotificationService.sendReplenishmentApprovalNotification(replenishmentRequest, product);
        } catch (Exception e) {
            System.debug('Error sending approval notification: ' + e.getMessage());
        }
    }
    
    /**
     * @description Send approval result notification
     * @param replenishmentRequest Replenishment request record
     * @param isApproved Whether request was approved
     */
    private static void sendApprovalResultNotification(Replenishment_Request__c replenishmentRequest, Boolean isApproved) {
        try {
            EmailNotificationService.sendApprovalResultNotification(replenishmentRequest, isApproved);
        } catch (Exception e) {
            System.debug('Error sending approval result notification: ' + e.getMessage());
        }
    }
    
    /**
     * @description Send completion notification
     * @param replenishmentRequest Completed replenishment request
     */
    private static void sendCompletionNotification(Replenishment_Request__c replenishmentRequest) {
        try {
            EmailNotificationService.sendReplenishmentCompletionNotification(replenishmentRequest);
        } catch (Exception e) {
            System.debug('Error sending completion notification: ' + e.getMessage());
        }
    }
    
    /**
     * @description Custom exception class for replenishment operations
     */
    public class ReplenishmentException extends Exception {}
}
