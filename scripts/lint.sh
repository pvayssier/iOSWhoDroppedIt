#!/usr/bin/env bash
# Runs SwiftLint with the repository configuration, like the CI.
# Usage: ./scripts/lint.sh
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v swiftlint >/dev/null 2>&1; then
  echo "SwiftLint is not installed. Run: brew install swiftlint" >&2
  exit 1
fi

swiftlint lint --strict
