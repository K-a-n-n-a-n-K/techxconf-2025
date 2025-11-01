#!/bin/bash
# Start all microservices in separate terminal windows (No SAM required)

echo "========================================"
echo "Starting All Microservices"
echo "========================================"
echo ""

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "ERROR: Node.js is not installed or not in PATH"
    echo "Please install Node.js: https://nodejs.org/"
    exit 1
fi

echo "Node.js found."
echo ""

# Get the AWS root directory (parent of scripts/unix)
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
AWS_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$AWS_DIR"

echo "========================================"
echo "Starting Services"
echo "========================================"
echo ""

# Detect OS for terminal commands
OS="$(uname)"

open_terminal() {
    local title="$1"
    local service_dir="$2"
    local command="$3"

    if [[ "$OS" == "Darwin" ]]; then
        # macOS
        osascript <<EOF
tell application "Terminal"
    do script "cd '$AWS_DIR/$service_dir' && printf '\\033]0;$title\\007' && $command"
    activate
end tell
EOF
    elif [[ "$OS" == "Linux" ]]; then
        # Linux - try different terminal emulators
        if command -v gnome-terminal &> /dev/null; then
            gnome-terminal --title="$title" -- bash -c "cd '$AWS_DIR/$service_dir' && $command; exec bash"
        elif command -v xterm &> /dev/null; then
            xterm -title "$title" -e "cd '$AWS_DIR/$service_dir' && $command; exec bash" &
        elif command -v konsole &> /dev/null; then
            konsole --title "$title" -e bash -c "cd '$AWS_DIR/$service_dir' && $command; exec bash" &
        else
            echo "No suitable terminal emulator found. Please install gnome-terminal, xterm, or konsole."
            exit 1
        fi
    fi
}

echo "[1/4] Starting Order Service API on port 3000..."
open_terminal "Order Service API" "order-service" "node server.js"

sleep 2

echo "[2/4] Starting Notification Service..."
open_terminal "Notification Service" "notification-service" "node test-runner.js"

sleep 1

echo "[3/4] Starting Shipment Service..."
open_terminal "Shipment Service" "shipment-service" "node test-runner.js"

sleep 1

echo "[4/4] Starting Inventory Service..."
open_terminal "Inventory Service" "inventory-service" "node test-runner.js"

echo ""
echo "========================================"
echo "All services started!"
echo "========================================"
echo ""
echo "Order Service API: http://localhost:3000"
echo ""
echo "Test with:"
echo "  curl -X POST http://localhost:3000/orders -H 'Content-Type: application/json' -d '{\"customerId\":\"CUST-123\",\"items\":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}'"
echo ""
echo "Or run: ./test-order-service.sh"
echo ""
echo "Each service is running in its own terminal window."
echo "To stop a service, close its window or press Ctrl+C."
echo ""
