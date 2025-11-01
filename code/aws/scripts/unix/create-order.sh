#!/bin/bash
# Interactive script to create an order

echo ""
echo "========================================"
echo "  CREATE ORDER - Interactive"
echo "========================================"
echo ""
echo "This script will send a POST request to create an order."
echo ""
echo "Endpoint: http://localhost:3000/orders"
echo ""
echo "Sample Order Data:"
echo "{"
echo '  "customerId": "CUST-123",'
echo '  "items": ['
echo '    {'
echo '      "productId": "PROD-1",'
echo '      "productName": "Laptop",'
echo '      "quantity": 1,'
echo '      "price": 999.99'
echo '    }'
echo '  ],'
echo '  "totalAmount": 999.99'
echo "}"
echo ""
echo "========================================"
echo ""
read -p "Press Enter to send the request..."
echo ""
echo "Sending request..."
echo ""

curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-123","items":[{"productId":"PROD-1","productName":"Laptop","quantity":1,"price":999.99}],"totalAmount":999.99}'

echo ""
echo ""
echo "========================================"
echo "Request sent!"
echo "========================================"
echo ""
echo "Check the Order Service window for processing logs."
echo "Check the other service windows for triggered actions."
echo ""
read -p "Press Enter to exit..."
