#!/bin/bash
# Test all Lambda functions with mock events

echo "========================================"
echo "Testing All Lambda Functions Locally"
echo "========================================"
echo ""

echo "[1/4] Testing Order Service..."
echo "----------------------------------------"
sam local invoke OrderServiceFunction -e test-events/order-event.json
echo ""
echo ""

echo "[2/4] Testing Notification Service..."
echo "----------------------------------------"
sam local invoke NotificationServiceFunction -e test-events/sqs-notification-event.json
echo ""
echo ""

echo "[3/4] Testing Shipment Service..."
echo "----------------------------------------"
sam local invoke ShipmentServiceFunction -e test-events/sqs-shipment-event.json
echo ""
echo ""

echo "[4/4] Testing Inventory Service..."
echo "----------------------------------------"
sam local invoke InventoryServiceFunction -e test-events/sqs-inventory-event.json
echo ""
echo ""

echo "========================================"
echo "All tests completed!"
echo "========================================"
echo ""
