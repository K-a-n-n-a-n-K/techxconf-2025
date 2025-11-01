# Quick Start Guide

## Prerequisites

1. Install [AWS SAM CLI](https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/install-sam-cli.html)
2. Install [Node.js 18+](https://nodejs.org/)
3. Install [Docker](https://www.docker.com/get-started) (required for SAM Local)

## Installation

```bash
# Navigate to each service and install dependencies
cd order-service && npm install
cd ../notification-service && npm install
cd ../shipment-service && npm install
cd ../inventory-service && npm install
cd ..
```

## Running Services Locally

### Windows

#### Option 1: Start all services in separate windows (Recommended)
```bash
start-services-local.bat
```
This will open 4 separate command windows:
- Order Service API (Port 3000)
- Notification Service Monitor
- Shipment Service Monitor
- Inventory Service Monitor

#### Option 2: Start just the API
```bash
start-services.bat
```

### Mac/Linux

#### Make scripts executable (first time only)
```bash
chmod +x start-services.sh test-order-service.sh test-all-lambdas.sh
```

#### Start all services in separate terminals
```bash
./start-services.sh
```

## Testing

### Test Order Service API

**Windows:**
```bash
test-order-service.bat
```

**Mac/Linux:**
```bash
./test-order-service.sh
```

**Manual (any OS):**
```bash
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-123","items":[{"productId":"PROD-1","productName":"Laptop","quantity":1,"price":999.99}],"totalAmount":999.99}'
```

### Test All Lambda Functions

**Windows:**
```bash
test-all-lambdas.bat
```

**Mac/Linux:**
```bash
./test-all-lambdas.sh
```

### Test Individual Lambda Functions

```bash
# Test Order Service
sam local invoke OrderServiceFunction -e test-events/order-event.json

# Test Notification Service
sam local invoke NotificationServiceFunction -e test-events/sqs-notification-event.json

# Test Shipment Service
sam local invoke ShipmentServiceFunction -e test-events/sqs-shipment-event.json

# Test Inventory Service
sam local invoke InventoryServiceFunction -e test-events/sqs-inventory-event.json
```

## Viewing Logs

### Local Development
When using the startup scripts (`start-services-local.bat` or `start-services.sh`), each service runs in its own window showing real-time logs.

### After Deployment to AWS
```bash
# View Order Service logs
sam logs -n OrderServiceFunction --tail

# View Notification Service logs
sam logs -n NotificationServiceFunction --tail

# View Shipment Service logs
sam logs -n ShipmentServiceFunction --tail

# View Inventory Service logs
sam logs -n InventoryServiceFunction --tail
```

## What You'll See in the Logs

### Order Service
- Received HTTP events
- Generated order details with order ID
- SNS publishing confirmation
- Success/error responses

### Notification Service
- SQS records received
- Order details parsed from SNS message
- Mock email notifications with full content
- Mock SMS notifications
- Processing confirmation

### Shipment Service
- SQS records received
- Shipment creation with tracking numbers
- Carrier selection (FedEx, UPS, DHL, USPS)
- Shipping label generation
- Carrier notification
- Estimated delivery dates

### Inventory Service
- SQS records received
- Inventory availability checks
- Stock reservations with reservation IDs
- Stock level updates
- Current inventory reports

## Files Structure

```
aws/
├── start-services.bat              # Windows: Start API only
├── start-services-local.bat        # Windows: Start all services in separate windows
├── start-services.sh               # Unix/Mac: Start all services
├── test-order-service.bat          # Windows: Test order API
├── test-order-service.sh           # Unix/Mac: Test order API
├── test-all-lambdas.bat           # Windows: Test all Lambda functions
├── test-all-lambdas.sh            # Unix/Mac: Test all Lambda functions
├── test-events/                    # Sample test event files
│   ├── order-event.json           # Order Service test event
│   ├── sqs-notification-event.json # Notification Service test event
│   ├── sqs-shipment-event.json    # Shipment Service test event
│   └── sqs-inventory-event.json   # Inventory Service test event
├── order-service/
│   ├── index.js
│   └── package.json
├── notification-service/
│   ├── index.js
│   └── package.json
├── shipment-service/
│   ├── index.js
│   └── package.json
├── inventory-service/
│   ├── index.js
│   └── package.json
├── template.yaml                   # AWS SAM template
└── README.md                       # Full documentation
```

## Common Issues

### Port Already in Use
If port 3000 is already in use:
```bash
# Find and kill the process using port 3000
# Windows:
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Mac/Linux:
lsof -ti:3000 | xargs kill -9
```

### Docker Not Running
SAM Local requires Docker. Make sure Docker Desktop is running.

### Permission Denied (Mac/Linux)
If you get permission denied errors:
```bash
chmod +x *.sh
```

## Next Steps

1. Start the services using the startup script
2. Test the Order API using the test script
3. Monitor logs in each service window
4. Deploy to AWS using `sam deploy --guided`
5. Monitor production logs using `sam logs`

For full documentation, see [README.md](README.md)
