#!/bin/bash
# validate-interactive.sh — Browser-backed QA tests
# MUST PASS before deploy

set -euo pipefail

cd "$(dirname "$0")"

if [ ! -f "index.html" ]; then
  echo "❌ FAIL: index.html not found"
  exit 1
fi

echo "=== INTERACTIVE QA TESTS ==="
echo "Running Playwright browser checks against local build"
echo ""

node ./scripts/browser-qa.mjs
