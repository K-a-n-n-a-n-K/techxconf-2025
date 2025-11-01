#!/bin/bash

# Bash script to start all Azure Function services in separate terminal windows
# This allows you to monitor logs for each service independently

echo "=========================================="
echo "Starting Order Management Services..."
echo "=========================================="
echo ""

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Check if Azure Functions Core Tools is installed
if ! command -v func &> /dev/null; then
    echo "ERROR: Azure Functions Core Tools not found!"
    echo "Please install it from: https://docs.microsoft.com/azure/azure-functions/functions-run-local"
    exit 1
fi

FUNC_VERSION=$(func --version)
echo "Azure Functions Core Tools version: $FUNC_VERSION"
echo ""

# Function to start a service in a new terminal
start_service() {
    SERVICE_NAME=$1
    SERVICE_PATH=$2
    COLOR=$3

    echo "Starting $SERVICE_NAME..."

    FULL_PATH="$SCRIPT_DIR/$SERVICE_PATH"

    # Detect the terminal emulator and start accordingly
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS - use Terminal.app
        osascript <<EOF
tell application "Terminal"
    do script "cd '$FULL_PATH' && echo '========================================' && echo '$SERVICE_NAME' && echo '========================================' && echo '' && func start"
    set custom title of front window to "$SERVICE_NAME"
end tell
EOF
    elif command -v gnome-terminal &> /dev/null; then
        # Linux with GNOME Terminal
        gnome-terminal --title="$SERVICE_NAME" -- bash -c "cd '$FULL_PATH' && echo '==========================================' && echo '$SERVICE_NAME' && echo '==========================================' && echo '' && func start; exec bash"
    elif command -v xterm &> /dev/null; then
        # Fallback to xterm
        xterm -T "$SERVICE_NAME" -e "cd '$FULL_PATH' && echo '==========================================' && echo '$SERVICE_NAME' && echo '==========================================' && echo '' && func start; bash" &
    elif command -v konsole &> /dev/null; then
        # KDE Konsole
        konsole --new-tab -e bash -c "cd '$FULL_PATH' && echo '==========================================' && echo '$SERVICE_NAME' && echo '==========================================' && echo '' && func start; exec bash" &
    else
        echo "WARNING: No supported terminal emulator found for $SERVICE_NAME"
        echo "Please start manually: cd $FULL_PATH && func start"
    fi

    # Small delay to stagger the startups
    sleep 2
}

# Start each service in a new terminal window
start_service "ORDER SERVICE" "OrderService" "green"
start_service "NOTIFICATION SERVICE" "NotificationService" "cyan"
start_service "SHIPMENT SERVICE" "ShipmentService" "yellow"
start_service "INVENTORY SERVICE" "InventoryService" "magenta"

echo ""
echo "=========================================="
echo "All services are starting!"
echo "=========================================="
echo ""
echo "Service URLs (once started):"
echo "  - Order Service:        http://localhost:7071/api/orders"
echo "  - Notification Service: Listening to Service Bus"
echo "  - Shipment Service:     Listening to Service Bus"
echo "  - Inventory Service:    Listening to Service Bus"
echo ""
echo "To test, send a POST request to Order Service:"
echo '  curl -X POST http://localhost:7071/api/orders \'
echo '    -H "Content-Type: application/json" \'
echo '    -d '"'"'{'
echo '      "CustomerName": "John Doe",'
echo '      "Product": "Laptop",'
echo '      "Quantity": 2,'
echo '      "TotalAmount": 2999.99'
echo '    }'"'"
echo ""
echo "Press Ctrl+C in each terminal to stop the services"
echo ""
