// Standalone HTTP server for Order Service (no SAM required)

// Load environment variables from .env file
require('dotenv').config();

const http = require('http');
const handler = require('./index').handler;

const PORT = process.env.PORT || 3000;

console.log('='.repeat(50));
console.log('ORDER SERVICE - Starting...');
console.log('='.repeat(50));

const server = http.createServer(async (req, res) => {
  console.log(`\n[${new Date().toISOString()}] ${req.method} ${req.url}`);

  // Enable CORS
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  // Handle preflight
  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  // Only handle POST /orders
  if (req.method === 'POST' && req.url === '/orders') {
    let body = '';

    req.on('data', chunk => {
      body += chunk.toString();
    });

    req.on('end', async () => {
      try {
        console.log('\nReceived request body:', body);

        // Create Lambda event structure
        const event = {
          httpMethod: 'POST',
          path: '/orders',
          headers: {
            'Content-Type': 'application/json'
          },
          body: body
        };

        // Call Lambda handler
        const result = await handler(event);

        console.log('\nResponse status:', result.statusCode);
        console.log('Response body:', result.body);

        // Send response
        res.writeHead(result.statusCode, {
          'Content-Type': 'application/json',
          ...result.headers
        });
        res.end(result.body);

      } catch (error) {
        console.error('\nError processing request:', error);
        res.writeHead(500, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({
          message: 'Internal server error',
          error: error.message
        }));
      }
    });
  } else {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      message: 'Not found',
      availableEndpoints: ['POST /orders']
    }));
  }
});

server.listen(PORT, () => {
  console.log('\n' + '='.repeat(50));
  console.log(`✓ Order Service API running on http://localhost:${PORT}`);
  console.log('='.repeat(50));
  console.log('\nEndpoints:');
  console.log(`  POST http://localhost:${PORT}/orders`);
  console.log('\nExample:');
  console.log(`  curl -X POST http://localhost:${PORT}/orders \\`);
  console.log(`    -H "Content-Type: application/json" \\`);
  console.log(`    -d '{"customerId":"CUST-123","items":[{"productId":"PROD-1","productName":"Laptop","quantity":1,"price":999.99}],"totalAmount":999.99}'`);
  console.log('\n' + '='.repeat(50));
  console.log('Waiting for requests...\n');
});

// Handle errors
server.on('error', (error) => {
  if (error.code === 'EADDRINUSE') {
    console.error(`\n❌ ERROR: Port ${PORT} is already in use!`);
    console.error('Please stop the other service or use a different port.');
    process.exit(1);
  } else {
    console.error('\n❌ Server error:', error);
  }
});

// Handle shutdown
process.on('SIGINT', () => {
  console.log('\n\nShutting down Order Service...');
  server.close(() => {
    console.log('Order Service stopped.');
    process.exit(0);
  });
});
