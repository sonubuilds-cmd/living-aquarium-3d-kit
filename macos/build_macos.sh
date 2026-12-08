#!/usr/bin/env bash
set -euo pipefail

APP_NAME="LivingAquarium.app"
OUT_DIR="build"
STAGE_DIR="$OUT_DIR/dmg-stage"
APP_DIR="$STAGE_DIR/$APP_NAME"

rm -rf "$OUT_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

echo "Compiling LivingAquarium for macOS..."
swiftc -O -parse-as-library -framework Cocoa -framework WebKit main.swift -o "$APP_DIR/Contents/MacOS/LivingAquarium"

cp Info.plist "$APP_DIR/Contents/Info.plist"
cp ../shared/Aquarium_Wallpaper.html "$APP_DIR/Contents/Resources/Aquarium_Wallpaper.html"

# Add Applications shortcut inside DMG for effortless drag-to-install
ln -s /Applications "$STAGE_DIR/Applications"

echo "Creating drag-to-Applications DMG..."
hdiutil create -volname "Living Aquarium" -srcfolder "$STAGE_DIR" -ov -format UDZO "$OUT_DIR/LivingAquarium-macOS.dmg"

echo "Done! Built $OUT_DIR/LivingAquarium-macOS.dmg"
