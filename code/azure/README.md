# Order Management System - .NET Aspire with Azure Functions

This solution demonstrates a microservices architecture using .NET Aspire orchestration with Azure Functions running on .NET 9. The system processes orders through multiple services communicating via Azure Service Bus.

## Architecture

The solution consists of:

1. **.NET Aspire AppHost** - Orchestrates all services and manages Service Bus emulator
2. **Order Service** - HTTP-triggered Azure Function that creates orders and publishes to Service Bus
3. **Notification Service** - Service Bus-triggered Azure Function that sends notifications
4. **Shipment Service** - Service Bus-triggered Azure Function that processes shipments
5. **Inventory Service** - Service Bus-triggered Azure Function that manages inventory

## Project Structure

```
azure/
├── OrderManagement.sln
├── OrderManagement.AppHost/          # .NET Aspire orchestration
├── OrderManagement.ServiceDefaults/  # Shared Aspire configurations
├── OrderService/                     # HTTP Function App
│   ├── CreateOrderFunction.cs       # HTTP endpoint to create orders
│   ├── Models/
│   │   └── OrderCreatedEvent.cs
│   └── local.settings.json
├── NotificationService/              # Service Bus Function App
│   ├── OrderNotificationFunction.cs # Processes notification messages
│   ├── Models/
│   │   └── OrderCreatedEvent.cs
│   └── local.settings.json
├── ShipmentService/                  # Service Bus Function App
│   ├── OrderShipmentFunction.cs     # Processes shipment messages
│   ├── Models/
│   │   └── OrderCreatedEvent.cs
│   └── local.settings.json
└── InventoryService/                 # Service Bus Function App
    ├── OrderInventoryFunction.cs    # Processes inventory messages
    ├── Models/
    │   └── OrderCreatedEvent.cs
    └── local.settings.json
```

## Service Bus Architecture

- **Topic**: `orders`
- **Subscriptions**:
  - `notification-subscription` - Consumed by Notification Service
  - `shipment-subscription` - Consumed by Shipment Service
  - `inventory-subscription` - Consumed by Inventory Service

## Prerequisites

- .NET 9 SDK
- Visual Studio 2022 or VS Code with C# extension
- Azure Functions Core Tools
- Docker Desktop (for Service Bus emulator)

## Running the Application

### Option 1: Run with .NET Aspire AppHost (Recommended)

1. Navigate to the AppHost directory:
   ```bash
   cd OrderManagement.AppHost
   ```

2. Run the Aspire app:
   ```bash
   dotnet run
   ```

   This will:
   - Start the Service Bus emulator
   - Create the topic and subscriptions
   - Launch all four function apps
   - Open the Aspire dashboard

### Option 2: Run Services with Startup Script (Easy Log Monitoring)

Use the provided startup scripts to launch all services in separate windows for easy log monitoring:

**Windows (PowerShell):**
```powershell
.\start-services.ps1
```

**Linux/Mac (Bash):**
```bash
./start-services.sh
```

The startup scripts will:
- Check if Azure Functions Core Tools is installed
- Open 4 separate terminal windows (one for each service)
- Start each service with color-coded titles
- Display comprehensive logs in each window
- Show helpful information about testing the services

### Option 3: Run Services Individually (Manual)

1. Start Azure Service Bus Emulator separately (requires Docker)

2. Run each service in separate terminals:
   ```bash
   # Terminal 1 - Order Service
   cd OrderService
   func start

   # Terminal 2 - Notification Service
   cd NotificationService
   func start

   # Terminal 3 - Shipment Service
   cd ShipmentService
   func start

   # Terminal 4 - Inventory Service
   cd InventoryService
   func start
   ```

## Testing the Application

### Create an Order

Send a POST request to the Order Service:

```bash
curl -X POST http://localhost:7071/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "CustomerName": "John Doe",
    "Product": "Laptop",
    "Quantity": 2,
    "TotalAmount": 2999.99
  }'
```

Or use PowerShell:

```powershell
Invoke-RestMethod -Uri "http://localhost:7071/api/orders" `
  -Method POST `
  -ContentType "application/json" `
  -Body (@{
    CustomerName = "John Doe"
    Product = "Laptop"
    Quantity = 2
    TotalAmount = 2999.99
  } | ConvertTo-Json)
```

### Expected Behavior

1. Order Service receives the HTTP request
2. Generates an OrderId and publishes the order to Service Bus topic
3. All three subscriber services (Notification, Shipment, Inventory) receive and process the message
4. Each service logs its processing activity

### View Logs

- Check the console output of each service to see processing logs
- Use the Aspire Dashboard to monitor all services and their logs
- View Service Bus messages in the Azure Portal (if using Azure Service Bus instead of emulator)

## Configuration

### Service Bus Connection

The services are configured to use the Service Bus emulator by default. To use Azure Service Bus:

1. Update `ServiceBusConnection` in each `local.settings.json` file:
   ```json
   "ServiceBusConnection": "Endpoint=sb://<your-namespace>.servicebus.windows.net/;..."
   ```

2. Update the AppHost `Program.cs` to remove the emulator configuration

### Function App Settings

Each function app's `local.settings.json` contains:
- `AzureWebJobsStorage`: Storage account for function runtime
- `FUNCTIONS_WORKER_RUNTIME`: Set to `dotnet-isolated`
- `ServiceBusConnection`: Service Bus connection string

## Key Features

- **Pub/Sub Pattern**: Order events are published once and consumed by multiple services
- **.NET Aspire Orchestration**: Simplified local development with integrated dashboard
- **Service Bus Topics & Subscriptions**: Reliable message delivery to multiple consumers
- **.NET 9 Isolated Worker**: Modern Azure Functions runtime
- **Microservices Architecture**: Independent services that can scale separately
- **Event-Driven**: Asynchronous communication between services

## Development Notes

- All services use the isolated worker model for better performance and flexibility
- Service Bus triggers automatically handle message acknowledgment and retry logic
- Each service has its own model to maintain service independence
- The AppHost automatically configures Service Bus connection strings via Aspire

## Next Steps

- Add error handling and dead-letter queue processing
- Implement distributed tracing with OpenTelemetry
- Add health checks for each service
- Deploy to Azure using Azure Container Apps or Azure Functions
- Add authentication and authorization
- Implement CQRS pattern with separate read/write models
- Add integration tests

## Troubleshooting

### Service Bus Connection Issues

If services can't connect to Service Bus:
- Verify Docker is running (for emulator)
- Check connection strings in `local.settings.json`
- Ensure Service Bus namespace and topic exist (if using Azure)

### Function App Not Starting

- Run `dotnet restore` in the solution directory
- Verify .NET 9 SDK is installed: `dotnet --version`
- Check for port conflicts (default: 7071)

## Resources

- [.NET Aspire Documentation](https://learn.microsoft.com/dotnet/aspire/)
- [Azure Functions Documentation](https://learn.microsoft.com/azure/azure-functions/)
- [Azure Service Bus Documentation](https://learn.microsoft.com/azure/service-bus-messaging/)
