# Scripts Reference Guide

This document provides a complete reference for all startup and testing scripts.

## Startup Scripts

### Windows

#### start-services-local.bat
**Purpose**: Starts all services in separate CMD windows with colored output

**What it does**:
- Opens 4 separate command windows (one for each service)
- Each window has different colors for easy identification
- Shows real-time logs for each service
- Order Service runs on port 3000
- Other services show monitoring prompts with test commands

**Usage**:
```bash
start-services-local.bat
```

**Windows Opened**:
1. Order Service API (Green text) - Port 3000
2. Notification Service Monitor (Cyan text)
3. Shipment Service Monitor (Red text)
4. Inventory Service Monitor (Yellow text)

#### start-services.bat
**Purpose**: Simple script to start just the Order Service API

**What it does**:
- Starts only the Order Service API using SAM Local
- Runs on port 3000
- Opens separate windows for monitoring other services (manual invocation required)

**Usage**:
```bash
start-services.bat
```

### Mac/Linux

#### start-services.sh
**Purpose**: Starts all services in separate terminal windows

**What it does**:
- Detects OS (macOS or Linux)
- Opens separate terminal windows for each service
- Uses appropriate terminal emulator (Terminal for macOS, gnome-terminal/xterm/konsole for Linux)
- Each terminal shows service-specific instructions

**Usage**:
```bash
chmod +x start-services.sh  # First time only
./start-services.sh
```

#### setup-scripts.sh
**Purpose**: Makes all shell scripts executable

**Usage**:
```bash
bash setup-scripts.sh  # or chmod +x setup-scripts.sh && ./setup-scripts.sh
```

## Testing Scripts

### Windows

#### test-order-service.bat
**Purpose**: Quick test of the Order Service API

**What it does**:
- Sends a POST request to http://localhost:3000/orders
- Uses curl with sample order data
- Displays response

**Usage**:
```bash
test-order-service.bat
```

**Sample Request**:
```json
{
  "customerId": "CUST-123",
  "items": [{
    "productId": "PROD-1",
    "productName": "Laptop",
    "quantity": 1,
    "price": 999.99
  }],
  "totalAmount": 999.99
}
```

#### test-all-lambdas.bat
**Purpose**: Tests all Lambda functions sequentially with mock events

**What it does**:
- Invokes OrderServiceFunction with order-event.json
- Invokes NotificationServiceFunction with sqs-notification-event.json
- Invokes ShipmentServiceFunction with sqs-shipment-event.json
- Invokes InventoryServiceFunction with sqs-inventory-event.json
- Shows output from each test

**Usage**:
```bash
test-all-lambdas.bat
```

### Mac/Linux

#### test-order-service.sh
**Purpose**: Quick test of the Order Service API (Unix version)

**Usage**:
```bash
chmod +x test-order-service.sh  # First time only
./test-order-service.sh
```

#### test-all-lambdas.sh
**Purpose**: Tests all Lambda functions sequentially (Unix version)

**Usage**:
```bash
chmod +x test-all-lambdas.sh  # First time only
./test-all-lambdas.sh
```

## Test Event Files

Located in `test-events/` directory:

### order-event.json
- HTTP POST event for Order Service
- Simulates API Gateway request
- Contains sample order with customer and item data

### sqs-notification-event.json
- SQS event for Notification Service
- Contains SNS message wrapped in SQS format
- Sample order: Laptop purchase from San Francisco

### sqs-shipment-event.json
- SQS event for Shipment Service
- Contains SNS message with order details
- Sample order: Mouse and Keyboard from New York

### sqs-inventory-event.json
- SQS event for Inventory Service
- Contains SNS message with order details
- Sample order: Multiple laptops and monitors from Seattle

## Script Flow Diagrams

### Local Development Flow (Windows)

```
User runs: start-services-local.bat
    ↓
Opens 4 CMD windows:
    ↓
┌─────────────────────────────────────────┐
│ Window 1: Order Service API             │
│ Runs: sam local start-api --port 3000  │
│ Status: Listening for HTTP requests     │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ Window 2: Notification Service          │
│ Status: Ready for test invocations      │
│ Command: sam local invoke...            │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ Window 3: Shipment Service              │
│ Status: Ready for test invocations      │
│ Command: sam local invoke...            │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ Window 4: Inventory Service             │
│ Status: Ready for test invocations      │
│ Command: sam local invoke...            │
└─────────────────────────────────────────┘
```

### Testing Flow

```
User runs: test-all-lambdas.bat/sh
    ↓
[1/4] Test Order Service
    ↓ (Invoke with order-event.json)
    ↓ Shows: Generated order + SNS publish logs
    ↓
[2/4] Test Notification Service
    ↓ (Invoke with sqs-notification-event.json)
    ↓ Shows: Email + SMS mock logs
    ↓
[3/4] Test Shipment Service
    ↓ (Invoke with sqs-shipment-event.json)
    ↓ Shows: Shipment + tracking + carrier logs
    ↓
[4/4] Test Inventory Service
    ↓ (Invoke with sqs-inventory-event.json)
    ↓ Shows: Check + reserve + update logs
    ↓
Complete!
```

## Log Output Examples

### Order Service Logs
```
Received event: {...}
Generated order: {
  "orderId": "ORD-1234567890-123",
  "customerId": "CUST-123",
  ...
}
Order published to SNS: msg-123456
```

### Notification Service Logs
```
Notification Service - Received event: {...}
Processing record: test-msg-001
Processing order for notification: ORD-1234567890-123
Sending email notification for order: ORD-1234567890-123
Mock Email: {
  "to": "customer-CUST-123@example.com",
  "subject": "Order Confirmation - ORD-1234567890-123",
  ...
}
Sending SMS notification for order: ORD-1234567890-123
Mock SMS: {...}
Notifications sent successfully for order: ORD-1234567890-123
```

### Shipment Service Logs
```
Shipment Service - Received event: {...}
Processing record: test-msg-002
Processing order for shipment: ORD-1234567890-456
Creating shipment for order: ORD-1234567890-456
Shipment created: {
  "shipmentId": "SHIP-...",
  "trackingNumber": "TRK-...",
  "carrier": "FedEx",
  ...
}
Generating shipping label for shipment: SHIP-...
Notifying carrier for shipment: SHIP-...
Shipment processed successfully for order: ORD-1234567890-456
```

### Inventory Service Logs
```
Inventory Service - Received event: {...}
Processing record: test-msg-003
Processing order for inventory: ORD-1234567890-789
Checking inventory for items: [...]
Inventory check: [...]
Reserving inventory for items: [...]
Reservations: [{
  "reservationId": "RES-...",
  "status": "RESERVED",
  ...
}]
Updating stock levels for order: ORD-1234567890-789
Stock updates: [...]
Inventory report generated: {...}
Inventory processed successfully for order: ORD-1234567890-789
```

## Tips

### Running on Windows
- Use PowerShell or CMD
- Scripts use color coding (0A=Green, 0B=Cyan, 0C=Red, 0E=Yellow)
- Each service runs in its own window

### Running on Mac
- Scripts use AppleScript to open Terminal windows
- All windows appear in Terminal.app
- Each has a custom title

### Running on Linux
- Scripts detect and use available terminal emulators:
  - gnome-terminal (GNOME)
  - konsole (KDE)
  - xterm (fallback)

### Stopping Services
- Close each window individually
- Or press CTRL+C in each window
- Order Service API stops SAM Local

### Troubleshooting
1. If port 3000 is busy: Kill existing process
2. If Docker not running: Start Docker Desktop
3. If SAM not found: Install AWS SAM CLI
4. If scripts not executable (Unix): Run `bash setup-scripts.sh`

## Quick Commands Reference

```bash
# Windows - Start everything
start-services-local.bat

# Windows - Test everything
test-all-lambdas.bat

# Mac/Linux - Setup (first time)
bash setup-scripts.sh

# Mac/Linux - Start everything
./start-services.sh

# Mac/Linux - Test everything
./test-all-lambdas.sh

# Test single service (any OS)
sam local invoke ServiceName -e test-events/event-file.json

# Deploy to AWS (any OS)
sam build
sam deploy --guided

# View AWS logs (any OS)
sam logs -n FunctionName --tail
```

## Environment Requirements

- **Node.js**: 18.x or higher
- **AWS SAM CLI**: Latest version
- **Docker**: Required for SAM Local
- **curl**: For testing (usually pre-installed)
- **Windows**: CMD or PowerShell
- **Mac**: Terminal.app
- **Linux**: gnome-terminal, xterm, or konsole
