#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/.build/DerivedData}"
APP="$DERIVED_DATA/Build/Products/Debug/SpeakPad.app"

"$ROOT/Scripts/build.sh" Debug
codesign \
  --force \
  --deep \
  --sign - \
  --timestamp=none \
  --entitlements "$ROOT/Configuration/SpeakPad.entitlements" \
  "$APP"
open "$APP"
