# PowerShell script to start all Azure Function services in separate windows
# This allows you to monitor logs for each service independently

Write-Host "Starting Order Management Services..." -ForegroundColor Green
Write-Host "This will open 4 separate windows for each service" -ForegroundColor Yellow
Write-Host ""

# Get the current directory
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path

# Function to start a service in a new window
function Start-Service {
    param(
        [string]$ServiceName,
        [string]$ServicePath,
        [string]$Color
    )

    Write-Host "Starting $ServiceName..." -ForegroundColor $Color

    $fullPath = Join-Path $scriptPath $ServicePath

    # Start a new PowerShell window that runs func start
    Start-Process powershell -ArgumentList @(
        "-NoExit",
        "-Command",
        "Write-Host '========================================' -ForegroundColor $Color; " +
        "Write-Host '$ServiceName' -ForegroundColor $Color; " +
        "Write-Host '========================================' -ForegroundColor $Color; " +
        "Write-Host ''; " +
        "Set-Location '$fullPath'; " +
        "func start"
    )

    # Small delay to stagger the startups
    Start-Sleep -Seconds 2
}

# Check if Azure Functions Core Tools is installed
try {
    $funcVersion = func --version
    Write-Host "Azure Functions Core Tools version: $funcVersion" -ForegroundColor Cyan
    Write-Host ""
} catch {
    Write-Host "ERROR: Azure Functions Core Tools not found!" -ForegroundColor Red
    Write-Host "Please install it from: https://docs.microsoft.com/azure/azure-functions/functions-run-local" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# Start each service in a new window
Start-Service -ServiceName "ORDER SERVICE" -ServicePath "OrderService" -Color "Green"
Start-Service -ServiceName "NOTIFICATION SERVICE" -ServicePath "NotificationService" -Color "Cyan"
Start-Service -ServiceName "SHIPMENT SERVICE" -ServicePath "ShipmentService" -Color "Yellow"
Start-Service -ServiceName "INVENTORY SERVICE" -ServicePath "InventoryService" -Color "Magenta"

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "All services are starting!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Service URLs (once started):" -ForegroundColor White
Write-Host "  - Order Service:        http://localhost:7071/api/orders" -ForegroundColor Gray
Write-Host "  - Notification Service: Listening to Service Bus" -ForegroundColor Gray
Write-Host "  - Shipment Service:     Listening to Service Bus" -ForegroundColor Gray
Write-Host "  - Inventory Service:    Listening to Service Bus" -ForegroundColor Gray
Write-Host ""
Write-Host "To test, send a POST request to Order Service:" -ForegroundColor Yellow
Write-Host '  Invoke-RestMethod -Uri "http://localhost:7071/api/orders" `' -ForegroundColor Gray
Write-Host '    -Method POST `' -ForegroundColor Gray
Write-Host '    -ContentType "application/json" `' -ForegroundColor Gray
Write-Host '    -Body (@{' -ForegroundColor Gray
Write-Host '      CustomerName = "John Doe"' -ForegroundColor Gray
Write-Host '      Product = "Laptop"' -ForegroundColor Gray
Write-Host '      Quantity = 2' -ForegroundColor Gray
Write-Host '      TotalAmount = 2999.99' -ForegroundColor Gray
Write-Host '    } | ConvertTo-Json)' -ForegroundColor Gray
Write-Host ""
Write-Host "Press Ctrl+C in each window to stop the services" -ForegroundColor Yellow
Write-Host ""
