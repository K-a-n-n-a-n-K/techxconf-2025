# AWS Microservices - Folder Structure

Complete folder structure of the project.

## Overview

```
aws/
│
├── 📄 start.bat / start.sh                    # 👈 Main launchers
├── 📄 test.bat / test.sh                      # Test launchers
│
├── 📚 Documentation
├── ├── START-HERE.md                          # Quick start guide
├── ├── README.md                              # Complete documentation
├── ├── LOCAL-DEVELOPMENT.md                   # Local dev guide
├── ├── ENV-SETUP.md                           # .env setup guide
├── ├── ENV-CONFIGURATION.md                   # .env reference
├── ├── QUICK-START.md                         # Quick start
├── ├── SCRIPTS-ORGANIZATION.md                # Scripts organization
├── ├── SCRIPTS-REFERENCE.md                   # Scripts reference
├── └── FOLDER-STRUCTURE.md                    # This file
│
├── 📁 scripts/                                # All scripts organized
│   ├── README.md                              # Scripts documentation
│   │
│   ├── 📁 windows/                            # Windows scripts
│   │   ├── start-all-services.bat             # Main startup
│   │   ├── start-services.bat                 # SAM Local
│   │   ├── start-services-local.bat           # SAM variant
│   │   ├── test-order-service.bat             # Quick test
│   │   └── test-all-lambdas.bat               # Test all
│   │
│   └── 📁 unix/                               # Mac/Linux scripts
│       ├── start-all-services.sh              # Main startup
│       ├── start-services.sh                  # SAM Local
│       ├── test-order-service.sh              # Quick test
│       ├── test-all-lambdas.sh                # Test all
│       └── setup-scripts.sh                   # Make executable
│
├── 📁 test-events/                            # Test event files
│   ├── order-event.json
│   ├── sqs-notification-event.json
│   ├── sqs-shipment-event.json
│   └── sqs-inventory-event.json
│
├── 📁 order-service/                          # Order Service
│   ├── index.js                               # Lambda handler
│   ├── server.js                              # HTTP server
│   ├── package.json
│   ├── .env                                   # Configuration
│   └── .env.example                           # Template
│
├── 📁 notification-service/                   # Notification Service
│   ├── index.js                               # Lambda handler
│   ├── test-runner.js                         # Auto-test runner
│   ├── package.json
│   ├── .env                                   # Configuration
│   └── .env.example                           # Template
│
├── 📁 shipment-service/                       # Shipment Service
│   ├── index.js                               # Lambda handler
│   ├── test-runner.js                         # Auto-test runner
│   ├── package.json
│   ├── .env                                   # Configuration
│   └── .env.example                           # Template
│
├── 📁 inventory-service/                      # Inventory Service
│   ├── index.js                               # Lambda handler
│   ├── test-runner.js                         # Auto-test runner
│   ├── package.json
│   ├── .env                                   # Configuration
│   └── .env.example                           # Template
│
├── 📄 template.yaml                           # AWS SAM template
└── 📄 .gitignore                              # Git ignore rules
```

## Key Directories

### 📁 scripts/
All startup and testing scripts organized by platform:
- `windows/` - Windows batch files (.bat)
- `unix/` - Mac/Linux shell scripts (.sh)

### 📁 Services/
Four microservices, each with:
- Lambda handler (`index.js`)
- Configuration files (`.env`, `.env.example`)
- Package dependencies (`package.json`)
- Server/test runner for local development

### 📁 test-events/
Sample event files for testing Lambda functions locally

### 📚 Documentation/
Comprehensive guides for all aspects of the project

## Quick Access

| What | Where |
|------|-------|
| **Start services** | `start.bat` or `start.sh` |
| **Test API** | `test.bat` or `test.sh` |
| **Configure** | Edit `.env` files in each service |
| **Scripts** | `scripts/windows/` or `scripts/unix/` |
| **Docs** | Root directory `*.md` files |
| **Test events** | `test-events/*.json` |

## File Count Summary

- **4** Microservices
- **8+** Documentation files
- **10** Scripts (5 Windows + 5 Unix)
- **4** Test event files
- **8** .env files (4 active + 4 examples)
- **1** SAM template
- **2** Launcher scripts per platform

## Organization Benefits

✅ **Platform Separation** - Clear Windows vs Unix/Mac distinction
✅ **Easy Navigation** - Logical folder structure
✅ **Self-Documenting** - Folder/file names are descriptive
✅ **Quick Start** - Launchers in root directory
✅ **Comprehensive** - Documentation for everything
✅ **Configured** - Pre-configured .env files
✅ **Ready to Run** - Everything set up and working

## Usage Examples

### From Root Directory
```bash
# Windows
start.bat

# Mac/Linux
./start.sh
```

### From Scripts Directory
```bash
# Windows
scripts\windows\start-all-services.bat

# Mac/Linux
scripts/unix/start-all-services.sh
```

### Service Configuration
```bash
# Edit configuration
notepad order-service\.env              # Windows
nano order-service/.env                 # Mac/Linux
```

## See Also

- **[START-HERE.md](START-HERE.md)** - Quick start guide
- **[SCRIPTS-ORGANIZATION.md](SCRIPTS-ORGANIZATION.md)** - Scripts details
- **[scripts/README.md](scripts/README.md)** - Scripts documentation
