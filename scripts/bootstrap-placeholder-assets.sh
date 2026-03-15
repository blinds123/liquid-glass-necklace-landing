#!/bin/bash
# Creates a complete placeholder asset pack so the canonical Teddy template
# can execute from a clean checkout before real generated assets are added.
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p images/product images/product/overlayed images/testimonials images/testimonials/overlayed images/universal-assets

copy_if_missing() {
  local source="$1"
  local target="$2"

  if [ ! -f "$target" ]; then
    cp "$source" "$target"
  fi
}

PRODUCT_FALLBACK="images/awards/awards-1.webp"
TESTIMONIAL_FALLBACK="images/founder/founder-1.webp"
SPECIAL_FALLBACK="images/awards/awards-2.webp"
SIZE_CHART_FALLBACK="images/awards/awards-5.webp"

for i in 01 02 03 04 05 06; do
  copy_if_missing "$PRODUCT_FALLBACK" "images/product/product-${i}.webp"
  copy_if_missing "$TESTIMONIAL_FALLBACK" "images/product/overlayed/product-${i}_ttbubble.webp"
done

copy_if_missing "$PRODUCT_FALLBACK" "images/product/single-01.webp"
copy_if_missing "$SPECIAL_FALLBACK" "images/product/comparison-01.webp"
copy_if_missing "$SPECIAL_FALLBACK" "images/product/orderbump-01.webp"
copy_if_missing "$SPECIAL_FALLBACK" "images/product/bundle-01.webp"
copy_if_missing "$PRODUCT_FALLBACK" "images/logo.png"
copy_if_missing "$PRODUCT_FALLBACK" "images/og-image.jpg"

for i in $(seq -w 1 25); do
  copy_if_missing "$TESTIMONIAL_FALLBACK" "images/testimonials/testimonial-${i}.webp"
  copy_if_missing "$TESTIMONIAL_FALLBACK" "images/testimonials/overlayed/testimonial-${i}_ttbubble.webp"
done

copy_if_missing "$SIZE_CHART_FALLBACK" "images/universal-assets/size-chart.webp"

echo "Placeholder asset bootstrap complete"
