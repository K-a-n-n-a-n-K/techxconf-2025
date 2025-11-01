// Mock shipping carriers
const SHIPPING_CARRIERS = ['FedEx', 'UPS', 'DHL', 'USPS'];

// Mock shipment creation
const createShipment = async (order) => {
  console.log('Creating shipment for order:', order.orderId);

  // Generate tracking number
  const trackingNumber = `TRK-${Date.now()}-${Math.random().toString(36).substr(2, 9).toUpperCase()}`;
  const carrier = SHIPPING_CARRIERS[Math.floor(Math.random() * SHIPPING_CARRIERS.length)];

  // Calculate estimated delivery (3-7 days from now)
  const estimatedDays = Math.floor(Math.random() * 5) + 3;
  const estimatedDelivery = new Date();
  estimatedDelivery.setDate(estimatedDelivery.getDate() + estimatedDays);

  const shipment = {
    shipmentId: `SHIP-${Date.now()}`,
    orderId: order.orderId,
    trackingNumber: trackingNumber,
    carrier: carrier,
    status: 'PROCESSING',
    shippingAddress: order.shippingAddress,
    estimatedDelivery: estimatedDelivery.toISOString(),
    weight: `${Math.floor(Math.random() * 10) + 1} lbs`,
    dimensions: {
      length: Math.floor(Math.random() * 20) + 5,
      width: Math.floor(Math.random() * 15) + 5,
      height: Math.floor(Math.random() * 10) + 5,
      unit: 'inches'
    },
    createdAt: new Date().toISOString()
  };

  console.log('Shipment created:', JSON.stringify(shipment, null, 2));
  return shipment;
};

// Mock label generation
const generateShippingLabel = async (shipment) => {
  console.log('Generating shipping label for shipment:', shipment.shipmentId);

  const label = {
    labelId: `LBL-${Date.now()}`,
    shipmentId: shipment.shipmentId,
    trackingNumber: shipment.trackingNumber,
    carrier: shipment.carrier,
    labelUrl: `https://mock-labels.example.com/${shipment.shipmentId}.pdf`,
    barcodeData: shipment.trackingNumber,
    generatedAt: new Date().toISOString()
  };

  console.log('Shipping label generated:', JSON.stringify(label, null, 2));
  return label;
};

// Mock carrier notification
const notifyCarrier = async (shipment) => {
  console.log('Notifying carrier for shipment:', shipment.shipmentId);

  const notification = {
    carrier: shipment.carrier,
    trackingNumber: shipment.trackingNumber,
    pickupScheduled: true,
    pickupDate: new Date().toISOString(),
    status: 'SCHEDULED'
  };

  console.log('Carrier notified:', JSON.stringify(notification, null, 2));
  return notification;
};

// Lambda handler for SQS events
exports.handler = async (event) => {
  console.log('Shipment Service - Received event:', JSON.stringify(event, null, 2));

  const shipments = [];

  try {
    // Process each SQS record
    for (const record of event.Records) {
      console.log('Processing record:', record.messageId);

      // Parse SNS message from SQS
      const snsMessage = JSON.parse(record.body);
      const order = JSON.parse(snsMessage.Message);

      console.log('Processing order for shipment:', order.orderId);

      // Create shipment
      const shipment = await createShipment(order);

      // Generate shipping label
      const label = await generateShippingLabel(shipment);

      // Notify carrier
      const carrierNotification = await notifyCarrier(shipment);

      shipments.push({
        orderId: order.orderId,
        shipment: shipment,
        label: label,
        carrierNotification: carrierNotification,
        status: 'PROCESSED'
      });

      console.log(`Shipment processed successfully for order: ${order.orderId}`);
    }

    return {
      statusCode: 200,
      body: JSON.stringify({
        message: 'Shipments processed successfully',
        shipments: shipments,
        processedRecords: event.Records.length
      })
    };
  } catch (error) {
    console.error('Error processing shipments:', error);

    return {
      statusCode: 500,
      body: JSON.stringify({
        message: 'Error processing shipments',
        error: error.message
      })
    };
  }
};
