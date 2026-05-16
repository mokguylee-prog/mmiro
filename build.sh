#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PARENT_DIR="$(dirname "$PROJECT_DIR")"
APP_NAME="mmiro"
APP_DEST="$PARENT_DIR/${APP_NAME}.app"

cd "$PROJECT_DIR"

# 앱 번들 조립 후 상위 폴더로 복사
make_app() {
  local binary="$1"
  local tmp="/tmp/${APP_NAME}.app"

  rm -rf "$tmp"
  mkdir -p "$tmp/Contents/MacOS" "$tmp/Contents/Resources"
  cp "$binary" "$tmp/Contents/MacOS/$APP_NAME"

  cat > "$tmp/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>mmiro</string>
    <key>CFBundleIdentifier</key><string>com.mmiro.app</string>
    <key>CFBundleName</key><string>mmiro</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSPrincipalClass</key><string>NSApplication</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

  rm -rf "$APP_DEST"
  cp -R "$tmp" "$APP_DEST"
  echo ">>> App bundle: $APP_DEST"
}

MODE="${1:-debug}"

case "$MODE" in
  debug)
    echo ">>> Building (debug)..."
    swift build
    make_app ".build/debug/$APP_NAME"
    ;;
  release)
    echo ">>> Building (release)..."
    swift build -c release
    make_app ".build/release/$APP_NAME"
    ;;
  run)
    echo ">>> Building (debug)..."
    swift build
    make_app ".build/debug/$APP_NAME"
    echo ">>> Launching..."
    open -F "$APP_DEST"
    ;;
  xcode)
    echo ">>> Opening in Xcode..."
    open Package.swift
    ;;
  clean)
    echo ">>> Cleaning build artifacts..."
    swift package clean
    rm -rf "$APP_DEST"
    echo ">>> Done"
    ;;
  *)
    echo "Usage: $0 [debug|release|run|xcode|clean]"
    echo "  debug   - build (debug) + copy app to $(dirname "$PROJECT_DIR")"
    echo "  release - build (release) + copy app"
    echo "  run     - build + copy app + launch"
    echo "  xcode   - open Package.swift in Xcode"
    echo "  clean   - swift package clean + remove app bundle"
    exit 1
    ;;
esac
