#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIGURATION="${1:-Debug}"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/.build/DerivedData}"
ARCHITECTURE="$(uname -m)"

if command -v xcodegen >/dev/null 2>&1; then
  (cd "$ROOT" && xcodegen generate)
elif [[ ! -d "$ROOT/SpeakPad.xcodeproj" ]]; then
  echo "XcodeGen is required to create SpeakPad.xcodeproj." >&2
  echo "Install it with: brew install xcodegen" >&2
  exit 1
fi

xcodebuild \
  -project "$ROOT/SpeakPad.xcodeproj" \
  -scheme SpeakPad \
  -configuration "$CONFIGURATION" \
  -destination "platform=macOS,arch=$ARCHITECTURE" \
  -derivedDataPath "$DERIVED_DATA" \
  build \
  CODE_SIGNING_ALLOWED=NO
