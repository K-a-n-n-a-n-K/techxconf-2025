@echo off
REM LocalStack Infrastructure Setup Script
REM This script checks if LocalStack is running, starts it if needed, and creates AWS resources

echo.
echo ========================================
echo  LocalStack Infrastructure Setup
echo ========================================
echo.

REM Get the AWS root directory
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%..\.."
set "AWS_DIR=%CD%"

REM Check if Docker is running
echo [1/5] Checking Docker...
docker ps >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Docker is not running!
    echo Please start Docker Desktop and try again.
    pause
    exit /b 1
)
echo   Docker is running

echo.
echo [2/5] Checking LocalStack...

REM Check if LocalStack container exists
docker inspect localstack >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo LocalStack container not found. Creating...
    docker run -d ^
        --name localstack ^
        -p 4566:4566 ^
        -e SERVICES=sns,sqs ^
        -e DEBUG=1 ^
        localstack/localstack
    echo Waiting for LocalStack to start...
    timeout /t 10 /nobreak >nul
) else (
    REM Check if running
    docker ps -q -f name=localstack | findstr . >nul
    if %ERRORLEVEL% NEQ 0 (
        echo LocalStack exists but not running. Starting...
        docker start localstack
        timeout /t 5 /nobreak >nul
    ) else (
        echo   LocalStack is already running
    )
)

echo.
echo [3/5] Waiting for LocalStack to be ready...
:wait_loop
timeout /t 2 /nobreak >nul
curl -s http://localhost:4566/_localstack/health >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Waiting...
    goto wait_loop
)
echo   LocalStack is ready

echo.
echo [4/5] Creating AWS Resources...

set AWS_ENDPOINT=http://localhost:4566
set AWS_REGION=us-east-1

echo.
echo Creating SNS Topic...
for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sns create-topic --name OrderTopic --region %AWS_REGION% --query "TopicArn" --output text 2^>nul') do set SNS_TOPIC_ARN=%%i
if "%SNS_TOPIC_ARN%"=="" (
    for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sns list-topics --region %AWS_REGION% --query "Topics[?contains(TopicArn,'OrderTopic')].TopicArn" --output text 2^>nul') do set SNS_TOPIC_ARN=%%i
)
echo   SNS Topic: %SNS_TOPIC_ARN%

echo.
echo Creating SQS Queues...

for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs create-queue --queue-name NotificationQueue --region %AWS_REGION% --query "QueueUrl" --output text 2^>nul') do set NOTIFICATION_QUEUE_URL=%%i
if "%NOTIFICATION_QUEUE_URL%"=="" (
    for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs get-queue-url --queue-name NotificationQueue --region %AWS_REGION% --query "QueueUrl" --output text 2^>nul') do set NOTIFICATION_QUEUE_URL=%%i
)
for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs get-queue-attributes --queue-url "%NOTIFICATION_QUEUE_URL%" --attribute-names QueueArn --region %AWS_REGION% --query "Attributes.QueueArn" --output text 2^>nul') do set NOTIFICATION_QUEUE_ARN=%%i
echo   Notification Queue: %NOTIFICATION_QUEUE_URL%

for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs create-queue --queue-name ShipmentQueue --region %AWS_REGION% --query "QueueUrl" --output text 2^>nul') do set SHIPMENT_QUEUE_URL=%%i
if "%SHIPMENT_QUEUE_URL%"=="" (
    for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs get-queue-url --queue-name ShipmentQueue --region %AWS_REGION% --query "QueueUrl" --output text 2^>nul') do set SHIPMENT_QUEUE_URL=%%i
)
for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs get-queue-attributes --queue-url "%SHIPMENT_QUEUE_URL%" --attribute-names QueueArn --region %AWS_REGION% --query "Attributes.QueueArn" --output text 2^>nul') do set SHIPMENT_QUEUE_ARN=%%i
echo   Shipment Queue: %SHIPMENT_QUEUE_URL%

for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs create-queue --queue-name InventoryQueue --region %AWS_REGION% --query "QueueUrl" --output text 2^>nul') do set INVENTORY_QUEUE_URL=%%i
if "%INVENTORY_QUEUE_URL%"=="" (
    for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs get-queue-url --queue-name InventoryQueue --region %AWS_REGION% --query "QueueUrl" --output text 2^>nul') do set INVENTORY_QUEUE_URL=%%i
)
for /f "tokens=*" %%i in ('aws --endpoint-url=%AWS_ENDPOINT% sqs get-queue-attributes --queue-url "%INVENTORY_QUEUE_URL%" --attribute-names QueueArn --region %AWS_REGION% --query "Attributes.QueueArn" --output text 2^>nul') do set INVENTORY_QUEUE_ARN=%%i
echo   Inventory Queue: %INVENTORY_QUEUE_URL%

echo.
echo Subscribing Queues to SNS Topic...
aws --endpoint-url=%AWS_ENDPOINT% sns subscribe --topic-arn "%SNS_TOPIC_ARN%" --protocol sqs --notification-endpoint "%NOTIFICATION_QUEUE_ARN%" --region %AWS_REGION% >nul 2>&1
echo   Notification Queue subscribed
aws --endpoint-url=%AWS_ENDPOINT% sns subscribe --topic-arn "%SNS_TOPIC_ARN%" --protocol sqs --notification-endpoint "%SHIPMENT_QUEUE_ARN%" --region %AWS_REGION% >nul 2>&1
echo   Shipment Queue subscribed
aws --endpoint-url=%AWS_ENDPOINT% sns subscribe --topic-arn "%SNS_TOPIC_ARN%" --protocol sqs --notification-endpoint "%INVENTORY_QUEUE_ARN%" --region %AWS_REGION% >nul 2>&1
echo   Inventory Queue subscribed

echo.
echo [5/5] Updating .env files...
powershell -Command "(Get-Content '%AWS_DIR%\order-service\.env') -replace 'SNS_TOPIC_ARN=.*', 'SNS_TOPIC_ARN=%SNS_TOPIC_ARN%' | Set-Content '%AWS_DIR%\order-service\.env'"
echo   Updated order-service/.env
powershell -Command "(Get-Content '%AWS_DIR%\notification-service\.env') -replace 'NOTIFICATION_QUEUE_URL=.*', 'NOTIFICATION_QUEUE_URL=%NOTIFICATION_QUEUE_URL%' | Set-Content '%AWS_DIR%\notification-service\.env'"
echo   Updated notification-service/.env
powershell -Command "(Get-Content '%AWS_DIR%\shipment-service\.env') -replace 'SHIPMENT_QUEUE_URL=.*', 'SHIPMENT_QUEUE_URL=%SHIPMENT_QUEUE_URL%' | Set-Content '%AWS_DIR%\shipment-service\.env'"
echo   Updated shipment-service/.env
powershell -Command "(Get-Content '%AWS_DIR%\inventory-service\.env') -replace 'INVENTORY_QUEUE_URL=.*', 'INVENTORY_QUEUE_URL=%INVENTORY_QUEUE_URL%' | Set-Content '%AWS_DIR%\inventory-service\.env'"
echo   Updated inventory-service/.env

echo.
echo ========================================
echo   Infrastructure Setup Complete!
echo ========================================
echo.
echo LocalStack Resources:
echo   SNS Topic: %SNS_TOPIC_ARN%
echo   Notification Queue: %NOTIFICATION_QUEUE_URL%
echo   Shipment Queue: %SHIPMENT_QUEUE_URL%
echo   Inventory Queue: %INVENTORY_QUEUE_URL%
echo.

exit /b 0
