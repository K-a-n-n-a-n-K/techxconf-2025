#!/bin/bash
# LocalStack Infrastructure Setup Script
# This script checks if LocalStack is running, starts it if needed, and creates AWS resources

echo ""
echo "========================================"
echo " LocalStack Infrastructure Setup"
echo "========================================"
echo ""

# Get the AWS root directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
AWS_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$AWS_DIR"

# Check if Docker is running
echo "[1/5] Checking Docker..."
if ! docker ps &> /dev/null; then
    echo "❌ ERROR: Docker is not running!"
    echo "Please start Docker and try again."
    exit 1
fi
echo "✓ Docker is running"

echo ""
echo "[2/5] Checking LocalStack..."

# Check if LocalStack container exists
if ! docker ps -a --filter "name=localstack" --format "{{.Names}}" | grep -q "localstack"; then
    echo "LocalStack container not found. Creating..."
    docker run -d \
        --name localstack \
        -p 4566:4566 \
        -e SERVICES=sns,sqs \
        -e DEBUG=1 \
        localstack/localstack

    echo "Waiting for LocalStack to start..."
    sleep 10
else
    # Check if LocalStack is running
    if ! docker ps --filter "name=localstack" --format "{{.Names}}" | grep -q "localstack"; then
        echo "LocalStack container exists but not running. Starting..."
        docker start localstack
        sleep 5
    else
        echo "✓ LocalStack is already running"
    fi
fi

echo ""
echo "[3/5] Waiting for LocalStack to be ready..."
while ! curl -s http://localhost:4566/_localstack/health &> /dev/null; do
    echo "Waiting..."
    sleep 2
done
echo "✓ LocalStack is ready"

echo ""
echo "[4/5] Creating AWS Resources..."

# Set AWS endpoint
export AWS_ENDPOINT=http://localhost:4566
export AWS_REGION=us-east-1

echo ""
echo "Creating SNS Topic..."
SNS_TOPIC_ARN=$(aws --endpoint-url=$AWS_ENDPOINT sns create-topic \
    --name OrderTopic \
    --region $AWS_REGION \
    --query "TopicArn" \
    --output text 2>/dev/null)

if [ -z "$SNS_TOPIC_ARN" ]; then
    echo "⚠️  Topic might already exist, getting ARN..."
    SNS_TOPIC_ARN=$(aws --endpoint-url=$AWS_ENDPOINT sns list-topics \
        --region $AWS_REGION \
        --query "Topics[?contains(TopicArn, 'OrderTopic')].TopicArn" \
        --output text 2>/dev/null)
fi
echo "✓ SNS Topic: $SNS_TOPIC_ARN"

echo ""
echo "Creating SQS Queues..."

# Create Notification Queue
NOTIFICATION_QUEUE_URL=$(aws --endpoint-url=$AWS_ENDPOINT sqs create-queue \
    --queue-name NotificationQueue \
    --region $AWS_REGION \
    --query "QueueUrl" \
    --output text 2>/dev/null)

if [ -z "$NOTIFICATION_QUEUE_URL" ]; then
    NOTIFICATION_QUEUE_URL=$(aws --endpoint-url=$AWS_ENDPOINT sqs get-queue-url \
        --queue-name NotificationQueue \
        --region $AWS_REGION \
        --query "QueueUrl" \
        --output text 2>/dev/null)
fi

NOTIFICATION_QUEUE_ARN=$(aws --endpoint-url=$AWS_ENDPOINT sqs get-queue-attributes \
    --queue-url "$NOTIFICATION_QUEUE_URL" \
    --attribute-names QueueArn \
    --region $AWS_REGION \
    --query "Attributes.QueueArn" \
    --output text 2>/dev/null)
echo "✓ Notification Queue: $NOTIFICATION_QUEUE_URL"

# Create Shipment Queue
SHIPMENT_QUEUE_URL=$(aws --endpoint-url=$AWS_ENDPOINT sqs create-queue \
    --queue-name ShipmentQueue \
    --region $AWS_REGION \
    --query "QueueUrl" \
    --output text 2>/dev/null)

if [ -z "$SHIPMENT_QUEUE_URL" ]; then
    SHIPMENT_QUEUE_URL=$(aws --endpoint-url=$AWS_ENDPOINT sqs get-queue-url \
        --queue-name ShipmentQueue \
        --region $AWS_REGION \
        --query "QueueUrl" \
        --output text 2>/dev/null)
fi

SHIPMENT_QUEUE_ARN=$(aws --endpoint-url=$AWS_ENDPOINT sqs get-queue-attributes \
    --queue-url "$SHIPMENT_QUEUE_URL" \
    --attribute-names QueueArn \
    --region $AWS_REGION \
    --query "Attributes.QueueArn" \
    --output text 2>/dev/null)
echo "✓ Shipment Queue: $SHIPMENT_QUEUE_URL"

# Create Inventory Queue
INVENTORY_QUEUE_URL=$(aws --endpoint-url=$AWS_ENDPOINT sqs create-queue \
    --queue-name InventoryQueue \
    --region $AWS_REGION \
    --query "QueueUrl" \
    --output text 2>/dev/null)

if [ -z "$INVENTORY_QUEUE_URL" ]; then
    INVENTORY_QUEUE_URL=$(aws --endpoint-url=$AWS_ENDPOINT sqs get-queue-url \
        --queue-name InventoryQueue \
        --region $AWS_REGION \
        --query "QueueUrl" \
        --output text 2>/dev/null)
fi

INVENTORY_QUEUE_ARN=$(aws --endpoint-url=$AWS_ENDPOINT sqs get-queue-attributes \
    --queue-url "$INVENTORY_QUEUE_URL" \
    --attribute-names QueueArn \
    --region $AWS_REGION \
    --query "Attributes.QueueArn" \
    --output text 2>/dev/null)
echo "✓ Inventory Queue: $INVENTORY_QUEUE_URL"

echo ""
echo "Subscribing Queues to SNS Topic..."

# Subscribe queues to SNS topic
aws --endpoint-url=$AWS_ENDPOINT sns subscribe \
    --topic-arn "$SNS_TOPIC_ARN" \
    --protocol sqs \
    --notification-endpoint "$NOTIFICATION_QUEUE_ARN" \
    --region $AWS_REGION &> /dev/null
echo "✓ Notification Queue subscribed"

aws --endpoint-url=$AWS_ENDPOINT sns subscribe \
    --topic-arn "$SNS_TOPIC_ARN" \
    --protocol sqs \
    --notification-endpoint "$SHIPMENT_QUEUE_ARN" \
    --region $AWS_REGION &> /dev/null
echo "✓ Shipment Queue subscribed"

aws --endpoint-url=$AWS_ENDPOINT sns subscribe \
    --topic-arn "$SNS_TOPIC_ARN" \
    --protocol sqs \
    --notification-endpoint "$INVENTORY_QUEUE_ARN" \
    --region $AWS_REGION &> /dev/null
echo "✓ Inventory Queue subscribed"

echo ""
echo "[5/5] Updating .env files..."

# Update Order Service .env
sed -i.bak "s|SNS_TOPIC_ARN=.*|SNS_TOPIC_ARN=$SNS_TOPIC_ARN|" "$AWS_DIR/order-service/.env"
echo "✓ Updated order-service/.env"

# Update Notification Service .env
sed -i.bak "s|NOTIFICATION_QUEUE_URL=.*|NOTIFICATION_QUEUE_URL=$NOTIFICATION_QUEUE_URL|" "$AWS_DIR/notification-service/.env"
echo "✓ Updated notification-service/.env"

# Update Shipment Service .env
sed -i.bak "s|SHIPMENT_QUEUE_URL=.*|SHIPMENT_QUEUE_URL=$SHIPMENT_QUEUE_URL|" "$AWS_DIR/shipment-service/.env"
echo "✓ Updated shipment-service/.env"

# Update Inventory Service .env
sed -i.bak "s|INVENTORY_QUEUE_URL=.*|INVENTORY_QUEUE_URL=$INVENTORY_QUEUE_URL|" "$AWS_DIR/inventory-service/.env"
echo "✓ Updated inventory-service/.env"

echo ""
echo "========================================"
echo "✓ Infrastructure Setup Complete!"
echo "========================================"
echo ""
echo "LocalStack Resources:"
echo "  SNS Topic: $SNS_TOPIC_ARN"
echo "  Notification Queue: $NOTIFICATION_QUEUE_URL"
echo "  Shipment Queue: $SHIPMENT_QUEUE_URL"
echo "  Inventory Queue: $INVENTORY_QUEUE_URL"
echo ""
echo ".env files have been updated with the correct ARNs/URLs."
echo ""

exit 0
