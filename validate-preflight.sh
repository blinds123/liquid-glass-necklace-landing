#!/bin/bash
# validate-preflight.sh — Pre-build validation
# Checks images, config, and sections before build
set -euo pipefail

echo "════════════════════════════════════════════"

normalize_count() {
  printf '%s\n' "${1:-0}" | head -n1 | tr -d ' '
}
echo "  PREFLIGHT VALIDATION"
echo "════════════════════════════════════════════"

ERRORS=0
WARNINGS=0

# ── Check product.config exists ──────────────────────────────────────────────
echo ""
echo "--- Config Check ---"
if [ ! -f "product.config" ]; then
  echo "  FATAL: product.config not found"
  echo "  Run: cp product.config.template product.config"
  exit 1
fi

# Count filled variables (non-empty, non-comment lines with values)
TOTAL_VARS=$(grep -cE '^[A-Z_]+="[^"]' product.config || true)
TOTAL_VARS=$(normalize_count "$TOTAL_VARS")
EMPTY_VARS=$(grep -cE '^[A-Z_]+=""' product.config || true)
EMPTY_VARS=$(normalize_count "$EMPTY_VARS")
echo "  Filled variables: $TOTAL_VARS"
echo "  Empty variables: $EMPTY_VARS"

if [ "$TOTAL_VARS" -lt 50 ]; then
  echo "  FAIL: Only $TOTAL_VARS filled variables (need >= 50)"
  ERRORS=$((ERRORS + 1))
else
  echo "  PASS: $TOTAL_VARS filled variables"
fi

# ── Check sections ───────────────────────────────────────────────────────────
echo ""
echo "--- Section Check ---"
REQUIRED_SECTIONS=(
  "sections/01-head.html"
  "sections/02-body-start.html"
  "sections/03-header.html"
  "sections/04-cart-drawer.html"
  "sections/05-main-product.html"
  "sections/06-bridge-comparison.html"
  "sections/07-bridge-headline.html"
  "sections/08-features-3-fibs.html"
  "sections/08b-interstitial-1.html"
  "sections/08b-testimonial-strip.html"
  "sections/09-founder-story.html"
  "sections/10-secret-1.html"
  "sections/11-secret-2.html"
  "sections/12-secret-3.html"
  "sections/13-awards-carousel.html"
  "sections/14-faq.html"
  "sections/14b-faq-image.html"
  "sections/15-custom-reviews.html"
  "sections/15a-deep-scroll-viral.html"
  "sections/15b-deep-scroll-matrix.html"
  "sections/16-deep-scroll-guarantee.html"
  "sections/17-logos.html"
  "sections/18-testimonials.html"
  "sections/19-closer-logic.html"
  "sections/19-multirow-2.html"
  "sections/20-cta-banner.html"
  "sections/21-pre-footer.html"
  "sections/22-footer.html"
  "sections/23-scripts.html"
)

SECTION_COUNT=0
for section in "${REQUIRED_SECTIONS[@]}"; do
  if [ -f "$section" ]; then
    SECTION_COUNT=$((SECTION_COUNT + 1))
  else
    echo "  MISSING: $section"
    ERRORS=$((ERRORS + 1))
  fi
done
echo "  Sections found: $SECTION_COUNT / ${#REQUIRED_SECTIONS[@]}"

# ── Check images ─────────────────────────────────────────────────────────────
echo ""
echo "--- Image Check ---"
IMG_FOUND=0
IMG_MISSING=0

check_image() {
  if [ -f "$1" ]; then
    IMG_FOUND=$((IMG_FOUND + 1))
  else
    echo "  MISSING: $1"
    IMG_MISSING=$((IMG_MISSING + 1))
  fi
}

# Product images — 6 raw (NEVER overlayed)
for i in 01 02 03 04 05 06; do
  check_image "images/product/product-${i}.webp"
done

# Special product images
check_image "images/product/comparison-01.webp"
check_image "images/product/orderbump-01.webp"
check_image "images/product/bundle-01.webp"

# Awards (5) — also used as founder image (awards-1.webp)
for i in 1 2 3 4 5; do
  check_image "images/awards/awards-${i}.webp"
done

# Testimonial raw images (25)
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  check_image "images/testimonials/testimonial-${i}.webp"
done

# Testimonial overlays (25) — section 18 and deep-scroll sections all rely on these.
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  check_image "images/testimonials/overlayed/testimonial-${i}_ttbubble.webp"
done

echo "  Images found: $IMG_FOUND"
echo "  Images missing: $IMG_MISSING"

if [ $IMG_MISSING -gt 0 ]; then
  ERRORS=$((ERRORS + $IMG_MISSING))
fi

# ── Summary ──────────────────────────────────────────────────────────────────
echo ""
echo "════════════════════════════════════════════"
if [ $ERRORS -gt 0 ]; then
  echo "  PREFLIGHT FAILED: $ERRORS error(s)"
  echo "  Fix all errors before running build.sh"
  exit 1
else
  echo "  PREFLIGHT PASSED"
  echo "  Ready to run: ./build.sh"
fi
echo "════════════════════════════════════════════"
