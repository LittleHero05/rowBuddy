#!/bin/bash
# Builds RowBuddy in release mode and wraps it into build/RowBuddy.app
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release
BIN="$(swift build -c release --show-bin-path)/RowBuddy"

APP="build/RowBuddy.app"

# Quit a running copy so the next `open` launches the new build.
if pgrep -x RowBuddy >/dev/null; then
  osascript -e 'quit app id "com.rowbuddy.app"' >/dev/null 2>&1 || pkill -x RowBuddy || true
  sleep 1
fi
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/RowBuddy"
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP" >/dev/null 2>&1 || true

echo "Built $APP"
