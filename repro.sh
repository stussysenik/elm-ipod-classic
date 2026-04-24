#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

mkdir -p dist

echo "==> Building Elm app..."
npx elm make src/Main.elm --output=dist/elm.js --optimize

echo "==> Verifying build artifact..."
if [ ! -f "dist/elm.js" ]; then
    echo "ERROR: dist/elm.js not found after build."
    exit 1
fi

SIZE=$(stat -f%z "dist/elm.js" 2>/dev/null || stat -c%s "dist/elm.js" 2>/dev/null || echo "0")
if [ "$SIZE" -lt 1000 ]; then
    echo "ERROR: dist/elm.js is suspiciously small ($SIZE bytes)."
    exit 1
fi

echo "==> Build OK ($SIZE bytes)"
echo "==> repro.sh passed"
exit 0
