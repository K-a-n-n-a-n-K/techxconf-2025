@echo off
REM Start Order Service only

echo ========================================
echo Starting Order Service
echo ========================================
echo.

REM Get the AWS root directory (parent of scripts/windows)
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%..\.."
set "AWS_DIR=%CD%"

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

echo Starting Order Service API on port 3000...
start "Order Service API" cmd /k "color 0A && cd /d "%AWS_DIR%\order-service" && node server.js"

echo.
echo ========================================
echo Order Service started!
echo ========================================
echo.
echo Order Service API: http://localhost:3000
echo.
echo Test with:
echo   curl -X POST http://localhost:3000/orders -H "Content-Type: application/json" -d "{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}"
echo.
echo Or run: test-order-service.bat
echo.
echo The service is running in a separate window.
echo To stop it, close its window or press Ctrl+C in that window.
echo.
pause
