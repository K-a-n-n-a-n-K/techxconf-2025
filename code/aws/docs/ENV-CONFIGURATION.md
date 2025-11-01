# Environment Configuration Guide

All services use `.env` files for configuration. This guide explains how to set them up.

## Quick Setup

Each service has two environment files:
- `.env` - Your actual configuration (already created with defaults)
- `.env.example` - Template showing all available options

The services are **pre-configured** and ready to run with default settings.

## Configuration Modes

### Mode 1: Pure Mock (Default) ✅ EASIEST
**No AWS or LocalStack needed!**

```bash
# order-service/.env
LOCAL_MODE=true
USE_LOCALSTACK=false
```

- ✅ Works immediately
- ✅ No additional setup
- ✅ Perfect for development
- ✅ All AWS operations are mocked/logged

### Mode 2: LocalStack (AWS Simulation)
**Local AWS services using LocalStack**

```bash
# order-service/.env
LOCAL_MODE=false
USE_LOCALSTACK=true
LOCALSTACK_ENDPOINT=http://localhost:4566
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test
```

**Requirements:**
- LocalStack running on port 4566
- See [azure-localstack.md](../azure-localstack.md) for setup

### Mode 3: Real AWS
**Production deployment**

```bash
# order-service/.env
LOCAL_MODE=false
USE_LOCALSTACK=false
AWS_REGION=us-east-1
SNS_TOPIC_ARN=arn:aws:sns:us-east-1:YOUR_ACCOUNT_ID:OrderTopic
# Remove AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY
# Use AWS CLI credentials or IAM roles
```

## Service Configurations

### Order Service

**Location:** `order-service/.env`

```bash
# Server
PORT=3000
NODE_ENV=development

# AWS/LocalStack
AWS_REGION=us-east-1
SNS_TOPIC_ARN=arn:aws:sns:us-east-1:000000000000:OrderTopic

# LocalStack (optional)
USE_LOCALSTACK=true
LOCALSTACK_ENDPOINT=http://localhost:4566
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test

# Mode
LOCAL_MODE=true

# Logging
LOG_LEVEL=info
ENABLE_DEBUG_LOGS=true
```

###Notification Service

**Location:** `notification-service/.env`

```bash
# Service
SERVICE_NAME=notification-service
NODE_ENV=development

# AWS/LocalStack
AWS_REGION=us-east-1
NOTIFICATION_QUEUE_URL=https://sqs.us-east-1.amazonaws.com/000000000000/NotificationQueue

# Email/SMS (Mock)
EMAIL_FROM=noreply@example.com
EMAIL_PROVIDER=mock
SMS_PROVIDER=mock
SMS_FROM=+1234567890

# Logging
LOG_LEVEL=info
ENABLE_DEBUG_LOGS=true
```

### Shipment Service

**Location:** `shipment-service/.env`

```bash
# Service
SERVICE_NAME=shipment-service
NODE_ENV=development

# AWS/LocalStack
AWS_REGION=us-east-1
SHIPMENT_QUEUE_URL=https://sqs.us-east-1.amazonaws.com/000000000000/ShipmentQueue

# Shipping
DEFAULT_CARRIER=FedEx
AVAILABLE_CARRIERS=FedEx,UPS,DHL,USPS
MIN_DELIVERY_DAYS=3
MAX_DELIVERY_DAYS=7

# Mock
MOCK_LABEL_URL_BASE=https://mock-labels.example.com

# Logging
LOG_LEVEL=info
ENABLE_DEBUG_LOGS=true
```

### Inventory Service

**Location:** `inventory-service/.env`

```bash
# Service
SERVICE_NAME=inventory-service
NODE_ENV=development

# AWS/LocalStack
AWS_REGION=us-east-1
INVENTORY_QUEUE_URL=https://sqs.us-east-1.amazonaws.com/000000000000/InventoryQueue

# Inventory
LOW_STOCK_THRESHOLD=10
ENABLE_AUTO_REORDER=false
RESERVATION_TIMEOUT_MINUTES=30
DEFAULT_STOCK_MIN=50
DEFAULT_STOCK_MAX=200

# Logging
LOG_LEVEL=info
ENABLE_DEBUG_LOGS=true
```

## LocalStack Setup

If you want to use LocalStack (Mode 2):

### 1. Start LocalStack

```bash
# Using Docker
docker run -d \
  --name localstack \
  -p 4566:4566 \
  -e SERVICES=sns,sqs \
  localstack/localstack

# Or using docker-compose (see azure-localstack.md)
```

### 2. Create Resources

```bash
# Create SNS Topic
aws --endpoint-url=http://localhost:4566 sns create-topic --name OrderTopic

# Create SQS Queues
aws --endpoint-url=http://localhost:4566 sqs create-queue --queue-name NotificationQueue
aws --endpoint-url=http://localhost:4566 sqs create-queue --queue-name ShipmentQueue
aws --endpoint-url=http://localhost:4566 sqs create-queue --queue-name InventoryQueue

# Subscribe queues to SNS topic
aws --endpoint-url=http://localhost:4566 sns subscribe \
  --topic-arn arn:aws:sns:us-east-1:000000000000:OrderTopic \
  --protocol sqs \
  --notification-endpoint arn:aws:sqs:us-east-1:000000000000:NotificationQueue
```

### 3. Update .env Files

```bash
# order-service/.env
LOCAL_MODE=false
USE_LOCALSTACK=true
```

## Environment Variables Reference

### Common Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `NODE_ENV` | Environment mode | `development` | No |
| `AWS_REGION` | AWS region | `us-east-1` | Yes |
| `LOG_LEVEL` | Log level | `info` | No |
| `ENABLE_DEBUG_LOGS` | Debug logging | `true` | No |

### LocalStack Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `USE_LOCALSTACK` | Use LocalStack | `true` | No |
| `LOCALSTACK_ENDPOINT` | LocalStack URL | `http://localhost:4566` | If USE_LOCALSTACK=true |
| `AWS_ACCESS_KEY_ID` | AWS key | `test` | If USE_LOCALSTACK=true |
| `AWS_SECRET_ACCESS_KEY` | AWS secret | `test` | If USE_LOCALSTACK=true |

### Order Service Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `PORT` | HTTP port | `3000` | No |
| `SNS_TOPIC_ARN` | SNS topic ARN | See .env | Yes |
| `LOCAL_MODE` | Mock mode | `true` | No |

## Testing Configuration

After updating `.env` files, test with:

```bash
# Start services
start-all-services.bat   # Windows
./start-all-services.sh  # Mac/Linux

# Test Order Service
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"TEST","items":[{"productId":"PROD-1","quantity":1,"price":10}],"totalAmount":10}'
```

## Troubleshooting

### Services won't start
- Check `.env` files exist in each service folder
- Verify `dotenv` package is installed: `npm install`

### LocalStack connection errors
- Ensure LocalStack is running: `docker ps`
- Check endpoint URL: `http://localhost:4566`
- Verify `USE_LOCALSTACK=true` in .env

### AWS credential errors
- In LOCAL_MODE: Ignore, mocks are used
- With LocalStack: Use `test`/`test` credentials
- Real AWS: Use proper credentials

## Best Practices

✅ **DO:**
- Keep `.env` files out of git (already in `.gitignore`)
- Use `.env.example` as template
- Use `LOCAL_MODE=true` for development
- Use LocalStack for AWS testing
- Use real AWS only for production

❌ **DON'T:**
- Commit `.env` files to git
- Use production credentials in `.env`
- Hard-code configuration in source files

## File Structure

```
aws/
├── order-service/
│   ├── .env              # Your configuration
│   ├── .env.example      # Template
│   └── ...
├── notification-service/
│   ├── .env
│   ├── .env.example
│   └── ...
├── shipment-service/
│   ├── .env
│   ├── .env.example
│   └── ...
└── inventory-service/
    ├── .env
    ├── .env.example
    └── ...
```

## Summary

- **Default setup**: Pure mocks, works immediately
- **LocalStack**: Local AWS simulation, requires Docker
- **Production**: Real AWS, requires credentials

All services are pre-configured with defaults and ready to run! 🚀
