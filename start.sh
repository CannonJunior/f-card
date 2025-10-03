#!/bin/bash

# F-Card Engine Launch Script
# Provides easy launch options for Web, Desktop (Linux), and Android

set -e

echo "=========================================="
echo "  F-Card Engine - Launch Script"
echo "=========================================="
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "ERROR: Flutter is not installed or not in PATH"
    echo ""
    echo "To install Flutter:"
    echo "  1. Install via snap: sudo snap install flutter --classic"
    echo "  2. Or download from: https://docs.flutter.dev/get-started/install"
    echo ""
    exit 1
fi

echo "Flutter version:"
flutter --version
echo ""

# Function to check if dependencies are installed
check_dependencies() {
    if [ ! -d ".dart_tool" ]; then
        echo "Installing dependencies..."
        flutter pub get
        echo ""
    fi
}

# Function to show menu
show_menu() {
    echo "Select platform to launch:"
    echo "  1) Web (Chrome)"
    echo "  2) Desktop (Linux)"
    echo "  3) Android (device/emulator)"
    echo "  4) List available devices"
    echo "  5) Install dependencies only"
    echo "  6) Clean and rebuild"
    echo "  q) Quit"
    echo ""
    read -p "Enter your choice: " choice
    echo ""
}

# Function to launch web
launch_web() {
    echo "Launching on Web (Chrome)..."
    echo "NOTE: Web support must be enabled. Run 'flutter config --enable-web' if needed."
    flutter run -d chrome
}

# Function to launch desktop
launch_desktop() {
    echo "Launching on Linux Desktop..."
    echo "NOTE: Linux desktop support must be enabled. Run 'flutter config --enable-linux-desktop' if needed."
    flutter run -d linux
}

# Function to launch android
launch_android() {
    echo "Available Android devices:"
    flutter devices | grep android || echo "No Android devices found"
    echo ""

    # Check if any Android device is available
    if flutter devices | grep -q android; then
        echo "Launching on Android..."
        flutter run -d android
    else
        echo "ERROR: No Android device or emulator detected"
        echo ""
        echo "To use an Android device:"
        echo "  1. Connect a physical device with USB debugging enabled"
        echo "  2. Or start an Android emulator"
        echo ""
    fi
}

# Function to list devices
list_devices() {
    echo "Available devices:"
    flutter devices
    echo ""
}

# Function to install dependencies
install_dependencies() {
    echo "Installing dependencies..."
    flutter pub get
    echo ""
    echo "Dependencies installed successfully!"
    echo ""
}

# Function to clean and rebuild
clean_rebuild() {
    echo "Cleaning project..."
    flutter clean
    echo ""
    echo "Getting dependencies..."
    flutter pub get
    echo ""
    echo "Clean and rebuild complete!"
    echo ""
}

# Main script logic
check_dependencies

# If argument provided, use it directly
if [ $# -gt 0 ]; then
    case "$1" in
        web|chrome)
            launch_web
            ;;
        desktop|linux)
            launch_desktop
            ;;
        android)
            launch_android
            ;;
        devices)
            list_devices
            ;;
        install|deps)
            install_dependencies
            ;;
        clean)
            clean_rebuild
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [web|desktop|android|devices|install|clean]"
            exit 1
            ;;
    esac
    exit 0
fi

# Interactive menu
while true; do
    show_menu
    case $choice in
        1)
            launch_web
            break
            ;;
        2)
            launch_desktop
            break
            ;;
        3)
            launch_android
            break
            ;;
        4)
            list_devices
            ;;
        5)
            install_dependencies
            ;;
        6)
            clean_rebuild
            ;;
        q|Q)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid choice. Please try again."
            echo ""
            ;;
    esac
done
