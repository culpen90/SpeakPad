#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/.build/DerivedData}"
APP="$DERIVED_DATA/Build/Products/Release/SpeakPad.app"
DESTINATION="$HOME/Applications/SpeakPad.app"

"$ROOT/Scripts/build.sh" Release
codesign \
  --force \
  --deep \
  --sign - \
  --timestamp=none \
  --entitlements "$ROOT/Configuration/SpeakPad.entitlements" \
  "$APP"
mkdir -p "$HOME/Applications"
rm -rf "$DESTINATION"
ditto "$APP" "$DESTINATION"
open "$DESTINATION"

echo "Installed SpeakPad at $DESTINATION"
