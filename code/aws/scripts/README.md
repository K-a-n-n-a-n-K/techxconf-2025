# Scripts Directory

This folder contains all startup and testing scripts organized by platform.

## Structure

```
scripts/
├── windows/              # Windows scripts (.bat files)
│   ├── start-all-services.bat
│   ├── create-order.bat         # Interactive order creation
│   ├── test-order-service.bat
│   ├── test-all-lambdas.bat
│   ├── start-services.bat
│   └── start-services-local.bat
│
└── unix/                 # Mac/Linux scripts (.sh files)
    ├── start-all-services.sh
    ├── create-order.sh          # Interactive order creation
    ├── test-order-service.sh
    ├── test-all-lambdas.sh
    ├── start-services.sh
    └── setup-scripts.sh
```

## Quick Start

### From AWS Root Directory

**Windows:**
```bash
start.bat
```

**Mac/Linux:**
```bash
chmod +x start.sh
./start.sh
```

### From Scripts Directory

**Windows:**
```bash
cd scripts\windows
start-all-services.bat
```

**Mac/Linux:**
```bash
cd scripts/unix
chmod +x *.sh
./start-all-services.sh
```

## Available Scripts

### Windows (scripts/windows/)

| Script | Description |
|--------|-------------|
| `start-all-services.bat` | Start all services with optional LocalStack setup (recommended) |
| `setup-infrastructure.bat` | Setup LocalStack and create SNS/SQS resources |
| `create-order.bat` | **Interactive order creation - waits for your input** ⭐ |
| `test-order-service.bat` | Quick test of Order Service |
| `test-all-lambdas.bat` | Test all Lambda functions with SAM |
| `start-services.bat` | Start API with SAM Local |
| `start-services-local.bat` | Start services with SAM Local |

### Unix/Mac (scripts/unix/)

| Script | Description |
|--------|-------------|
| `start-all-services.sh` | Start all services with optional LocalStack setup (recommended) |
| `setup-infrastructure.sh` | Setup LocalStack and create SNS/SQS resources |
| `create-order.sh` | **Interactive order creation - waits for your input** ⭐ |
| `test-order-service.sh` | Quick test of Order Service |
| `test-all-lambdas.sh` | Test all Lambda functions with SAM |
| `setup-scripts.sh` | Make all scripts executable |

## Recommended Scripts

### Start All Services (No SAM Required)

**Windows:**
```bash
scripts\windows\start-all-services.bat
```

**Mac/Linux:**
```bash
scripts/unix/start-all-services.sh
```

Opens 4 separate windows:
- Order Service API (port 3000)
- Notification Service
- Shipment Service
- Inventory Service

### Test Order Service

**Windows:**
```bash
scripts\windows\test-order-service.bat
```

**Mac/Linux:**
```bash
scripts/unix/test-order-service.sh
```

## Path Resolution

All scripts automatically resolve paths relative to the AWS root directory, so they work correctly regardless of where they're called from:

- From root: `start.bat` or `./start.sh`
- From scripts: `scripts\windows\start-all-services.bat` or `scripts/unix/start-all-services.sh`
- From anywhere: Full path to script

## Notes

- Windows scripts use `.bat` extension
- Unix/Mac scripts use `.sh` extension and require execute permissions
- All scripts are organized by platform for clarity
- Launcher scripts (`start.bat`/`start.sh`) in root call platform-specific scripts
