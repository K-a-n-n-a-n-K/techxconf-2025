@echo off
REM Start all microservices in separate windows (No SAM required)

echo ========================================
echo Starting All Microservices
echo ========================================
echo.

REM Check if Node.js is installed
where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Node.js is not installed or not in PATH
    echo Please install Node.js: https://nodejs.org/
    pause
    exit /b 1
)

echo Node.js found.
echo.

REM Get the AWS root directory (parent of scripts/windows)
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%..\.."
set "AWS_DIR=%CD%"

echo ========================================
echo Starting Services
echo ========================================

echo [1/4] Starting Order Service API on port 3000...
start "Order Service API" cmd /k "color 0A && cd /d "%AWS_DIR%\order-service" && node server.js"

timeout /t 2 /nobreak >nul

echo [2/4] Starting Notification Service...
start "Notification Service" cmd /k "color 0B && cd /d "%AWS_DIR%\notification-service" && node test-runner.js"

timeout /t 1 /nobreak >nul

echo [3/4] Starting Shipment Service...
start "Shipment Service" cmd /k "color 0C && cd /d "%AWS_DIR%\shipment-service" && node test-runner.js"

timeout /t 1 /nobreak >nul

echo [4/4] Starting Inventory Service...
start "Inventory Service" cmd /k "color 0E && cd /d "%AWS_DIR%\inventory-service" && node test-runner.js"

echo.
echo ========================================
echo All services started!
echo ========================================
echo.
echo Order Service API: http://localhost:3000
echo.
echo Test with:
echo   curl -X POST http://localhost:3000/orders -H "Content-Type: application/json" -d "{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}"
echo.
echo Or run: test-order-service.bat
echo.
echo Each service is running in its own window.
echo To stop a service, close its window or press Ctrl+C.
echo.
pause
