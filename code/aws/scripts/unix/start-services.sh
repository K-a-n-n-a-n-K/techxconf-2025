#!/bin/bash
# Unix/Mac Shell Script to start all microservices in separate terminal windows
# This will use AWS SAM Local to run the services

echo "========================================"
echo "Starting AWS Microservices"
echo "========================================"
echo ""

# Check if SAM CLI is installed
if ! command -v sam &> /dev/null; then
    echo "ERROR: AWS SAM CLI is not installed or not in PATH"
    echo "Please install SAM CLI: https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/install-sam-cli.html"
    exit 1
fi

echo "SAM CLI found. Starting services..."
echo ""

# Get the script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR"

# Detect OS for terminal commands
OS="$(uname)"

open_terminal() {
    local title="$1"
    local command="$2"

    if [[ "$OS" == "Darwin" ]]; then
        # macOS
        osascript <<EOF
tell application "Terminal"
    do script "cd '$SCRIPT_DIR' && printf '\\033]0;$title\\007' && $command"
    activate
end tell
EOF
    elif [[ "$OS" == "Linux" ]]; then
        # Linux - try different terminal emulators
        if command -v gnome-terminal &> /dev/null; then
            gnome-terminal --title="$title" -- bash -c "cd '$SCRIPT_DIR' && $command; exec bash"
        elif command -v xterm &> /dev/null; then
            xterm -title "$title" -e "cd '$SCRIPT_DIR' && $command; exec bash" &
        elif command -v konsole &> /dev/null; then
            konsole --title "$title" -e bash -c "cd '$SCRIPT_DIR' && $command; exec bash" &
        else
            echo "No suitable terminal emulator found. Please install gnome-terminal, xterm, or konsole."
            exit 1
        fi
    fi
}

echo "[1/4] Starting Order Service API on port 3000..."
open_terminal "Order Service API" "echo '========================================'; echo 'ORDER SERVICE API (Port 3000)'; echo '========================================'; echo ''; sam local start-api --port 3000"

sleep 2

echo "[2/4] Starting Notification Service Monitor..."
open_terminal "Notification Service" "echo '========================================'; echo 'NOTIFICATION SERVICE MONITOR'; echo '========================================'; echo ''; echo 'Monitoring for test invocations...'; echo 'To test, run:'; echo '  sam local invoke NotificationServiceFunction -e test-events/sqs-notification-event.json'; echo ''; bash"

sleep 1

echo "[3/4] Starting Shipment Service Monitor..."
open_terminal "Shipment Service" "echo '========================================'; echo 'SHIPMENT SERVICE MONITOR'; echo '========================================'; echo ''; echo 'Monitoring for test invocations...'; echo 'To test, run:'; echo '  sam local invoke ShipmentServiceFunction -e test-events/sqs-shipment-event.json'; echo ''; bash"

sleep 1

echo "[4/4] Starting Inventory Service Monitor..."
open_terminal "Inventory Service" "echo '========================================'; echo 'INVENTORY SERVICE MONITOR'; echo '========================================'; echo ''; echo 'Monitoring for test invocations...'; echo 'To test, run:'; echo '  sam local invoke InventoryServiceFunction -e test-events/sqs-inventory-event.json'; echo ''; bash"

echo ""
echo "========================================"
echo "All services started in separate windows!"
echo "========================================"
echo ""
echo "Order Service API: http://localhost:3000"
echo ""
echo "To test Order Service:"
echo "  curl -X POST http://localhost:3000/orders -H 'Content-Type: application/json' -d '{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}'"
echo ""
echo "Or use the test script:"
echo "  ./test-order-service.sh"
echo ""
echo "To close services, close each terminal window or press CTRL+C in each window."
echo ""
