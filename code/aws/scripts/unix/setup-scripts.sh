#!/bin/bash
# Make all shell scripts executable

echo "Making shell scripts executable..."

chmod +x start-services.sh
chmod +x test-order-service.sh
chmod +x test-all-lambdas.sh
chmod +x setup-scripts.sh

echo "Done! All shell scripts are now executable."
echo ""
echo "You can now run:"
echo "  ./start-services.sh       - Start all services"
echo "  ./test-order-service.sh   - Test order service"
echo "  ./test-all-lambdas.sh     - Test all lambda functions"
