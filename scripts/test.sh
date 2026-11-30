#!/usr/bin/env bash
# Runs the package unit tests on an iOS simulator, like the CI.
# Usage: ./scripts/test.sh
set -euo pipefail

cd "$(dirname "$0")/../Modules"

# Picks an available iPhone on the newest iOS runtime.
UDID=$(xcrun simctl list devices available --json | python3 -c '
import json, sys, re
data = json.load(sys.stdin)["devices"]
def ver(rt):
    m = re.search(r"iOS-(\d+)-(\d+)", rt)
    return (int(m.group(1)), int(m.group(2))) if m else (0, 0)
best, bestv = "", (-1, -1)
for rt, devs in data.items():
    if "iOS" not in rt:
        continue
    v = ver(rt)
    for d in devs:
        if d.get("isAvailable") and d["name"].startswith("iPhone") and v > bestv:
            bestv, best = v, d["udid"]
print(best)
')

if [ -z "$UDID" ]; then
  echo "No iOS simulator available." >&2
  exit 1
fi

echo "Simulator: $UDID"
xcodebuild test \
  -scheme AllTests \
  -destination "id=$UDID" \
  CODE_SIGNING_ALLOWED=NO \
  | { command -v xcbeautify >/dev/null 2>&1 && xcbeautify || cat; }
