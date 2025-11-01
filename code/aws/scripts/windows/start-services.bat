@echo off
REM Windows Batch Script to start all microservices in separate windows
REM This will use AWS SAM Local to run the services

echo ========================================
echo Starting AWS Microservices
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

echo SAM CLI found. Starting services...
echo.

REM Get the current directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%"

echo Starting Order Service API on port 3000...
start "Order Service API" cmd /k "echo ======================================== && echo ORDER SERVICE API (Port 3000) && echo ======================================== && sam local start-api --port 3000"

timeout /t 2 /nobreak >nul

echo.
echo Starting Notification Service Lambda Logs...
start "Notification Service Logs" cmd /k "echo ======================================== && echo NOTIFICATION SERVICE LOGS && echo ======================================== && echo Waiting for invocations... && echo Use 'sam logs -n NotificationServiceFunction --tail' after deployment && pause"

timeout /t 1 /nobreak >nul

echo.
echo Starting Shipment Service Lambda Logs...
start "Shipment Service Logs" cmd /k "echo ======================================== && echo SHIPMENT SERVICE LOGS && echo ======================================== && echo Waiting for invocations... && echo Use 'sam logs -n ShipmentServiceFunction --tail' after deployment && pause"

timeout /t 1 /nobreak >nul

echo.
echo Starting Inventory Service Lambda Logs...
start "Inventory Service Logs" cmd /k "echo ======================================== && echo INVENTORY SERVICE LOGS && echo ======================================== && echo Waiting for invocations... && echo Use 'sam logs -n InventoryServiceFunction --tail' after deployment && pause"

echo.
echo ========================================
echo All services started!
echo ========================================
echo.
echo Order Service API: http://localhost:3000
echo.
echo Test with:
echo curl -X POST http://localhost:3000/orders -H "Content-Type: application/json" -d "{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}"
echo.
echo Press any key to exit...
pause >nul
