using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;
using OrderManagement.NotificationService.Models;
using System.Text.Json;

namespace OrderManagement.NotificationService;

public class OrderNotificationFunction
{
    private readonly ILogger<OrderNotificationFunction> _logger;

    public OrderNotificationFunction(ILogger<OrderNotificationFunction> logger)
    {
        _logger = logger;
    }

    [Function("ProcessOrderNotification")]
    public async Task Run(
        [ServiceBusTrigger("orders", "notification-subscription", Connection = "ServiceBusConnection")]
        string message)
    {
        _logger.LogInformation("Notification Service processing message: {Message}", message);

        try
        {
            var orderEvent = JsonSerializer.Deserialize<OrderCreatedEvent>(message);

            if (orderEvent != null)
            {
                // Simulate sending notification
                _logger.LogInformation(
                    "Sending notification for Order {OrderId} to customer {CustomerName}",
                    orderEvent.OrderId,
                    orderEvent.CustomerName);

                // Simulate email/SMS notification
                await Task.Delay(100); // Simulate async notification sending

                _logger.LogInformation(
                    "Notification sent successfully for Order {OrderId}. Customer will receive confirmation about {Product} (Qty: {Quantity})",
                    orderEvent.OrderId,
                    orderEvent.Product,
                    orderEvent.Quantity);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing notification for message: {Message}", message);
            throw;
        }
    }
}
