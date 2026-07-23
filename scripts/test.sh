#!/usr/bin/env bash
# Lance les tests unitaires du package sur un simulateur iOS — identique à la CI.
# Usage : ./scripts/test.sh
set -euo pipefail

cd "$(dirname "$0")/../Modules"

# Sélectionne un iPhone dispo sur le runtime iOS le plus récent (comme la CI).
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
  echo "Aucun simulateur iOS disponible." >&2
  exit 1
fi

echo "Simulateur : $UDID"
xcodebuild test \
  -scheme CoreTests \
  -destination "id=$UDID" \
  CODE_SIGNING_ALLOWED=NO \
  | { command -v xcbeautify >/dev/null 2>&1 && xcbeautify || cat; }
