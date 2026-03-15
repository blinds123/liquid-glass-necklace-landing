#!/bin/bash
# validate-manifest.sh — Validates images against MANIFEST.json
# Exit codes: 0 = pass, 1 = fail

set -euo pipefail

MANIFEST="MANIFEST.json"
ERRORS=0

echo "════════════════════════════════════════════"
echo "  MANIFEST VALIDATION"
echo "════════════════════════════════════════════"

# Check manifest exists
if [ ! -f "$MANIFEST" ]; then
  echo "FATAL: $MANIFEST not found. Run: ./generate-manifest.sh"
  exit 1
fi

echo "Reading $MANIFEST..."

# Validate JSON syntax
if ! python3 -c "import json; json.load(open('$MANIFEST'))" 2>/dev/null; then
  echo "FATAL: $MANIFEST is not valid JSON"
  exit 1
fi

echo "✓ Manifest is valid JSON"

# Extract required images from manifest using python
REQUIRED_IMAGES=$(python3 -c "
import json
with open('$MANIFEST') as f:
    manifest = json.load(f)
for img in manifest.get('required_images', []):
    print(img)
" 2>/dev/null || echo "")

if [ -z "$REQUIRED_IMAGES" ]; then
  echo "FATAL: No required_images found in manifest"
  exit 1
fi

echo ""
echo "=== CHECKING REQUIRED IMAGES ==="

# Check each required image exists
while IFS= read -r img_path; do
  if [ -z "$img_path" ]; then continue; fi
  if [ -f "$img_path" ]; then
    echo "  ✓ $img_path"
  else
    echo "  ✗ MISSING: $img_path"
    ERRORS=$((ERRORS + 1))
  fi
done <<< "$REQUIRED_IMAGES"

echo ""
echo "=== CHECKING FORBIDDEN FILES ==="

# Check for forbidden patterns (avatars, config JSONs in image dirs)
FORBIDDEN_DIRS=("images/testimonials" "images/product" "images/founder")

for dir in "${FORBIDDEN_DIRS[@]}"; do
  if [ -d "$dir" ]; then
    # Check for avatar files
    AVATARS=$(find "$dir" -maxdepth 1 -type f -iname "*avatar*" 2>/dev/null || true)
    if [ -n "$AVATARS" ]; then
      echo "  ✗ Forbidden avatar files in $dir:"
      echo "$AVATARS" | while read -r f; do echo "    - $f"; done
      ERRORS=$((ERRORS + 1))
    fi
    
    # Check for config JSONs (but not in overlayed subdirs)
    CONFIGS=$(find "$dir" -maxdepth 1 -type f -name "*.json" 2>/dev/null || true)
    if [ -n "$CONFIGS" ]; then
      echo "  ✗ Forbidden config files in $dir:"
      echo "$CONFIGS" | while read -r f; do echo "    - $f"; done
      ERRORS=$((ERRORS + 1))
    fi
  fi
done

echo ""
echo "=== CHECKING NAMING CONVENTIONS ==="

# Check overlay files use _ttbubble.webp suffix
OVERLAYS=$(find images -type f -name "*_ttbubble.webp" 2>/dev/null || true)
if [ -n "$OVERLAYS" ]; then
  echo "  ✓ Found $(echo "$OVERLAYS" | wc -l | tr -d ' ') overlay files with _ttbubble.webp suffix"
fi

# Check product files use product-NN.webp (products are NEVER overlayed)
PRODUCT_FILES=$(find images/product -maxdepth 1 -type f -name "product-*.webp" 2>/dev/null || true)
if [ -n "$PRODUCT_FILES" ]; then
  BAD_NAMING=$(echo "$PRODUCT_FILES" | grep -vE "product-0[1-6]\.webp$|bundle-01\.webp$|orderbump-01\.webp$|comparison-01\.webp$" || true)
  if [ -n "$BAD_NAMING" ]; then
    echo "  ✗ Improperly named product files:"
    echo "$BAD_NAMING" | while read -r f; do echo "    - $f"; done
    ERRORS=$((ERRORS + 1))
  else
    echo "  ✓ Product images follow naming convention (product-01.webp, bundle-01.webp, orderbump-01.webp, comparison-01.webp)"
  fi
fi

echo ""
echo "════════════════════════════════════════════"

if [ $ERRORS -gt 0 ]; then
  echo "  VALIDATION FAILED: $ERRORS error(s)"
  echo "════════════════════════════════════════════"
  exit 1
else
  echo "  VALIDATION PASSED"
  echo "════════════════════════════════════════════"
  exit 0
fi
