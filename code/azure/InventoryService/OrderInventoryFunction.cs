using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;
using OrderManagement.InventoryService.Models;
using System.Text.Json;

namespace OrderManagement.InventoryService;

public class OrderInventoryFunction
{
    private readonly ILogger<OrderInventoryFunction> _logger;

    public OrderInventoryFunction(ILogger<OrderInventoryFunction> logger)
    {
        _logger = logger;
    }

    [Function("ProcessOrderInventory")]
    public async Task Run(
        [ServiceBusTrigger("orders", "inventory-subscription", Connection = "ServiceBusConnection")]
        string message)
    {
        _logger.LogInformation("Inventory Service processing message: {Message}", message);

        try
        {
            var orderEvent = JsonSerializer.Deserialize<OrderCreatedEvent>(message);

            if (orderEvent != null)
            {
                // Simulate inventory check and update
                _logger.LogInformation(
                    "Checking inventory for Order {OrderId} - Product: {Product}, Quantity: {Quantity}",
                    orderEvent.OrderId,
                    orderEvent.Product,
                    orderEvent.Quantity);

                // Simulate inventory database check
                await Task.Delay(100); // Simulate async inventory check
                var currentStock = 1000; // Simulated current stock
                var newStock = currentStock - orderEvent.Quantity;

                _logger.LogInformation(
                    "Inventory updated for Order {OrderId}. Product: {Product}. Previous Stock: {CurrentStock}, Reserved: {Quantity}, New Stock: {NewStock}",
                    orderEvent.OrderId,
                    orderEvent.Product,
                    currentStock,
                    orderEvent.Quantity,
                    newStock);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing inventory for message: {Message}", message);
            throw;
        }
    }
}
