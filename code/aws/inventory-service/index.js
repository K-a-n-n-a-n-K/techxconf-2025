// Mock inventory database
const MOCK_INVENTORY = {
  'PROD-1': { productId: 'PROD-1', name: 'Laptop', stock: 50, reserved: 0 },
  'PROD-2': { productId: 'PROD-2', name: 'Mouse', stock: 200, reserved: 0 },
  'PROD-3': { productId: 'PROD-3', name: 'Keyboard', stock: 100, reserved: 0 },
  'PROD-4': { productId: 'PROD-4', name: 'Monitor', stock: 75, reserved: 0 },
  'PROD-5': { productId: 'PROD-5', name: 'Headphones', stock: 150, reserved: 0 }
};

// Check inventory availability
const checkInventory = (items) => {
  console.log('Checking inventory for items:', JSON.stringify(items, null, 2));

  const inventoryCheck = items.map(item => {
    const productId = item.productId;
    const requestedQty = item.quantity;

    // Get current inventory or create mock entry
    let inventory = MOCK_INVENTORY[productId];
    if (!inventory) {
      inventory = {
        productId: productId,
        name: item.productName || 'Unknown Product',
        stock: Math.floor(Math.random() * 100) + 50,
        reserved: 0
      };
      MOCK_INVENTORY[productId] = inventory;
    }

    const availableStock = inventory.stock - inventory.reserved;
    const isAvailable = availableStock >= requestedQty;

    return {
      productId: productId,
      productName: inventory.name,
      requestedQuantity: requestedQty,
      availableStock: availableStock,
      totalStock: inventory.stock,
      reserved: inventory.reserved,
      isAvailable: isAvailable,
      status: isAvailable ? 'IN_STOCK' : 'OUT_OF_STOCK'
    };
  });

  return inventoryCheck;
};

// Reserve inventory
const reserveInventory = (items) => {
  console.log('Reserving inventory for items:', JSON.stringify(items, null, 2));

  const reservations = [];

  for (const item of items) {
    const productId = item.productId;
    const quantity = item.quantity;

    let inventory = MOCK_INVENTORY[productId];
    if (!inventory) {
      inventory = {
        productId: productId,
        name: item.productName || 'Unknown Product',
        stock: Math.floor(Math.random() * 100) + 50,
        reserved: 0
      };
      MOCK_INVENTORY[productId] = inventory;
    }

    const availableStock = inventory.stock - inventory.reserved;

    if (availableStock >= quantity) {
      inventory.reserved += quantity;

      reservations.push({
        productId: productId,
        productName: inventory.name,
        reservedQuantity: quantity,
        reservationId: `RES-${Date.now()}-${Math.random().toString(36).substr(2, 9).toUpperCase()}`,
        status: 'RESERVED',
        remainingStock: inventory.stock - inventory.reserved,
        timestamp: new Date().toISOString()
      });
    } else {
      reservations.push({
        productId: productId,
        productName: inventory.name,
        reservedQuantity: 0,
        requestedQuantity: quantity,
        availableStock: availableStock,
        status: 'FAILED',
        reason: 'INSUFFICIENT_STOCK',
        timestamp: new Date().toISOString()
      });
    }
  }

  return reservations;
};

// Update stock levels
const updateStockLevels = (orderId, items) => {
  console.log(`Updating stock levels for order: ${orderId}`);

  const updates = items.map(item => {
    const inventory = MOCK_INVENTORY[item.productId];

    if (inventory) {
      // Deduct reserved quantity from stock
      inventory.stock -= item.quantity;
      inventory.reserved = Math.max(0, inventory.reserved - item.quantity);

      return {
        productId: item.productId,
        productName: inventory.name,
        quantityDeducted: item.quantity,
        newStock: inventory.stock,
        reserved: inventory.reserved,
        status: 'UPDATED',
        timestamp: new Date().toISOString()
      };
    }

    return {
      productId: item.productId,
      status: 'NOT_FOUND'
    };
  });

  return updates;
};

// Generate inventory report
const generateInventoryReport = (orderId, items) => {
  const report = {
    reportId: `RPT-${Date.now()}`,
    orderId: orderId,
    totalItems: items.length,
    timestamp: new Date().toISOString(),
    currentInventory: Object.values(MOCK_INVENTORY).map(inv => ({
      productId: inv.productId,
      productName: inv.name,
      totalStock: inv.stock,
      reserved: inv.reserved,
      available: inv.stock - inv.reserved
    }))
  };

  console.log('Inventory report generated:', JSON.stringify(report, null, 2));
  return report;
};

// Lambda handler for SQS events
exports.handler = async (event) => {
  console.log('Inventory Service - Received event:', JSON.stringify(event, null, 2));

  const inventoryUpdates = [];

  try {
    // Process each SQS record
    for (const record of event.Records) {
      console.log('Processing record:', record.messageId);

      // Parse SNS message from SQS
      const snsMessage = JSON.parse(record.body);
      const order = JSON.parse(snsMessage.Message);

      console.log('Processing order for inventory:', order.orderId);

      // Check inventory availability
      const inventoryCheck = checkInventory(order.items);
      console.log('Inventory check:', JSON.stringify(inventoryCheck, null, 2));

      // Reserve inventory
      const reservations = reserveInventory(order.items);
      console.log('Reservations:', JSON.stringify(reservations, null, 2));

      // Update stock levels
      const stockUpdates = updateStockLevels(order.orderId, order.items);
      console.log('Stock updates:', JSON.stringify(stockUpdates, null, 2));

      // Generate inventory report
      const report = generateInventoryReport(order.orderId, order.items);

      inventoryUpdates.push({
        orderId: order.orderId,
        inventoryCheck: inventoryCheck,
        reservations: reservations,
        stockUpdates: stockUpdates,
        report: report,
        status: 'PROCESSED'
      });

      console.log(`Inventory processed successfully for order: ${order.orderId}`);
    }

    return {
      statusCode: 200,
      body: JSON.stringify({
        message: 'Inventory processed successfully',
        inventoryUpdates: inventoryUpdates,
        processedRecords: event.Records.length
      })
    };
  } catch (error) {
    console.error('Error processing inventory:', error);

    return {
      statusCode: 500,
      body: JSON.stringify({
        message: 'Error processing inventory',
        error: error.message
      })
    };
  }
};
