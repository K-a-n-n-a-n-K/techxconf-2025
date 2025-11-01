var builder = DistributedApplication.CreateBuilder(args);

// Add Azure Service Bus
var serviceBus = builder.AddAzureServiceBus("servicebus")
    .RunAsEmulator(emulator =>
    {
        emulator.WithEndpoint("emulator", endpoint =>
        {
            endpoint.Port = 5672;
        });
    });

// Add Service Bus topic and subscriptions
var ordersTopic = serviceBus.AddTopic("orders");
var notificationSubscription = ordersTopic.AddSubscription("notification-subscription");
var shipmentSubscription = ordersTopic.AddSubscription("shipment-subscription");
var inventorySubscription = ordersTopic.AddSubscription("inventory-subscription");

// Add Order Service (HTTP triggered)
var orderService = builder.AddProject<Projects.OrderManagement_OrderService>("orderservice")
    .WithReference(serviceBus);

// Add Notification Service (Service Bus triggered)
var notificationService = builder.AddProject<Projects.OrderManagement_NotificationService>("notificationservice")
    .WithReference(serviceBus);

// Add Shipment Service (Service Bus triggered)
var shipmentService = builder.AddProject<Projects.OrderManagement_ShipmentService>("shipmentservice")
    .WithReference(serviceBus);

// Add Inventory Service (Service Bus triggered)
var inventoryService = builder.AddProject<Projects.OrderManagement_InventoryService>("inventoryservice")
    .WithReference(serviceBus);

builder.Build().Run();
