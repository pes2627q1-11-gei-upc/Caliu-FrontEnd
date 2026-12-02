#!/usr/bin/env sh
# Formata lib/ i test/ com la CI.
# Ús: ./scripts/format.sh
# Opcional: ./scripts/format.sh --check
set -e
cd "$(dirname "$0")/.."

if [ "${1:-}" = '--check' ]; then
  dart format --output=none --set-exit-if-changed lib test
else
  dart format lib test
fi
