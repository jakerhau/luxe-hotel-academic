#!/bin/bash
# ============================================
# LUXE GUEST APP - Android Build Script
# ============================================

set -e

echo "======================================"
echo "LUXE GUEST APP - Android Build"
echo "======================================"

# Clean previous builds
echo "Cleaning previous builds..."
flutter clean

# Get dependencies
echo "Getting dependencies..."
flutter pub get

# Build APK (Release)
echo "Building Android APK (Release)..."
flutter build apk --release --split-per-abi

# Copy outputs
echo "Copying build outputs..."
cp -r build/app/outputs/flutter-apk/*.apk /output/ 2>/dev/null || echo "No APK found"
cp -r build/app/outputs/bundle/release/*.aab /output/ 2>/dev/null || echo "No AAB found"

echo "======================================"
echo "Build completed successfully!"
echo "Outputs available in /output directory"
echo "======================================"

# List outputs
ls -lh /output/
