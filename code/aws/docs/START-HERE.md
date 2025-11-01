# 🚀 AWS Microservices - START HERE

## ✅ Your Services Are Ready!

You have 4 microservices with full logging, easy startup scripts, and .env configuration.

## 🎯 Fastest Way to Start

### Windows
```bash
start.bat
```

### Mac/Linux
```bash
chmod +x start.sh
./start.sh
```

**That's it!** The script will:
1. Ask if you want to setup LocalStack (optional)
2. If "Y": Auto-configure LocalStack, SNS/SQS, and update .env files
3. Start all 4 services in separate windows with full logging

## 📋 What You Get

1. **Order Service** - REST API on `http://localhost:3000`
2. **Notification Service** - Email/SMS mock notifications
3. **Shipment Service** - Tracking numbers & shipping labels
4. **Inventory Service** - Stock management & reservations

## 🧪 Test It

```bash
# Test with curl
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-123","items":[{"productId":"PROD-1","productName":"Laptop","quantity":1,"price":999.99}],"totalAmount":999.99}'

# Or use test scripts
scripts\windows\test-order-service.bat    # Windows
scripts/unix/test-order-service.sh        # Mac/Linux
```

## 📊 Logs

Each service shows **comprehensive logs**:
- ✅ Request/Event received
- ✅ Processing steps
- ✅ Generated data (orders, shipments, etc.)
- ✅ Mock AWS operations
- ✅ Success/Error status

## 📂 Scripts Organization

```
aws/
├── start.bat / start.sh           # 👈 USE THESE!
│
└── scripts/
    ├── windows/                   # Windows scripts
    │   ├── start-all-services.bat
    │   ├── test-order-service.bat
    │   └── ...
    │
    └── unix/                      # Mac/Linux scripts
        ├── start-all-services.sh
        ├── test-order-service.sh
        └── ...
```

## 📚 Documentation

- **[ENV-SETUP.md](ENV-SETUP.md)** - Environment configuration guide
- **[LOCAL-DEVELOPMENT.md](LOCAL-DEVELOPMENT.md)** - Local development guide (NO AWS REQUIRED)
- **[scripts/README.md](scripts/README.md)** - All scripts explained
- **[README.md](README.md)** - Complete project documentation

## 🔧 Configuration

All services use `.env` files:
- ✅ Pre-configured with LocalStack support
- ✅ Ready to run in mock mode
- ✅ Easy to customize

See [ENV-CONFIGURATION.md](ENV-CONFIGURATION.md) for details.

## 🎨 Available Commands

| Command | Purpose |
|---------|---------|
| `start.bat` / `start.sh` | Start all services |
| `scripts/windows/*` | Windows-specific scripts |
| `scripts/unix/*` | Mac/Linux-specific scripts |

## 💡 Key Features

✅ **No AWS Setup Needed** for local development
✅ **Auto Infrastructure Setup** - One-click LocalStack configuration
✅ **Full Console Logging** in every service
✅ **Separate Windows** for easy monitoring
✅ **Mock Data** - no database required
✅ **Works Offline** completely (mock mode)
✅ **.env Configuration** for all settings
✅ **LocalStack Ready** for AWS simulation

## 🛠️ Requirements

- **Node.js 18+** (you have v22 ✅)
- **curl** (for testing)
- That's it for local development!

## 🔄 Architecture

```
POST /orders
    ↓
Order Service (Lambda)
    ↓
SNS Topic (simulated locally)
    ↓
    ├─→ Notification Queue → Notification Service
    ├─→ Shipment Queue → Shipment Service
    └─→ Inventory Queue → Inventory Service
```

## 🚦 Quick Check

Test if the Order Service is running:
```bash
curl http://localhost:3000/orders -X POST \
  -H "Content-Type: application/json" \
  -d '{"customerId":"TEST"}'
```

## 🎓 What's Next?

1. ✅ **Run**: `start.bat` or `./start.sh`
2. 📝 **Test**: Use curl or test scripts in `scripts/` folder
3. 👀 **Watch Logs**: See processing in each window
4. 🔧 **Modify**: Edit `.env` files for configuration
5. ☁️ **Deploy**: Use SAM to deploy to AWS (optional)

## ❓ Need Help?

- **Can't start services?** Check [LOCAL-DEVELOPMENT.md](LOCAL-DEVELOPMENT.md#troubleshooting)
- **Want to configure?** See [ENV-CONFIGURATION.md](ENV-CONFIGURATION.md)
- **Scripts not working?** See [scripts/README.md](scripts/README.md)
- **Want to deploy to AWS?** See [README.md](README.md#deployment)

---

**You're all set!** Just run `start.bat` (Windows) or `./start.sh` (Mac/Linux) to begin! 🎉
