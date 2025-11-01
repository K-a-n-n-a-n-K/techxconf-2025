#!/bin/bash
# Launcher for Mac/Linux - Starts all microservices
# This script runs the main startup script from scripts/unix folder

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
bash "$SCRIPT_DIR/scripts/unix/start-all-services.sh"
