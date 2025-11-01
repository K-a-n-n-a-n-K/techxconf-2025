# Local Development Guide (No AWS/SAM Required)

This guide shows you how to run all microservices locally using only Node.js - **no AWS CLI, SAM CLI, or Docker required!**

## Quick Start

### 1. Install Dependencies

```bash
# Install dependencies for all services
cd order-service && npm install && cd ..
# Note: Other services don't need npm packages for local testing
```

### 2. Start All Services

#### Windows
```bash
start.bat
```

#### Mac/Linux
```bash
./start.sh
```

**What happens:**
1. **Infrastructure Prompt**: You'll be asked if you want to setup LocalStack
   - Choose **Y** for AWS simulation (requires Docker)
   - Choose **N** for pure mock mode (no AWS, works offline)

2. **If you chose Y (LocalStack)**:
   - Checks if Docker is running
   - Starts LocalStack container (if needed)
   - Creates SNS topic and SQS queues
   - Updates all `.env` files automatically

3. **Services Start**: Opens **4 separate windows**, one for each service:
   - **Order Service** - HTTP API on port 3000
   - **Notification Service** - Waiting for messages
   - **Shipment Service** - Waiting for messages
   - **Inventory Service** - Waiting for messages

### 3. Test the Order Service

```bash
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-123","items":[{\"productId\":\"PROD-1\",\"productName\":\"Laptop\",\"quantity\":1,\"price\":999.99}],\"totalAmount\":999.99}'
```

Or use the test script:
- Windows: `test-order-service.bat`
- Mac/Linux: `./test-order-service.sh`

## What You'll See

### Order Service Logs
```
==================================================
ORDER SERVICE - Starting...
==================================================

✓ Order Service API running on http://localhost:3000

[2025-10-31T20:49:30.020Z] POST /orders

Received request body: {"customerId":"CUST-123",...}

Generated order: {
  "orderId": "ORD-1761943770023-132",
  "customerId": "CUST-123",
  "items": [...],
  "totalAmount": 999.99,
  ...
}

📝 LOCAL MODE: Simulating SNS publish (no actual AWS call)
📤 Would publish to SNS: arn:aws:sns:us-east-1:123456789012:OrderTopic
📦 Message: {...}

Response status: 200
```

### Consumer Service Logs
Each consumer service (Notification, Shipment, Inventory) will:
1. Start and show service information
2. Wait for incoming orders
3. Process orders when received
4. Display full processing logs

## How It Works

### Two Operating Modes

**1. Mock Mode (Default - No LocalStack)**
- ✅ No AWS credentials needed
- ✅ No actual AWS service calls
- ✅ Mock SNS publishing (logs what would be sent)
- ✅ Full console logging for debugging
- ✅ Works completely offline
- Perfect for quick development and testing

**2. LocalStack Mode (With LocalStack Setup)**
- ✅ Full AWS simulation locally
- ✅ Real SNS and SQS (simulated)
- ✅ Auto-created infrastructure
- ✅ Auto-updated `.env` files
- ✅ More realistic testing
- Requires Docker

### Order Service
- Runs as HTTP server on port 3000
- Accepts POST requests to `/orders`
- Generates mock orders with IDs
- In Mock Mode: Logs what would be sent to SNS
- In LocalStack Mode: Actually publishes to LocalStack SNS
- Returns success response

### Consumer Services
- Wait for incoming messages
- Process SQS messages (in LocalStack mode) or test events
- Show full processing logs
- Demonstrate end-to-end flow

## File Structure

```
aws/
├── start.bat / start.sh                  # Main launchers
│
├── scripts/
│   ├── windows/
│   │   ├── start-all-services.bat        # Start with LocalStack prompt
│   │   ├── setup-infrastructure.bat      # Auto-setup LocalStack
│   │   ├── create-order.bat              # Interactive order creation
│   │   └── test-order-service.bat        # Quick test
│   │
│   └── unix/
│       ├── start-all-services.sh         # Start with LocalStack prompt
│       ├── setup-infrastructure.sh       # Auto-setup LocalStack
│       ├── create-order.sh               # Interactive order creation
│       └── test-order-service.sh         # Quick test
│
├── order-service/
│   ├── index.js                          # Lambda handler with LOCAL_MODE
│   ├── server.js                         # HTTP server wrapper
│   ├── .env                              # Configuration
│   └── package.json
│
├── notification-service/
│   ├── index.js                          # Lambda handler
│   ├── test-runner.js                    # Service runner
│   ├── .env                              # Configuration
│   └── package.json
│
├── shipment-service/
│   ├── index.js                          # Lambda handler
│   ├── test-runner.js                    # Service runner
│   ├── .env                              # Configuration
│   └── package.json
│
└── inventory-service/
    ├── index.js                          # Lambda handler
    ├── test-runner.js                    # Service runner
    ├── .env                              # Configuration
    └── package.json
```

## Troubleshooting

### Port 3000 Already in Use
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Mac/Linux
lsof -ti:3000 | xargs kill -9
```

### Module Not Found Error
```bash
cd order-service
npm install
```

### Scripts Won't Run (Mac/Linux)
```bash
chmod +x *.sh
```

## Features

✅ **No AWS Setup Required** - Works without AWS credentials (mock mode)
✅ **Auto Infrastructure Setup** - One-click LocalStack configuration
✅ **Comprehensive Logging** - Every action is logged
✅ **Mock Data** - All services use mock data
✅ **Separate Windows** - Each service in its own window
✅ **Dual Mode** - Mock mode or LocalStack simulation
✅ **Offline Development** - No internet required (mock mode)
✅ **Fast Startup** - Services start in seconds

## Next Steps

Once you're ready to deploy to AWS:
1. Install [AWS SAM CLI](https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/install-sam-cli.html)
2. Configure AWS credentials
3. Run `sam build && sam deploy --guided`
4. See [README.md](README.md) for full deployment instructions

## Differences Between Modes

| Feature | Mock Mode | LocalStack Mode | AWS Deployment |
|---------|-----------|-----------------|----------------|
| **SNS** | Simulated (logged) | LocalStack SNS | Real AWS SNS |
| **SQS** | Test files | LocalStack SQS | Real AWS SQS |
| **Setup** | None | Docker + auto-config | AWS account |
| **Credentials** | Not required | test/test (auto) | AWS credentials |
| **API Gateway** | Node HTTP server | Node HTTP server | AWS API Gateway |
| **Triggers** | Manual | Real (LocalStack) | Real (AWS) |
| **Logs** | Console output | Console output | CloudWatch Logs |
| **Internet** | Not required | Not required | Required |

## Summary

The **start-all-services** scripts provide the easiest way to run all microservices locally for development and testing:
- **Mock Mode**: No setup needed, works offline
- **LocalStack Mode**: Auto-configured AWS simulation with one click
- **Both modes**: Full logging, separate windows, easy testing
