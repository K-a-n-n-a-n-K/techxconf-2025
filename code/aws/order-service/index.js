const { SNSClient, PublishCommand } = require('@aws-sdk/client-sns');

// Configure SNS Client with LocalStack support
const snsClientConfig = {
  region: process.env.AWS_REGION || 'us-east-1'
};

// Add LocalStack endpoint if configured
if (process.env.USE_LOCALSTACK === 'true' && process.env.LOCALSTACK_ENDPOINT) {
  snsClientConfig.endpoint = process.env.LOCALSTACK_ENDPOINT;
  snsClientConfig.credentials = {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID || 'test',
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY || 'test'
  };
  console.log(`📍 Using LocalStack endpoint: ${process.env.LOCALSTACK_ENDPOINT}`);
}

const snsClient = new SNSClient(snsClientConfig);
const SNS_TOPIC_ARN = process.env.SNS_TOPIC_ARN || 'arn:aws:sns:us-east-1:000000000000:OrderTopic';

// Mock data generator
const generateMockOrder = (orderData) => {
  return {
    orderId: `ORD-${Date.now()}-${Math.floor(Math.random() * 1000)}`,
    customerId: orderData.customerId || `CUST-${Math.floor(Math.random() * 10000)}`,
    items: orderData.items || [
      {
        productId: `PROD-${Math.floor(Math.random() * 1000)}`,
        productName: 'Sample Product',
        quantity: Math.floor(Math.random() * 5) + 1,
        price: Math.floor(Math.random() * 100) + 10
      }
    ],
    totalAmount: orderData.totalAmount || Math.floor(Math.random() * 500) + 50,
    shippingAddress: orderData.shippingAddress || {
      street: '123 Main St',
      city: 'Sample City',
      state: 'CA',
      zipCode: '12345',
      country: 'USA'
    },
    status: 'PENDING',
    createdAt: new Date().toISOString()
  };
};

// Publish order to SNS
const publishOrderToSNS = async (order) => {
  const params = {
    TopicArn: SNS_TOPIC_ARN,
    Message: JSON.stringify(order),
    Subject: 'New Order Created',
    MessageAttributes: {
      orderType: {
        DataType: 'String',
        StringValue: 'NEW_ORDER'
      },
      orderId: {
        DataType: 'String',
        StringValue: order.orderId
      }
    }
  };

  try {
    // Check if running in local mode (no AWS credentials)
    const isLocalMode = process.env.LOCAL_MODE === 'true' || !process.env.AWS_ACCESS_KEY_ID;

    if (isLocalMode) {
      console.log('📝 LOCAL MODE: Simulating SNS publish (no actual AWS call)');
      console.log('📤 Would publish to SNS:', SNS_TOPIC_ARN);
      console.log('📦 Message:', JSON.stringify(order, null, 2));

      // Return mock result
      return {
        MessageId: `mock-msg-${Date.now()}`,
        $metadata: {
          httpStatusCode: 200,
          requestId: `mock-req-${Date.now()}`
        }
      };
    }

    // Real AWS call
    const command = new PublishCommand(params);
    const result = await snsClient.send(command);
    console.log('✅ Order published to SNS:', result.MessageId);
    return result;
  } catch (error) {
    console.error('❌ Error publishing to SNS:', error.message);

    // In local mode, don't fail on AWS errors
    if (process.env.LOCAL_MODE === 'true') {
      console.log('⚠️  LOCAL MODE: Ignoring SNS error, continuing...');
      return {
        MessageId: `mock-msg-error-${Date.now()}`,
        $metadata: { httpStatusCode: 200 }
      };
    }

    throw error;
  }
};

// Lambda handler
exports.handler = async (event) => {
  console.log('Received event:', JSON.stringify(event, null, 2));

  try {
    // Parse request body
    let orderData = {};
    if (event.body) {
      orderData = typeof event.body === 'string' ? JSON.parse(event.body) : event.body;
    }

    // Generate mock order
    const order = generateMockOrder(orderData);
    console.log('Generated order:', JSON.stringify(order, null, 2));

    // Publish to SNS
    const snsResult = await publishOrderToSNS(order);

    // Return success response
    return {
      statusCode: 200,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: JSON.stringify({
        message: 'Order created successfully',
        order: order,
        snsMessageId: snsResult.MessageId
      })
    };
  } catch (error) {
    console.error('Error processing order:', error);

    return {
      statusCode: 500,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: JSON.stringify({
        message: 'Error creating order',
        error: error.message
      })
    };
  }
};
