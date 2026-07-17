#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
APP_NAME="AgentPetBreak"
BUNDLE_ID="com.agentpetstudio.AgentPetBreak"
MIN_SYSTEM_VERSION="13.0"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BINARY="$APP_MACOS/$APP_NAME"
INFO_PLIST="$APP_CONTENTS/Info.plist"

cd "$ROOT_DIR"
pkill -x "$APP_NAME" >/dev/null 2>&1 || true

mkdir -p "$ROOT_DIR/.build/module-cache"
export CLANG_MODULE_CACHE_PATH="$ROOT_DIR/.build/module-cache"

RESOURCE_BUNDLE=""
if swift build; then
  BIN_DIR="$(swift build --show-bin-path)"
  BUILD_BINARY="$BIN_DIR/$APP_NAME"
  RESOURCE_BUNDLE="$(find "$BIN_DIR" -maxdepth 1 -type d -name '*AgentPetBreak*.bundle' -print -quit)"
else
  echo "SwiftPM manifest failed; using the local swiftc fallback." >&2
  DIRECT_DIR="$ROOT_DIR/.build/direct"
  mkdir -p "$DIRECT_DIR"
  BUILD_BINARY="$DIRECT_DIR/$APP_NAME"

  SOURCE_FILES=()
  while IFS= read -r source_file; do
    SOURCE_FILES+=("$source_file")
  done < <(find "$ROOT_DIR/Sources/AgentPetBreakCore" "$ROOT_DIR/Sources/AgentPetBreak" -name '*.swift' -print | sort)

  compile_direct() {
    local sdk_path="$1"
    local architecture
    architecture="$(uname -m)"
    swiftc \
      -sdk "$sdk_path" \
      -target "$architecture-apple-macosx13.0" \
      -framework AppKit \
      "${SOURCE_FILES[@]}" \
      -o "$BUILD_BINARY"
  }

  DEFAULT_SDK="$(xcrun --sdk macosx --show-sdk-path)"
  if ! compile_direct "$DEFAULT_SDK"; then
    COMPATIBLE_SDK="/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk"
    if [[ ! -d "$COMPATIBLE_SDK" ]]; then
      echo "No compatible macOS SDK found for the swiftc fallback." >&2
      exit 1
    fi
    compile_direct "$COMPATIBLE_SDK"
  fi
fi

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_MACOS" "$APP_RESOURCES"
cp "$BUILD_BINARY" "$APP_BINARY"
chmod +x "$APP_BINARY"
cp "$ROOT_DIR/Sources/AgentPetBreak/Resources/spritesheet.webp" "$APP_RESOURCES/spritesheet.webp"

if [[ -n "$RESOURCE_BUNDLE" ]]; then
  cp -R "$RESOURCE_BUNDLE" "$APP_BUNDLE/"
  cp -R "$RESOURCE_BUNDLE" "$APP_RESOURCES/"
fi

cat >"$INFO_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleName</key>
  <string>腊月弟弟休息提醒</string>
  <key>CFBundleDisplayName</key>
  <string>腊月弟弟休息提醒</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSMinimumSystemVersion</key>
  <string>$MIN_SYSTEM_VERSION</string>
  <key>LSUIElement</key>
  <true/>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

open_app() {
  /usr/bin/open -n "$APP_BUNDLE"
}

case "$MODE" in
  run)
    open_app
    ;;
  --build-only|build)
    echo "$APP_BUNDLE"
    ;;
  --debug|debug)
    lldb -- "$APP_BINARY"
    ;;
  --logs|logs)
    open_app
    /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
    ;;
  --telemetry|telemetry)
    open_app
    /usr/bin/log stream --info --style compact --predicate "subsystem == \"$BUNDLE_ID\""
    ;;
  --verify|verify)
    open_app
    sleep 2
    pgrep -x "$APP_NAME" >/dev/null
    ;;
  *)
    echo "usage: $0 [run|build|--debug|--logs|--telemetry|--verify]" >&2
    exit 2
    ;;
esac
