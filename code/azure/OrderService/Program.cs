using Azure.Messaging.ServiceBus;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

var builder = FunctionsApplication.CreateBuilder(args);

builder.ConfigureFunctionsWebApplication();

// Register ServiceBusClient
builder.Services.AddSingleton(sp =>
{
    var connectionString = Environment.GetEnvironmentVariable("ServiceBusConnection")
        ?? throw new InvalidOperationException("ServiceBusConnection is not configured");
    return new ServiceBusClient(connectionString);
});

builder.Services
    .AddApplicationInsightsTelemetryWorkerService()
    .ConfigureFunctionsApplicationInsights();

builder.Build().Run();
