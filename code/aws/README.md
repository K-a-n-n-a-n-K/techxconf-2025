# AWS Microservices - Order Processing System

A complete microservices architecture for order processing using AWS Lambda, SNS, and SQS with full local development support.

## 🚀 Quick Start

### Start All Services

**Windows:**
```bash
start.bat
```

**Mac/Linux:**
```bash
chmod +x start.sh
./start.sh
```

This opens 4 separate windows with full logging for each service.

### Test the API

```bash
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-123","items":[{"productId":"PROD-1","productName":"Laptop","quantity":1,"price":999.99}],"totalAmount":999.99}'
```

## 📋 Overview

This project implements an event-driven microservices architecture with:

- **Order Service** - REST API for creating orders
- **Notification Service** - Sends email/SMS notifications
- **Shipment Service** - Manages shipping and tracking
- **Inventory Service** - Handles stock management

### Architecture

```
POST /orders → Order Service (Lambda + API Gateway)
                      ↓
                  SNS Topic
                      ↓
      ┌───────────────┼───────────────┐
      ↓               ↓               ↓
Notification Q    Shipment Q    Inventory Q
      ↓               ↓               ↓
Notification    Shipment      Inventory
  Service        Service        Service
```

## 🎯 Key Features

✅ **No AWS Required** - Run locally with mock mode
✅ **Auto Infrastructure Setup** - One-click LocalStack configuration
✅ **LocalStack Ready** - Full AWS simulation support
✅ **Complete Logging** - Comprehensive console logs
✅ **Separate Windows** - Each service in own window
✅ **.env Configuration** - Easy environment setup
✅ **Mock Data** - No database needed
✅ **Platform Organized** - Scripts by OS type

## 📂 Project Structure

```
aws/
├── README.md                      # This file
├── start.bat / start.sh           # Main launchers
│
├── docs/                          # All documentation
│   ├── START-HERE.md              # Getting started guide
│   ├── LOCAL-DEVELOPMENT.md       # Local dev guide
│   ├── ENV-CONFIGURATION.md       # Environment setup
│   ├── SCRIPTS-ORGANIZATION.md    # Scripts guide
│   └── ...
│
├── scripts/                       # Platform-specific scripts
│   ├── windows/                   # Windows .bat files
│   └── unix/                      # Mac/Linux .sh files
│
├── order-service/                 # Order microservice
├── notification-service/          # Notification microservice
├── shipment-service/              # Shipment microservice
├── inventory-service/             # Inventory microservice
│
├── test-events/                   # Sample test events
└── template.yaml                  # AWS SAM template
```

## 📖 Documentation

| Document | Description |
|----------|-------------|
| **[START-HERE.md](docs/START-HERE.md)** | 👈 Begin here! Quick start guide |
| **[LOCAL-DEVELOPMENT.md](docs/LOCAL-DEVELOPMENT.md)** | Local development without AWS |
| **[ENV-CONFIGURATION.md](docs/ENV-CONFIGURATION.md)** | Environment variables reference |
| **[ENV-SETUP.md](docs/ENV-SETUP.md)** | .env files setup guide |
| **[SCRIPTS-ORGANIZATION.md](docs/SCRIPTS-ORGANIZATION.md)** | Scripts folder structure |
| **[FOLDER-STRUCTURE.md](docs/FOLDER-STRUCTURE.md)** | Complete folder layout |
| **[scripts/README.md](scripts/README.md)** | All scripts explained |

## 🔧 Services

### 1. Order Service
- **Port:** 3000
- **Endpoint:** `POST /orders`
- **Function:** Creates orders, publishes to SNS
- **Config:** [order-service/.env](order-service/.env)

### 2. Notification Service
- **Trigger:** SQS Queue (NotificationQueue)
- **Function:** Sends email/SMS notifications
- **Config:** [notification-service/.env](notification-service/.env)

### 3. Shipment Service
- **Trigger:** SQS Queue (ShipmentQueue)
- **Function:** Creates shipments, generates tracking
- **Config:** [shipment-service/.env](shipment-service/.env)

### 4. Inventory Service
- **Trigger:** SQS Queue (InventoryQueue)
- **Function:** Manages inventory, reserves stock
- **Config:** [inventory-service/.env](inventory-service/.env)

## 🎮 Usage

### Local Development (No AWS)

All services run in **mock mode** by default - no AWS setup needed!

```bash
# Start all services
start.bat          # Windows
./start.sh         # Mac/Linux

# Test Order Service
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"TEST","items":[{"productId":"PROD-1","quantity":1,"price":10}],"totalAmount":10}'
```

### With LocalStack (AWS Simulation)

**Automatic Setup (Recommended):**

The `start-all-services` script includes automated LocalStack setup:
- Checks if LocalStack/Docker is running
- Starts LocalStack if needed
- Creates SNS topic and SQS queues automatically
- Updates all `.env` files with correct ARNs/URLs

Just run the startup script and choose "Y" when prompted!

**Manual Setup:**

1. Run infrastructure setup:
```bash
# Windows
scripts\windows\setup-infrastructure.bat

# Mac/Linux
scripts/unix/setup-infrastructure.sh
```

2. Start services:
```bash
start.bat          # Windows
./start.sh         # Mac/Linux
```

### AWS Deployment

```bash
sam build
sam deploy --guided
```

See **[docs/QUICK-START.md](docs/QUICK-START.md)** for details.

## ⚙️ Configuration

All services use `.env` files for configuration:

```env
# order-service/.env
PORT=3000
LOCAL_MODE=true
USE_LOCALSTACK=true
LOCALSTACK_ENDPOINT=http://localhost:4566
```

See **[docs/ENV-CONFIGURATION.md](docs/ENV-CONFIGURATION.md)** for complete reference.

## 🧪 Testing

### Quick Test
```bash
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"TEST","items":[{"productId":"PROD-1","quantity":1,"price":10}],"totalAmount":10}'
```

### Test All Lambdas (with SAM)
```bash
# Windows
scripts\windows\test-all-lambdas.bat

# Mac/Linux
scripts/unix/test-all-lambdas.sh
```

## 📊 Logs

Each service provides detailed console logging:

**Order Service:**
- HTTP request details
- Generated order data
- SNS publish simulation
- Response status

**Consumer Services:**
- SQS message processing
- Business logic execution
- Mock operations
- Success/error status

## 🛠️ Requirements

### Local Development
- Node.js 18+ ✅
- curl (for testing)

### With LocalStack
- Docker
- LocalStack image

### AWS Deployment
- AWS CLI
- AWS SAM CLI
- AWS Account with credentials

## 🔄 Development Modes

| Mode | Local | LocalStack | AWS |
|------|-------|------------|-----|
| **Setup** | None | Docker | AWS Account |
| **AWS Calls** | Mocked | Simulated | Real |
| **Credentials** | Not needed | test/test | Required |
| **Best For** | Development | Testing | Production |

## 📦 Installation

```bash
# Install dependencies for all services
cd order-service && npm install
cd ../notification-service && npm install
cd ../shipment-service && npm install
cd ../inventory-service && npm install
```

## 🚦 Getting Started

1. **Read** [docs/START-HERE.md](docs/START-HERE.md)
2. **Run** `start.bat` or `./start.sh`
3. **Test** with `test.bat` or `./test.sh`
4. **Configure** `.env` files as needed
5. **Deploy** to AWS when ready

## 🤝 Contributing

This is a sample microservices project for learning and demonstration.

## 📄 License

MIT

## 🆘 Support

- **Local Development Issues:** See [docs/LOCAL-DEVELOPMENT.md](docs/LOCAL-DEVELOPMENT.md)
- **Configuration Help:** See [docs/ENV-CONFIGURATION.md](docs/ENV-CONFIGURATION.md)
- **Scripts Not Working:** See [scripts/README.md](scripts/README.md)
- **AWS Deployment:** See [docs/QUICK-START.md](docs/QUICK-START.md)

---

**Ready to start?** Run `start.bat` (Windows) or `./start.sh` (Mac/Linux)! 🎉
