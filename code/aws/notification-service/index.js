// Mock notification service
const sendEmailNotification = async (order) => {
  console.log('Sending email notification for order:', order.orderId);

  // Mock email content
  const emailContent = {
    to: order.customerEmail || `customer-${order.customerId}@example.com`,
    subject: `Order Confirmation - ${order.orderId}`,
    body: `
      Dear Customer,

      Your order has been successfully placed!

      Order ID: ${order.orderId}
      Total Amount: $${order.totalAmount}
      Status: ${order.status}

      Order Items:
      ${order.items.map(item => `- ${item.productName} (Qty: ${item.quantity}) - $${item.price}`).join('\n      ')}

      Shipping Address:
      ${order.shippingAddress.street}
      ${order.shippingAddress.city}, ${order.shippingAddress.state} ${order.shippingAddress.zipCode}
      ${order.shippingAddress.country}

      Thank you for your order!
    `
  };

  console.log('Mock Email:', JSON.stringify(emailContent, null, 2));
  return emailContent;
};

const sendSMSNotification = async (order) => {
  console.log('Sending SMS notification for order:', order.orderId);

  // Mock SMS content
  const smsContent = {
    to: order.customerPhone || '+1234567890',
    message: `Your order ${order.orderId} has been confirmed. Total: $${order.totalAmount}. Thank you!`
  };

  console.log('Mock SMS:', JSON.stringify(smsContent, null, 2));
  return smsContent;
};

// Lambda handler for SQS events
exports.handler = async (event) => {
  console.log('Notification Service - Received event:', JSON.stringify(event, null, 2));

  const notifications = [];

  try {
    // Process each SQS record
    for (const record of event.Records) {
      console.log('Processing record:', record.messageId);

      // Parse SNS message from SQS
      const snsMessage = JSON.parse(record.body);
      const order = JSON.parse(snsMessage.Message);

      console.log('Processing order for notification:', order.orderId);

      // Send email notification
      const emailResult = await sendEmailNotification(order);
      notifications.push({
        type: 'EMAIL',
        orderId: order.orderId,
        status: 'SENT',
        result: emailResult
      });

      // Send SMS notification
      const smsResult = await sendSMSNotification(order);
      notifications.push({
        type: 'SMS',
        orderId: order.orderId,
        status: 'SENT',
        result: smsResult
      });

      console.log(`Notifications sent successfully for order: ${order.orderId}`);
    }

    return {
      statusCode: 200,
      body: JSON.stringify({
        message: 'Notifications processed successfully',
        notifications: notifications,
        processedRecords: event.Records.length
      })
    };
  } catch (error) {
    console.error('Error processing notifications:', error);

    return {
      statusCode: 500,
      body: JSON.stringify({
        message: 'Error processing notifications',
        error: error.message
      })
    };
  }
};
