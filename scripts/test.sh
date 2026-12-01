#!/usr/bin/env bash
# Runs the package unit tests on an iOS simulator, like the CI.
# Usage: ./scripts/test.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UDID="$("$ROOT/scripts/pick-simulator.sh")"
echo "Simulator: $UDID"

cd "$ROOT/Modules"
xcodebuild test \
  -scheme AllTests \
  -destination "id=$UDID" \
  CODE_SIGNING_ALLOWED=NO \
  | { command -v xcbeautify >/dev/null 2>&1 && xcbeautify || cat; }
