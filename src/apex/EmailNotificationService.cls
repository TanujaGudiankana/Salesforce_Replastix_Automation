/**
 * @description Service class for sending email notifications
 * @author RePlastix Innovations
 * @version 1.0
 * @created 2024-01-01
 */
public class EmailNotificationService {
    
    // Email template names
    private static final String LOW_STOCK_TEMPLATE = 'Low_Stock_Alert';
    private static final String REPLENISHMENT_APPROVAL_TEMPLATE = 'Replenishment_Approval_Required';
    private static final String APPROVAL_RESULT_TEMPLATE = 'Replenishment_Approval_Result';
    private static final String COMPLETION_TEMPLATE = 'Replenishment_Completed';
    
    /**
     * @description Send low stock notifications to warehouse manager
     * @param lowStockProducts List of Product2 records with low stock
     */
    public static void sendLowStockNotifications(List<Product2> lowStockProducts) {
        try {
            if (lowStockProducts == null || lowStockProducts.isEmpty()) {
                return;
            }
            
            // Get warehouse manager users
            List<User> warehouseManagers = getWarehouseManagers();
            
            if (warehouseManagers.isEmpty()) {
                System.debug('No warehouse managers found for low stock notifications');
                return;
            }
            
            // Prepare email content
            String emailBody = prepareLowStockEmailBody(lowStockProducts);
            String emailSubject = 'Low Stock Alert - ' + lowStockProducts.size() + ' Product(s)';
            
            // Send emails to warehouse managers
            for (User warehouseManager : warehouseManagers) {
                sendEmail(warehouseManager.Email, emailSubject, emailBody, null);
            }
            
            System.debug('Low stock notifications sent to ' + warehouseManagers.size() + ' warehouse managers');
            
        } catch (Exception e) {
            System.debug('Error sending low stock notifications: ' + e.getMessage());
        }
    }
    
    /**
     * @description Send replenishment approval notification
     * @param replenishmentRequest Replenishment request record
     * @param product Product2 record
     */
    public static void sendReplenishmentApprovalNotification(Replenishment_Request__c replenishmentRequest, Product2 product) {
        try {
            if (replenishmentRequest == null || product == null) {
                return;
            }
            
            // Get approver information
            User approver = getApproverUser(replenishmentRequest);
            
            if (approver == null) {
                System.debug('Approver not found for replenishment request: ' + replenishmentRequest.Id);
                return;
            }
            
            // Prepare email content
            String emailBody = prepareApprovalEmailBody(replenishmentRequest, product);
            String emailSubject = 'Replenishment Approval Required - ' + product.Name;
            
            // Send email to approver
            sendEmail(approver.Email, emailSubject, emailBody, replenishmentRequest.Id);
            
            System.debug('Approval notification sent to: ' + approver.Email);
            
        } catch (Exception e) {
            System.debug('Error sending approval notification: ' + e.getMessage());
        }
    }
    
    /**
     * @description Send approval result notification to requester
     * @param replenishmentRequest Replenishment request record
     * @param isApproved Whether request was approved
     */
    public static void sendApprovalResultNotification(Replenishment_Request__c replenishmentRequest, Boolean isApproved) {
        try {
            if (replenishmentRequest == null) {
                return;
            }
            
            // Get requester information
            User requester = [SELECT Id, Email, Name FROM User WHERE Id = :replenishmentRequest.Requested_By__c LIMIT 1];
            
            if (requester == null) {
                System.debug('Requester not found for replenishment request: ' + replenishmentRequest.Id);
                return;
            }
            
            // Prepare email content
            String emailBody = prepareApprovalResultEmailBody(replenishmentRequest, isApproved);
            String emailSubject = 'Replenishment Request ' + (isApproved ? 'Approved' : 'Rejected') + ' - ' + replenishmentRequest.Id;
            
            // Send email to requester
            sendEmail(requester.Email, emailSubject, emailBody, replenishmentRequest.Id);
            
            System.debug('Approval result notification sent to: ' + requester.Email);
            
        } catch (Exception e) {
            System.debug('Error sending approval result notification: ' + e.getMessage());
        }
    }
    
    /**
     * @description Send replenishment completion notification
     * @param replenishmentRequest Completed replenishment request
     */
    public static void sendReplenishmentCompletionNotification(Replenishment_Request__c replenishmentRequest) {
        try {
            if (replenishmentRequest == null) {
                return;
            }
            
            // Get warehouse manager users
            List<User> warehouseManagers = getWarehouseManagers();
            
            if (warehouseManagers.isEmpty()) {
                System.debug('No warehouse managers found for completion notifications');
                return;
            }
            
            // Prepare email content
            String emailBody = prepareCompletionEmailBody(replenishmentRequest);
            String emailSubject = 'Replenishment Completed - ' + replenishmentRequest.Id;
            
            // Send emails to warehouse managers
            for (User warehouseManager : warehouseManagers) {
                sendEmail(warehouseManager.Email, emailSubject, emailBody, replenishmentRequest.Id);
            }
            
            System.debug('Completion notifications sent to ' + warehouseManagers.size() + ' warehouse managers');
            
        } catch (Exception e) {
            System.debug('Error sending completion notifications: ' + e.getMessage());
        }
    }
    
    /**
     * @description Get warehouse manager users
     * @return List of warehouse manager users
     */
    private static List<User> getWarehouseManagers() {
        try {
            return [SELECT Id, Email, Name FROM User 
                    WHERE Profile.Name = 'Warehouse Manager' 
                    AND IsActive = true];
        } catch (Exception e) {
            System.debug('Error getting warehouse managers: ' + e.getMessage());
            return new List<User>();
        }
    }
    
    /**
     * @description Get approver user for replenishment request
     * @param replenishmentRequest Replenishment request record
     * @return User record of approver
     */
    private static User getApproverUser(Replenishment_Request__c replenishmentRequest) {
        try {
            // Try to find Operations Manager first
            List<User> operationsManagers = [SELECT Id, Email, Name FROM User 
                                           WHERE Profile.Name = 'Operations Manager' 
                                           AND IsActive = true 
                                           LIMIT 1];
            
            if (!operationsManagers.isEmpty()) {
                return operationsManagers[0];
            }
            
            // Fallback to current user
            return [SELECT Id, Email, Name FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            
        } catch (Exception e) {
            System.debug('Error getting approver user: ' + e.getMessage());
            return null;
        }
    }
    
    /**
     * @description Prepare low stock email body
     * @param lowStockProducts List of Product2 records with low stock
     * @return Formatted email body
     */
    private static String prepareLowStockEmailBody(List<Product2> lowStockProducts) {
        String body = '<html><body>';
        body += '<h2>Low Stock Alert</h2>';
        body += '<p>The following products have stock levels below their thresholds:</p>';
        body += '<table border="1" style="border-collapse: collapse; width: 100%;">';
        body += '<tr><th>Product Name</th><th>Current Stock</th><th>Threshold</th><th>Product Owner</th></tr>';
        
        for (Product2 product : lowStockProducts) {
            body += '<tr>';
            body += '<td>' + (product.Name != null ? product.Name : 'N/A') + '</td>';
            body += '<td>' + (product.Stock_Level__c != null ? product.Stock_Level__c : 'N/A') + '</td>';
            body += '<td>' + (product.Stock_Threshold__c != null ? product.Stock_Threshold__c : 'N/A') + '</td>';
            body += '<td>' + (product.Product_Owner__c != null ? product.Product_Owner__c : 'N/A') + '</td>';
            body += '</tr>';
        }
        
        body += '</table>';
        body += '<p>Please review these products and take appropriate action.</p>';
        body += '<p>This is an automated notification from RePlastix Innovations.</p>';
        body += '</body></html>';
        
        return body;
    }
    
    /**
     * @description Prepare approval email body
     * @param replenishmentRequest Replenishment request record
     * @param product Product2 record
     * @return Formatted email body
     */
    private static String prepareApprovalEmailBody(Replenishment_Request__c replenishmentRequest, Product2 product) {
        String body = '<html><body>';
        body += '<h2>Replenishment Approval Required</h2>';
        body += '<p>A replenishment request has been submitted and requires your approval:</p>';
        body += '<table border="1" style="border-collapse: collapse; width: 100%;">';
        body += '<tr><th>Field</th><th>Value</th></tr>';
        body += '<tr><td>Product</td><td>' + (product.Name != null ? product.Name : 'N/A') + '</td></tr>';
        body += '<tr><td>Requested Quantity</td><td>' + replenishmentRequest.Requested_Quantity__c + '</td></tr>';
        body += '<tr><td>Current Stock</td><td>' + replenishmentRequest.Current_Stock_Level__c + '</td></tr>';
        body += '<tr><td>Stock Threshold</td><td>' + replenishmentRequest.Stock_Threshold__c + '</td></tr>';
        body += '<tr><td>Reason</td><td>' + (replenishmentRequest.Reason__c != null ? replenishmentRequest.Reason__c : 'N/A') + '</td></tr>';
        body += '<tr><td>Requested By</td><td>' + replenishmentRequest.Requested_By__c + '</td></tr>';
        body += '<tr><td>Request Date</td><td>' + replenishmentRequest.Request_Date__c + '</td></tr>';
        body += '</table>';
        body += '<p>Please review and approve or reject this request.</p>';
        body += '<p>This is an automated notification from RePlastix Innovations.</p>';
        body += '</body></html>';
        
        return body;
    }
    
    /**
     * @description Prepare approval result email body
     * @param replenishmentRequest Replenishment request record
     * @param isApproved Whether request was approved
     * @return Formatted email body
     */
    private static String prepareApprovalResultEmailBody(Replenishment_Request__c replenishmentRequest, Boolean isApproved) {
        String body = '<html><body>';
        body += '<h2>Replenishment Request ' + (isApproved ? 'Approved' : 'Rejected') + '</h2>';
        body += '<p>Your replenishment request has been ' + (isApproved ? 'approved' : 'rejected') + ':</p>';
        body += '<table border="1" style="border-collapse: collapse; width: 100%;">';
        body += '<tr><th>Field</th><th>Value</th></tr>';
        body += '<tr><td>Request ID</td><td>' + replenishmentRequest.Id + '</td></tr>';
        body += '<tr><td>Product</td><td>' + replenishmentRequest.Product__r.Name + '</td></tr>';
        body += '<tr><td>Requested Quantity</td><td>' + replenishmentRequest.Requested_Quantity__c + '</td></tr>';
        body += '<tr><td>Status</td><td>' + replenishmentRequest.Status__c + '</td></tr>';
        
        if (isApproved) {
            body += '<tr><td>Approved By</td><td>' + replenishmentRequest.Approved_By__c + '</td></tr>';
            body += '<tr><td>Approval Date</td><td>' + replenishmentRequest.Approval_Date__c + '</td></tr>';
            body += '<tr><td>Comments</td><td>' + (replenishmentRequest.Approval_Comments__c != null ? replenishmentRequest.Approval_Comments__c : 'N/A') + '</td></tr>';
        } else {
            body += '<tr><td>Rejected By</td><td>' + replenishmentRequest.Rejected_By__c + '</td></tr>';
            body += '<tr><td>Rejection Date</td><td>' + replenishmentRequest.Rejection_Date__c + '</td></tr>';
            body += '<tr><td>Comments</td><td>' + (replenishmentRequest.Rejection_Comments__c != null ? replenishmentRequest.Rejection_Comments__c : 'N/A') + '</td></tr>';
        }
        
        body += '</table>';
        body += '<p>This is an automated notification from RePlastix Innovations.</p>';
        body += '</body></html>';
        
        return body;
    }
    
    /**
     * @description Prepare completion email body
     * @param replenishmentRequest Completed replenishment request
     * @return Formatted email body
     */
    private static String prepareCompletionEmailBody(Replenishment_Request__c replenishmentRequest) {
        String body = '<html><body>';
        body += '<h2>Replenishment Completed</h2>';
        body += '<p>A replenishment request has been completed:</p>';
        body += '<table border="1" style="border-collapse: collapse; width: 100%;">';
        body += '<tr><th>Field</th><th>Value</th></tr>';
        body += '<tr><td>Request ID</td><td>' + replenishmentRequest.Id + '</td></tr>';
        body += '<tr><td>Product</td><td>' + replenishmentRequest.Product__c + '</td></tr>';
        body += '<tr><td>Requested Quantity</td><td>' + replenishmentRequest.Requested_Quantity__c + '</td></tr>';
        body += '<tr><td>Actual Quantity Received</td><td>' + replenishmentRequest.Actual_Quantity_Received__c + '</td></tr>';
        body += '<tr><td>Completion Date</td><td>' + replenishmentRequest.Completion_Date__c + '</td></tr>';
        body += '<tr><td>Completed By</td><td>' + replenishmentRequest.Completed_By__c + '</td></tr>';
        body += '</table>';
        body += '<p>Stock levels have been updated accordingly.</p>';
        body += '<p>This is an automated notification from RePlastix Innovations.</p>';
        body += '</body></html>';
        
        return body;
    }
    
    /**
     * @description Send email using Salesforce email service
     * @param recipientEmail Recipient email address
     * @param subject Email subject
     * @param body Email body (HTML)
     * @param relatedRecordId Related record ID for email tracking
     */
    private static void sendEmail(String recipientEmail, String subject, String body, Id relatedRecordId) {
        try {
            // Create email message
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[]{recipientEmail});
            email.setSubject(subject);
            email.setHtmlBody(body);
            
            // Set related record if provided
            if (relatedRecordId != null) {
                email.setWhatId(relatedRecordId);
            }
            
            // Set sender display name
            email.setSenderDisplayName('RePlastix Innovations - Automated System');
            
            // Send email
            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{email});
            
            System.debug('Email sent successfully to: ' + recipientEmail);
            
        } catch (Exception e) {
            System.debug('Error sending email to ' + recipientEmail + ': ' + e.getMessage());
        }
    }
}
