@echo off
REM Launcher for Windows - Starts all microservices
REM This script runs the main startup script from scripts/windows folder

call "%~dp0scripts\windows\start-all-services.bat"
