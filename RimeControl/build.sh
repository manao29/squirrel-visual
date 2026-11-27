#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$ROOT_DIR/RimeControl.app"
CONTENTS="$APP_DIR/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

rm -rf "$APP_DIR"
mkdir -p "$MACOS" "$RESOURCES"

cp "$ROOT_DIR/Scripts/rime_config_bridge.rb" "$RESOURCES/rime_config_bridge.rb"
chmod +x "$RESOURCES/rime_config_bridge.rb"
if [ -f "$ROOT_DIR/Scripts/preset_themes_defaults.json" ]; then
  cp "$ROOT_DIR/Scripts/preset_themes_defaults.json" "$RESOURCES/preset_themes_defaults.json"
fi

cat > "$CONTENTS/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleExecutable</key>
    <string>RimeControl</string>
    <key>CFBundleIdentifier</key>
    <string>local.rime.RimeControl</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>RimeControl</string>
    <key>CFBundleDisplayName</key>
    <string>鼠须管配置中心</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

swiftc -O -swift-version 5 \
  -framework AppKit \
  -framework SwiftUI \
  -framework Foundation \
  "$ROOT_DIR/Sources/Localization.swift" \
  "$ROOT_DIR/Sources/Models.swift" \
  "$ROOT_DIR/Sources/ConfigStore.swift" \
  "$ROOT_DIR/Sources/SettingsView.swift" \
  "$ROOT_DIR/Sources/main.swift" \
  -o "$MACOS/RimeControl"

codesign --force --deep --sign - "$APP_DIR"
echo "Built successfully: $APP_DIR"
