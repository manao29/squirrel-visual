#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="$ROOT_DIR/squirrel-src/sources"
INC_DIR="$ROOT_DIR/include"
BASE_SQUIRREL="${BASE_SQUIRREL:-/Library/Input Methods/Squirrel.app}"
OUT_DIR="$ROOT_DIR/dist"
OUT_APP="$OUT_DIR/Squirrel.app"
TARGET_ARCH="${TARGET_ARCH:-arm64-apple-macosx13.0}"

if [ ! -d "$BASE_SQUIRREL" ]; then
  echo "ERROR: Official Squirrel.app not found at: $BASE_SQUIRREL" >&2
  echo "Please install official Squirrel first (or set BASE_SQUIRREL=/path/to/Squirrel.app)." >&2
  exit 1
fi

echo "==> [1/4] Building embedded RimeControl.app..."
bash "$ROOT_DIR/RimeControl/build.sh"

echo "==> [2/4] Assembling dist/Squirrel.app bundle..."
rm -rf "$OUT_APP"
mkdir -p "$OUT_DIR"
ditto "$BASE_SQUIRREL" "$OUT_APP"
rm -rf "$OUT_APP/Contents/_CodeSignature"
rm -rf "$OUT_APP/Contents/Frameworks/Sparkle.framework"
mkdir -p "$OUT_APP/Contents/Helpers"
ditto "$ROOT_DIR/RimeControl/RimeControl.app" "$OUT_APP/Contents/Helpers/RimeControl.app"

echo "==> [3/4] Compiling Squirrel 1.1.2 Swift sources with swiftc (Zero Xcode)..."
swiftc -O -swift-version 5 -parse-as-library -enable-bare-slash-regex \
  -target "$TARGET_ARCH" \
  -import-objc-header "$SRC_DIR/Squirrel-Bridging-Header.h" \
  -I "$INC_DIR" \
  -L "$OUT_APP/Contents/Frameworks" \
  -lrime.1 \
  -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
  -framework AppKit \
  -framework InputMethodKit \
  -framework UserNotifications \
  -framework Carbon \
  -framework Foundation \
  "$SRC_DIR"/BridgingFunctions.swift \
  "$SRC_DIR"/InputSource.swift \
  "$SRC_DIR"/MacOSKeyCodes.swift \
  "$SRC_DIR"/Main.swift \
  "$SRC_DIR"/SquirrelApplicationDelegate.swift \
  "$SRC_DIR"/SquirrelConfig.swift \
  "$SRC_DIR"/SquirrelInputController.swift \
  "$SRC_DIR"/SquirrelPanel.swift \
  "$SRC_DIR"/SquirrelTheme.swift \
  "$SRC_DIR"/SquirrelView.swift \
  -o "$OUT_APP/Contents/MacOS/Squirrel"

echo "==> [4/4] Ad-hoc signing & verifying..."
codesign --force --deep --sign - "$OUT_APP/Contents/Helpers/RimeControl.app"
codesign --force --deep --sign - "$OUT_APP"
codesign --verify --deep --strict "$OUT_APP"
otool -L "$OUT_APP/Contents/MacOS/Squirrel" | grep -E "librime|InputMethodKit"
"$OUT_APP/Contents/MacOS/Squirrel" --help >/dev/null

echo ""
echo "SUCCESS! Built custom Squirrel.app at:"
echo "  $OUT_APP"
