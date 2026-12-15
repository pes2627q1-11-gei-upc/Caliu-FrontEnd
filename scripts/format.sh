#!/usr/bin/env sh
# Formats lib/ and test/ like CI.
# Usage: ./scripts/format.sh
# Optional: ./scripts/format.sh --check
set -e
cd "$(dirname "$0")/.."

if [ "${1:-}" = '--check' ]; then
  dart format --output=none --set-exit-if-changed lib test
else
  dart format lib test
fi
