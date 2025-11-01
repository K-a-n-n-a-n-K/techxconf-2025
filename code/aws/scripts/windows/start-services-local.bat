@echo off
REM Windows Batch Script to test Lambda functions locally with mock events
REM This simulates SQS events for testing the consumer services

echo ========================================
echo Starting AWS Lambda Services Locally
echo ========================================
echo.

REM Check if SAM CLI is installed
where sam >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: AWS SAM CLI is not installed or not in PATH
    echo Please install SAM CLI: https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/install-sam-cli.html
    pause
    exit /b 1
)

echo SAM CLI found. Setting up test environment...
echo.

REM Get the current directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%"

REM Create test-events directory if it doesn't exist
if not exist "test-events" mkdir test-events

echo Creating test event files...

REM Create order event for Order Service
echo Creating order-event.json...
echo { > test-events\order-event.json
echo   "httpMethod": "POST", >> test-events\order-event.json
echo   "path": "/orders", >> test-events\order-event.json
echo   "body": "{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}" >> test-events\order-event.json
echo } >> test-events\order-event.json

echo Test events created!
echo.

echo ========================================
echo Starting services in separate windows
echo ========================================
echo.

echo [1/4] Starting Order Service API...
start "Order Service API" cmd /k "color 0A && echo ======================================== && echo ORDER SERVICE API (Port 3000) && echo ======================================== && echo. && sam local start-api --port 3000"

timeout /t 5 /nobreak >nul

echo [2/4] Starting Notification Service Monitor...
start "Notification Service" cmd /k "color 0B && echo ======================================== && echo NOTIFICATION SERVICE MONITOR && echo ======================================== && echo. && echo Monitoring for test invocations... && echo To test, run: && echo   sam local invoke NotificationServiceFunction -e test-events/sqs-notification-event.json && echo. && cmd"

echo [3/4] Starting Shipment Service Monitor...
start "Shipment Service" cmd /k "color 0C && echo ======================================== && echo SHIPMENT SERVICE MONITOR && echo ======================================== && echo. && echo Monitoring for test invocations... && echo To test, run: && echo   sam local invoke ShipmentServiceFunction -e test-events/sqs-shipment-event.json && echo. && cmd"

echo [4/4] Starting Inventory Service Monitor...
start "Inventory Service" cmd /k "color 0E && echo ======================================== && echo INVENTORY SERVICE MONITOR && echo ======================================== && echo. && echo Monitoring for test invocations... && echo To test, run: && echo   sam local invoke InventoryServiceFunction -e test-events/sqs-inventory-event.json && echo. && cmd"

echo.
echo ========================================
echo All services started in separate windows!
echo ========================================
echo.
echo Order Service API: http://localhost:3000
echo.
echo To test Order Service:
echo   curl -X POST http://localhost:3000/orders -H "Content-Type: application/json" -d "{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}"
echo.
echo Or use the test script:
echo   test-order-service.bat
echo.
echo To close all services, close each window or press CTRL+C in each window.
echo.
pause
