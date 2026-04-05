#!/bin/bash

# Build Monitor Script for Flutter App
# This script monitors the build process and provides solutions for common issues

echo "🚀 Flutter Build Monitor Started"
echo "=================================="

# Function to check for common build issues
check_build_issues() {
    echo "🔍 Checking for common build issues..."
    
    # Check if build directory exists and has proper permissions
    if [ -d "build" ]; then
        echo "✅ Build directory exists"
    else
        echo "❌ Build directory missing"
        return 1
    fi
    
    # Check for notification resource issues
    if [ -d "build/app/intermediates/merged-not-compiled-resources/release/layout-v21" ]; then
        if [ -f "build/app/intermediates/merged-not-compiled-resources/release/layout-v21/notification_action.xml" ]; then
            echo "✅ Notification resources found in layout-v21"
        fi
        
        if [ ! -f "build/app/intermediates/merged-not-compiled-resources/release/layout/notification_action.xml" ]; then
            echo "⚠️  notification_action.xml missing from base layout directory"
            echo "   This is normal - the file exists in layout-v21 for API 21+ devices"
        fi
    fi
    
    # Check Flutter and Gradle versions
    echo "📱 Flutter version:"
    flutter --version | head -1
    
    echo "🔧 Gradle wrapper version:"
    if [ -f "android/gradlew" ]; then
        cd android && ./gradlew --version | grep "Gradle" | head -1 && cd ..
    fi
    
    return 0
}

# Function to clean and rebuild
clean_and_rebuild() {
    echo "🧹 Cleaning project..."
    flutter clean
    
    echo "📦 Getting dependencies..."
    flutter pub get
    
    echo "🏗️  Building app bundle..."
    flutter build appbundle
}

# Function to monitor build process
monitor_build() {
    echo "👀 Monitoring build process..."
    
    # Check if the build was successful
    if [ -f "build/app/outputs/bundle/release/app-release.aab" ]; then
        local file_size=$(ls -lh build/app/outputs/bundle/release/app-release.aab | awk '{print $5}')
        echo "✅ Build successful! App bundle created: $file_size"
        echo "📍 Location: build/app/outputs/bundle/release/app-release.aab"
        return 0
    else
        echo "❌ Build failed - app bundle not found"
        return 1
    fi
}

# Function to handle specific errors
handle_resource_error() {
    echo "🔧 Handling resource merge error..."
    echo "   This error typically occurs when Android resource merger"
    echo "   cannot locate notification_action.xml in the base layout directory."
    echo "   Solution: Clean the project and rebuild."
    
    clean_and_rebuild
}

# Main monitoring loop
main() {
    case "${1:-check}" in
        "check")
            check_build_issues
            monitor_build
            ;;
        "clean")
            clean_and_rebuild
            monitor_build
            ;;
        "resource-error")
            handle_resource_error
            ;;
        "help")
            echo "Usage: $0 [check|clean|resource-error|help]"
            echo "  check         - Check build status and common issues"
            echo "  clean         - Clean and rebuild the project"
            echo "  resource-error - Handle resource merge errors"
            echo "  help          - Show this help message"
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use '$0 help' for usage information"
            ;;
    esac
}

# Run the main function with all arguments
main "$@"
