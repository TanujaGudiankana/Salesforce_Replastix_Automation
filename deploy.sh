#!/bin/bash

# Salesforce RePlastix Automation - Deployment Script
# This script helps deploy the project components to Salesforce

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}=== Salesforce RePlastix Automation Deployment ===${NC}"
    echo -e "${YELLOW}Starting deployment process...${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}$1${NC}"
}

# Check if Salesforce CLI is installed
check_sf_cli() {
    if ! command -v sf &> /dev/null; then
        print_error "Salesforce CLI not found. Please install it first:"
        echo "https://developer.salesforce.com/tools/sfdxcli"
        exit 1
    fi
    
    SF_VERSION=$(sf --version)
    print_success "Salesforce CLI version: $SF_VERSION"
}

# Authenticate to Salesforce
authenticate() {
    print_info "Authenticating to Salesforce..."
    
    if sf org login web --instance-url https://login.salesforce.com --alias replastix-dev; then
        print_success "Authentication successful!"
    else
        print_error "Authentication failed. Please check your credentials."
        exit 1
    fi
}

# Deploy Apex classes
deploy_apex() {
    print_info "Deploying Apex classes..."
    
    if sf project deploy start --source-dir src/apex --target-org replastix-dev; then
        print_success "Apex classes deployed successfully!"
    else
        print_error "Apex deployment failed. Check the error messages above."
    fi
}

# Deploy Flows
deploy_flows() {
    print_info "Deploying Flows..."
    
    if sf project deploy start --source-dir src/flows --target-org replastix-dev; then
        print_success "Flows deployed successfully!"
    else
        print_error "Flow deployment failed. Check the error messages above."
    fi
}

# Run tests
run_tests() {
    print_info "Running tests..."
    
    if sf apex run test --class-names "InventoryTriggerTest,ReplenishmentHandlerTest" --target-org replastix-dev; then
        print_success "Tests completed successfully!"
    else
        print_error "Test execution failed. Check the error messages above."
    fi
}

# Display deployment summary
show_summary() {
    echo ""
    echo -e "${GREEN}=== Deployment Summary ===${NC}"
    print_success "Apex Classes: InventoryTrigger, InventoryTriggerHandler, ReplenishmentHandler, EmailNotificationService"
    print_success "Flows: StockThresholdFlow, ReplenishmentApprovalFlow, OrderStatusUpdateFlow"
    print_success "Tests: InventoryTriggerTest, ReplenishmentHandlerTest"
    
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo "1. Configure custom fields in Salesforce Setup"
    echo "2. Set up profiles and permissions"
    echo "3. Configure email templates"
    echo "4. Test the automation flows"
    
    echo ""
    print_success "Deployment completed!"
}

# Main execution
main() {
    print_status
    check_sf_cli
    authenticate
    deploy_apex
    deploy_flows
    run_tests
    show_summary
}

# Run main function
main "$@"
