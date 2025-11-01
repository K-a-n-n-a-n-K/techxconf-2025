using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;
using OrderManagement.ShipmentService.Models;
using System.Text.Json;

namespace OrderManagement.ShipmentService;

public class OrderShipmentFunction
{
    private readonly ILogger<OrderShipmentFunction> _logger;

    public OrderShipmentFunction(ILogger<OrderShipmentFunction> logger)
    {
        _logger = logger;
    }

    [Function("ProcessOrderShipment")]
    public async Task Run(
        [ServiceBusTrigger("orders", "shipment-subscription", Connection = "ServiceBusConnection")]
        string message)
    {
        _logger.LogInformation("Shipment Service processing message: {Message}", message);

        try
        {
            var orderEvent = JsonSerializer.Deserialize<OrderCreatedEvent>(message);

            if (orderEvent != null)
            {
                // Simulate shipment processing
                _logger.LogInformation(
                    "Processing shipment for Order {OrderId} - Customer: {CustomerName}",
                    orderEvent.OrderId,
                    orderEvent.CustomerName);

                // Simulate shipment label generation and carrier assignment
                await Task.Delay(150); // Simulate async shipment processing
                var trackingNumber = $"TRACK-{Guid.NewGuid().ToString()[..8].ToUpper()}";

                _logger.LogInformation(
                    "Shipment created successfully for Order {OrderId}. Tracking Number: {TrackingNumber}. Product: {Product} (Qty: {Quantity})",
                    orderEvent.OrderId,
                    trackingNumber,
                    orderEvent.Product,
                    orderEvent.Quantity);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing shipment for message: {Message}", message);
            throw;
        }
    }
}
