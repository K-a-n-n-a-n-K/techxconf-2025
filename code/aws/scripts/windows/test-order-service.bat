@echo off
REM Test script for Order Service

echo ========================================
echo Testing Order Service
echo ========================================
echo.

echo Sending POST request to create order...
echo.

curl -X POST http://localhost:3000/orders ^
  -H "Content-Type: application/json" ^
  -d "{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}"

echo.
echo.
echo ========================================
echo Test completed!
echo ========================================
echo.
pause
