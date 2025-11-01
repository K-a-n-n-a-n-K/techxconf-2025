using Azure.Messaging.ServiceBus;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Http;
using Microsoft.Extensions.Logging;
using OrderManagement.OrderService.Models;
using System.Net;
using System.Text.Json;

namespace OrderManagement.OrderService;

public class CreateOrderFunction
{
    private readonly ILogger<CreateOrderFunction> _logger;
    private readonly ServiceBusClient _serviceBusClient;

    public CreateOrderFunction(ILogger<CreateOrderFunction> logger, ServiceBusClient serviceBusClient)
    {
        _logger = logger;
        _serviceBusClient = serviceBusClient;
    }

    [Function("CreateOrder")]
    public async Task<HttpResponseData> Run(
        [HttpTrigger(AuthorizationLevel.Function, "post", Route = "orders")] HttpRequestData req)
    {
        _logger.LogInformation("CreateOrder function processing a request.");

        try
        {
            // Read the request body
            var requestBody = await new StreamReader(req.Body).ReadToEndAsync();
            var orderEvent = JsonSerializer.Deserialize<OrderCreatedEvent>(requestBody);

            if (orderEvent == null)
            {
                var badResponse = req.CreateResponse(HttpStatusCode.BadRequest);
                await badResponse.WriteStringAsync("Invalid order data");
                return badResponse;
            }

            // Generate order ID and set order date
            orderEvent.OrderId = Guid.NewGuid().ToString();
            orderEvent.OrderDate = DateTime.UtcNow;

            _logger.LogInformation($"Creating order {orderEvent.OrderId} for customer {orderEvent.CustomerName}");

            // Publish to Service Bus
            var sender = _serviceBusClient.CreateSender("orders");
            var messageBody = JsonSerializer.Serialize(orderEvent);
            var message = new ServiceBusMessage(messageBody)
            {
                ContentType = "application/json",
                Subject = "OrderCreated"
            };

            await sender.SendMessageAsync(message);
            _logger.LogInformation($"Order {orderEvent.OrderId} published to Service Bus");

            // Return success response
            var response = req.CreateResponse(HttpStatusCode.Created);
            await response.WriteAsJsonAsync(orderEvent);
            return response;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing order creation");
            var errorResponse = req.CreateResponse(HttpStatusCode.InternalServerError);
            await errorResponse.WriteStringAsync($"Error: {ex.Message}");
            return errorResponse;
        }
    }
}
