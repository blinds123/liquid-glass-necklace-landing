#!/bin/bash
# verify-overlays.sh — Phase 6B Bubble Overlay Verification
# Run after bubble-overlay CLI to verify all overlays are valid and larger than source
# Usage: bash scripts/verify-overlays.sh [project-dir]
#
# Ground truth: product.config.template uses 25 testimonial overlays.
# Products are NEVER overlayed. Multirow reuses testimonial overlays 07-09.
# Exits 1 on any error

set -euo pipefail

PROJECT_DIR="${1:-.}"
PHASE6B_ERRORS=0
PHASE6B_WARNINGS=0

# Helper: verify an overlay file is valid and larger than its source
verify_overlay_file() {
  local overlay_file="$1"
  local source_file="$2"
  local label="$3"
  local min_overlay_size=102400  # 100KB — a real rendered overlay is always >100KB

  if [ ! -f "$overlay_file" ]; then
    echo "  FAIL [MISSING]   $label — overlay not found: $overlay_file"
    PHASE6B_ERRORS=$((PHASE6B_ERRORS + 1))
    return 1
  fi

  local overlay_size
  overlay_size=$(wc -c < "$overlay_file" | tr -d ' ')

  if [ "$overlay_size" -lt "$min_overlay_size" ]; then
    echo "  FAIL [TOO SMALL] $label — ${overlay_size} bytes (need >=100KB). Bubble rendering may have failed."
    PHASE6B_ERRORS=$((PHASE6B_ERRORS + 1))
    return 1
  fi

  if [ -f "$source_file" ]; then
    local source_size
    source_size=$(wc -c < "$source_file" | tr -d ' ')
    if [ "$overlay_size" -le "$source_size" ]; then
      echo "  FAIL [NOT BIGGER] $label — overlay (${overlay_size}B) <= source (${source_size}B). Bubble may not have been rendered."
      PHASE6B_ERRORS=$((PHASE6B_ERRORS + 1))
      return 1
    fi
    echo "  OK   ${overlay_size} bytes (source: ${source_size} bytes, +$((overlay_size - source_size))B)  $label"
  else
    echo "  OK   ${overlay_size} bytes (source not found for size comparison)  $label"
  fi

  return 0
}

echo ""
echo "============================================================"
echo "BUBBLE OVERLAY VERIFICATION"
echo "============================================================"

# Testimonial overlays (25 required, _ttbubble suffix)
# Used for: section 18 testimonials, secrets, FAQ image (optional), CTA banner,
#           slideshows, deep-scroll sections, and supporting image slots.
echo ""
echo "--- Testimonial overlays (need 25, _ttbubble suffix) ---"
TESTIMONIAL_OV_VALID=0
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  overlay="${PROJECT_DIR}/images/testimonials/overlayed/testimonial-${i}_ttbubble.webp"
  source="${PROJECT_DIR}/images/testimonials/testimonial-${i}.webp"
  if verify_overlay_file "$overlay" "$source" "testimonial-${i}_ttbubble.webp"; then
    TESTIMONIAL_OV_VALID=$((TESTIMONIAL_OV_VALID + 1))
  fi
done
[ "$TESTIMONIAL_OV_VALID" -lt 25 ] && echo "FATAL: Only ${TESTIMONIAL_OV_VALID}/25 valid testimonial overlays." && PHASE6B_ERRORS=$((PHASE6B_ERRORS + 1))

# Verify NO product overlays exist (they shouldn't — products are NEVER overlayed)
echo ""
echo "--- Checking for forbidden product overlays (should be 0) ---"
PRODUCT_OVERLAYS=$(find "${PROJECT_DIR}/images/product/overlayed" -name "product-*_ttbubble.webp" 2>/dev/null | wc -l | tr -d ' ')
if [ "$PRODUCT_OVERLAYS" -gt 0 ]; then
  echo "  WARN: Found ${PRODUCT_OVERLAYS} product overlay files — these are NOT used by the template."
  echo "  Product images are NEVER overlayed per product.config.template."
  PHASE6B_WARNINGS=$((PHASE6B_WARNINGS + 1))
else
  echo "  OK   No product overlays (correct — products are never overlayed)"
fi

# Check for stale _bubble.webp files (wrong suffix — must be _ttbubble)
echo ""
echo "--- Checking for stale _bubble.webp files (wrong suffix) ---"
OLD_BUBBLE_FILES=$(find "${PROJECT_DIR}/images" -name "*_bubble.webp" ! -name "*_ttbubble.webp" 2>/dev/null)
if [ -n "$OLD_BUBBLE_FILES" ]; then
  echo "  FAIL [WRONG SUFFIX] Found _bubble.webp files — must be _ttbubble.webp:"
  echo "$OLD_BUBBLE_FILES" | while read -r f; do echo "    $f"; done
  PHASE6B_ERRORS=$((PHASE6B_ERRORS + 1))
else
  echo "  OK   No stale _bubble.webp files found."
fi

# Verify product.config overlay path references
# Expected: 25 unique overlayed/ refs for the canonical testimonial grid.
echo ""
echo "--- Checking product.config overlay path references ---"
CONFIG_FILE="${PROJECT_DIR}/product.config"
if [ -f "$CONFIG_FILE" ]; then
  OVERLAY_REFS=$(grep -c 'overlayed/' "${CONFIG_FILE}" 2>/dev/null || echo "0")
  UNIQUE_OVERLAY_REFS=$(grep -oE 'testimonial-[0-9]+_ttbubble\.webp' "${CONFIG_FILE}" 2>/dev/null | sort -u | wc -l | tr -d ' ')
  echo "  Total overlayed/ refs in config: ${OVERLAY_REFS}"
  echo "  Unique overlay images referenced: ${UNIQUE_OVERLAY_REFS} (need 25)"
  if [ "$UNIQUE_OVERLAY_REFS" -lt 25 ]; then
    echo "  FAIL: Config only references ${UNIQUE_OVERLAY_REFS} unique overlays. Need 25."
    PHASE6B_ERRORS=$((PHASE6B_ERRORS + 1))
  else
    echo "  OK   All 25 unique overlay images referenced in config."
  fi
else
  echo "  SKIP: product.config not found — skipping overlay ref check"
fi

# FINAL SUMMARY
echo ""
echo "============================================================"
echo "OVERLAY VERIFICATION SUMMARY"
echo "  Testimonial overlays: ${TESTIMONIAL_OV_VALID}/25 valid"
echo "  Product overlays:     0 expected (products never overlayed)"
echo "  Errors:               ${PHASE6B_ERRORS}"
echo "  Warnings:             ${PHASE6B_WARNINGS}"
echo "============================================================"

if [ "$PHASE6B_ERRORS" -gt 0 ]; then
  echo ""
  echo "FATAL: Overlay verification failed with ${PHASE6B_ERRORS} error(s)."
  echo "Fix all errors before running build.sh."
  exit 1
fi

[ "$PHASE6B_WARNINGS" -gt 0 ] && echo "WARNING: ${PHASE6B_WARNINGS} warning(s) found. Review before continuing."

echo ""
echo "Overlay verification PASSED."
