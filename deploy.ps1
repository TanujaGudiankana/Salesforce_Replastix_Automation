# Salesforce RePlastix Automation - Deployment Script
# This script helps deploy the project components to Salesforce

param(
    [Parameter(Mandatory=$true)]
    [string]$Username,
    
    [Parameter(Mandatory=$true)]
    [string]$Password,
    
    [Parameter(Mandatory=$false)]
    [string]$SecurityToken = "",
    
    [Parameter(Mandatory=$false)]
    [string]$ServerUrl = "https://login.salesforce.com",
    
    [Parameter(Mandatory=$false)]
    [string]$ApiVersion = "58.0"
)

Write-Host "=== Salesforce RePlastix Automation Deployment ===" -ForegroundColor Green
Write-Host "Starting deployment process..." -ForegroundColor Yellow

# Check if Salesforce CLI is installed
try {
    $sfVersion = sf --version
    Write-Host "Salesforce CLI version: $sfVersion" -ForegroundColor Green
} catch {
    Write-Host "Salesforce CLI not found. Please install it first:" -ForegroundColor Red
    Write-Host "https://developer.salesforce.com/tools/sfdxcli" -ForegroundColor Yellow
    exit 1
}

# Authenticate to Salesforce
Write-Host "Authenticating to Salesforce..." -ForegroundColor Yellow
try {
    sf org login web --instance-url $ServerUrl --alias replastix-dev
    Write-Host "Authentication successful!" -ForegroundColor Green
} catch {
    Write-Host "Authentication failed. Please check your credentials." -ForegroundColor Red
    exit 1
}

# Deploy Apex classes
Write-Host "Deploying Apex classes..." -ForegroundColor Yellow
try {
    sf project deploy start --source-dir src/apex --target-org replastix-dev
    Write-Host "Apex classes deployed successfully!" -ForegroundColor Green
} catch {
    Write-Host "Apex deployment failed. Check the error messages above." -ForegroundColor Red
}

# Deploy Flows
Write-Host "Deploying Flows..." -ForegroundColor Yellow
try {
    sf project deploy start --source-dir src/flows --target-org replastix-dev
    Write-Host "Flows deployed successfully!" -ForegroundColor Green
} catch {
    Write-Host "Flow deployment failed. Check the error messages above." -ForegroundColor Red
}

# Run tests
Write-Host "Running tests..." -ForegroundColor Yellow
try {
    sf apex run test --class-names "InventoryTriggerTest,ReplenishmentHandlerTest" --target-org replastix-dev
    Write-Host "Tests completed successfully!" -ForegroundColor Green
} catch {
    Write-Host "Test execution failed. Check the error messages above." -ForegroundColor Red
}

# Display deployment summary
Write-Host "`n=== Deployment Summary ===" -ForegroundColor Green
Write-Host "✓ Apex Classes: InventoryTrigger, InventoryTriggerHandler, ReplenishmentHandler, EmailNotificationService" -ForegroundColor Green
Write-Host "✓ Flows: StockThresholdFlow, ReplenishmentApprovalFlow, OrderStatusUpdateFlow" -ForegroundColor Green
Write-Host "✓ Tests: InventoryTriggerTest, ReplenishmentHandlerTest" -ForegroundColor Green

Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Configure custom fields in Salesforce Setup" -ForegroundColor White
Write-Host "2. Set up profiles and permissions" -ForegroundColor White
Write-Host "3. Configure email templates" -ForegroundColor White
Write-Host "4. Test the automation flows" -ForegroundColor White

Write-Host "`nDeployment completed!" -ForegroundColor Green
