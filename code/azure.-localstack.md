### Azure LocalStack

Azure LocalStack is a fully functional local cloud stack that allows you to develop and test your Azure applications locally without connecting to a real Azure cloud environment. It simulates a variety of Azure services, enabling developers to build and test their applications in a local environment.

reference: https://azure.localstack.cloud/introduction/

wsl >

docker pull localstack/localstack-azure-alpha

https://app.localstack.cloud/sign-in

export LOCALSTACK_AUTH_TOKEN=ls-vAQoYaXu-9828-tEmI-Higi-9562dUHAae67
IMAGE_NAME=localstack/localstack-azure-alpha localstack start

### Common LocalStack Commands

#### Connect to LocalStack Instance
```bash
# Check LocalStack status
localstack status

# Or using AWS CLI to verify connection
aws --endpoint-url=http://localhost:4566 s3 ls
```

#### Create an S3 Bucket
```bash
# Create a new S3 bucket
aws --endpoint-url=http://localhost:4566 s3 mb s3://my-test-bucket

# List all buckets
aws --endpoint-url=http://localhost:4566 s3 ls

# Upload a file to the bucket
aws --endpoint-url=http://localhost:4566 s3 cp myfile.txt s3://my-test-bucket/
```

#### Create SNS Topic and SQS Queue with Subscription
```bash
# Create an SNS topic
aws --endpoint-url=http://localhost:4566 sns create-topic --name my-test-topic

# Create an SQS queue
aws --endpoint-url=http://localhost:4566 sqs create-queue --queue-name my-test-queue

# Get the queue URL
aws --endpoint-url=http://localhost:4566 sqs get-queue-url --queue-name my-test-queue

# Get the queue ARN
aws --endpoint-url=http://localhost:4566 sqs get-queue-attributes \
  --queue-url http://localhost:4566/000000000000/my-test-queue \
  --attribute-names QueueArn

# Subscribe the SQS queue to the SNS topic
aws --endpoint-url=http://localhost:4566 sns subscribe \
  --topic-arn arn:aws:sns:us-east-1:000000000000:my-test-topic \
  --protocol sqs \
  --notification-endpoint arn:aws:sqs:us-east-1:000000000000:my-test-queue
```

#### Send Messages to the Queue
```bash
# Send a message directly to SQS
aws --endpoint-url=http://localhost:4566 sqs send-message \
  --queue-url http://localhost:4566/000000000000/my-test-queue \
  --message-body "Hello from LocalStack!"

# Publish a message to SNS topic (will be delivered to subscribed SQS queue)
aws --endpoint-url=http://localhost:4566 sns publish \
  --topic-arn arn:aws:sns:us-east-1:000000000000:my-test-topic \
  --message "Hello from SNS topic!"
```

#### Read Messages from the Queue
```bash
# Receive messages from the queue
aws --endpoint-url=http://localhost:4566 sqs receive-message \
  --queue-url http://localhost:4566/000000000000/my-test-queue

# Receive messages with all attributes
aws --endpoint-url=http://localhost:4566 sqs receive-message \
  --queue-url http://localhost:4566/000000000000/my-test-queue \
  --attribute-names All \
  --message-attribute-names All

# Delete a message after processing (use receipt handle from receive-message output)
aws --endpoint-url=http://localhost:4566 sqs delete-message \
  --queue-url http://localhost:4566/000000000000/my-test-queue \
  --receipt-handle "RECEIPT_HANDLE_FROM_RECEIVE"
```

#### Tips
- Default region for LocalStack is `us-east-1`
- Default account ID is `000000000000`
- You can set environment variables to avoid repeating the endpoint URL:
  ```bash
  export AWS_ENDPOINT_URL=http://localhost:4566
  aws s3 ls  # Will automatically use LocalStack
  ```
