# Scripts Organization

All startup and testing scripts have been organized into platform-specific folders.

## New Structure

```
aws/
├── start.bat                      # 👈 Windows launcher
├── start.sh                       # 👈 Mac/Linux launcher
├── test.bat                       # Windows test launcher
├── test.sh                        # Mac/Linux test launcher
│
├── scripts/
│   ├── README.md                  # Scripts documentation
│   │
│   ├── windows/                   # Windows scripts
│   │   ├── start-all-services.bat      # Main startup script
│   │   ├── start-services.bat          # SAM Local startup
│   │   ├── start-services-local.bat    # SAM Local variant
│   │   ├── test-order-service.bat      # Quick test
│   │   └── test-all-lambdas.bat        # Test all Lambdas
│   │
│   └── unix/                      # Mac/Linux scripts
│       ├── start-all-services.sh       # Main startup script
│       ├── start-services.sh           # SAM Local startup
│       ├── test-order-service.sh       # Quick test
│       ├── test-all-lambdas.sh         # Test all Lambdas
│       └── setup-scripts.sh            # Make scripts executable
│
├── order-service/
├── notification-service/
├── shipment-service/
└── inventory-service/
```

## Usage

### Simplest Way (Recommended)

From the `aws/` directory:

**Windows:**
```bash
start.bat
```

**Mac/Linux:**
```bash
chmod +x start.sh
./start.sh
```

### Direct Access

**Windows:**
```bash
scripts\windows\start-all-services.bat
```

**Mac/Linux:**
```bash
scripts/unix/start-all-services.sh
```

## Benefits of This Organization

✅ **Clear Separation** - Windows and Unix scripts in separate folders
✅ **Easy Discovery** - All scripts in one place
✅ **Simple Launchers** - Use `start.bat`/`start.sh` from root
✅ **Path Independence** - Scripts work from any location
✅ **Self-Documenting** - Folder names clearly indicate platform

## Script Highlights

### Windows Scripts (scripts/windows/)

- **start-all-services.bat** - Opens 4 CMD windows, one per service
- **test-order-service.bat** - Quick curl test of Order API
- Color-coded windows for easy identification

### Unix/Mac Scripts (scripts/unix/)

- **start-all-services.sh** - Opens 4 terminal windows
- **test-order-service.sh** - Quick curl test of Order API
- **setup-scripts.sh** - One-time setup for execute permissions
- Works with Terminal (macOS), gnome-terminal, xterm, konsole (Linux)

## Path Resolution

All scripts automatically resolve paths to the AWS root directory:

- Scripts use relative path navigation (`../..`)
- Work correctly from any location
- Reference services via `$AWS_DIR` or `%AWS_DIR%`

## Quick Reference

| Task | Windows | Mac/Linux |
|------|---------|-----------|
| **Start All** | `start.bat` | `./start.sh` |
| **Test API** | `test.bat` | `./test.sh` |
| **From scripts/** | `windows\start-all-services.bat` | `unix/start-all-services.sh` |
| **Make Executable** | N/A | `chmod +x start.sh test.sh` |

## Migration Notes

All existing scripts have been:
- ✅ Moved to appropriate platform folders
- ✅ Updated with correct path resolution
- ✅ Tested for compatibility
- ✅ Documented in [scripts/README.md](scripts/README.md)

Launcher scripts in root directory provide convenient access without needing to navigate to the scripts folder.

## See Also

- **[START-HERE.md](START-HERE.md)** - Quick start guide
- **[scripts/README.md](scripts/README.md)** - Detailed scripts documentation
- **[LOCAL-DEVELOPMENT.md](LOCAL-DEVELOPMENT.md)** - Local development guide
