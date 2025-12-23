#!/bin/bash

echo "🔨 Building AppMatrix..."

APP_NAME="AppMatrix"
BUILD_DIR="build"
APP_PATH="$BUILD_DIR/$APP_NAME.app"

# Clean and create build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Compile with all frameworks
swiftc AppMatrixApp.swift \
    -parse-as-library \
    -o "$BUILD_DIR/$APP_NAME" \
    -framework SwiftUI \
    -framework AppKit \
    -sdk /Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk \
    -target arm64-apple-macosx14.0

if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

# Create app bundle
mkdir -p "$APP_PATH/Contents/MacOS"
mkdir -p "$APP_PATH/Contents/Resources"
mv "$BUILD_DIR/$APP_NAME" "$APP_PATH/Contents/MacOS/$APP_NAME"

# Create Info.plist
cat > "$APP_PATH/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>AppMatrix</string>
    <key>CFBundleIdentifier</key>
    <string>com.appforge.AppMatrix</string>
    <key>CFBundleName</key>
    <string>AppMatrix</string>
    <key>CFBundleDisplayName</key>
    <string>AppMatrix</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

chmod +x "$APP_PATH/Contents/MacOS/$APP_NAME"

# Ad-hoc sign
codesign --force --deep --sign - "$APP_PATH" 2>/dev/null

echo "✅ Build complete!"
echo "📦 Location: $APP_PATH"
echo "🚀 Launching..."

open "$APP_PATH"
