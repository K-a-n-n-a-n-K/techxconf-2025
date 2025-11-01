// Standalone test runner for Notification Service with SQS polling
require('dotenv').config();

const handler = require('./index').handler;
const { SQSClient, ReceiveMessageCommand, DeleteMessageCommand } = require('@aws-sdk/client-sqs');

console.log('='.repeat(50));
console.log('NOTIFICATION SERVICE - Starting');
console.log('='.repeat(50));

const QUEUE_URL = process.env.NOTIFICATION_QUEUE_URL;
const USE_LOCALSTACK = process.env.USE_LOCALSTACK === 'true';
const LOCALSTACK_ENDPOINT = process.env.LOCALSTACK_ENDPOINT || 'http://localhost:4566';

// Check if we should poll SQS
const shouldPollSQS = QUEUE_URL && (USE_LOCALSTACK || process.env.AWS_ACCESS_KEY_ID);

if (shouldPollSQS) {
    console.log('\n✅ SQS Polling Mode ENABLED');
    console.log(`   Queue URL: ${QUEUE_URL}`);

    // Configure SQS Client
    const sqsConfig = {
        region: process.env.AWS_REGION || 'us-east-1'
    };

    if (USE_LOCALSTACK) {
        sqsConfig.endpoint = LOCALSTACK_ENDPOINT;
        sqsConfig.credentials = {
            accessKeyId: process.env.AWS_ACCESS_KEY_ID || 'test',
            secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY || 'test'
        };
        console.log(`   Using LocalStack: ${LOCALSTACK_ENDPOINT}`);
    }

    const sqsClient = new SQSClient(sqsConfig);

    // Poll SQS for messages
    async function pollMessages() {
        try {
            const command = new ReceiveMessageCommand({
                QueueUrl: QUEUE_URL,
                MaxNumberOfMessages: 10,
                WaitTimeSeconds: 20, // Long polling
                MessageAttributeNames: ['All'],
                AttributeNames: ['All']
            });

            const response = await sqsClient.send(command);

            if (response.Messages && response.Messages.length > 0) {
                console.log(`\n📨 Received ${response.Messages.length} message(s)`);

                for (const message of response.Messages) {
                    // Process the message
                    const sqsEvent = {
                        Records: [{
                            messageId: message.MessageId,
                            receiptHandle: message.ReceiptHandle,
                            body: message.Body,
                            attributes: message.Attributes || {},
                            messageAttributes: message.MessageAttributes || {},
                            eventSource: 'aws:sqs',
                            eventSourceARN: `arn:aws:sqs:${sqsConfig.region}:000000000000:NotificationQueue`,
                            awsRegion: sqsConfig.region
                        }]
                    };

                    try {
                        await handler(sqsEvent);

                        // Delete message from queue
                        const deleteCommand = new DeleteMessageCommand({
                            QueueUrl: QUEUE_URL,
                            ReceiptHandle: message.ReceiptHandle
                        });
                        await sqsClient.send(deleteCommand);
                        console.log('✅ Message processed and deleted from queue');
                    } catch (error) {
                        console.error('❌ Error processing message:', error);
                    }
                }
            }
        } catch (error) {
            if (error.name !== 'EmptyReceive') {
                console.error('Error polling SQS:', error.message);
            }
        }

        // Continue polling
        setTimeout(pollMessages, 1000);
    }

    console.log('\n🔄 Starting SQS polling...\n');
    console.log('='.repeat(50));
    pollMessages();

} else {
    console.log('\n⚠️  SQS Polling Mode DISABLED');
    console.log('   Service is running but not polling queues.');
    console.log('   To enable polling:');
    console.log('   1. Run setup-infrastructure.bat to create LocalStack resources');
    console.log('   2. Ensure NOTIFICATION_QUEUE_URL is set in .env');
    console.log('   3. Set USE_LOCALSTACK=true in .env\n');
    console.log('='.repeat(50));
    console.log('Waiting... Press Ctrl+C to exit.\n');
}

// Keep process alive
setInterval(() => {}, 60000);

// Handle shutdown
process.on('SIGINT', () => {
    console.log('\n\nShutting down Notification Service...');
    process.exit(0);
});
