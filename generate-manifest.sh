#!/bin/bash
# generate-manifest.sh — Scans images/ and generates MANIFEST.json
# Reports any missing required slots

set -euo pipefail

MANIFEST="MANIFEST.json"

echo "════════════════════════════════════════════"
echo "  GENERATING MANIFEST"
echo "════════════════════════════════════════════"

# Required images based on build.sh
REQUIRED=(
  # Product images (raw)
  "images/product/product-01.webp"
  "images/product/product-02.webp"
  "images/product/product-03.webp"
  "images/product/product-04.webp"
  "images/product/product-05.webp"
  "images/product/product-06.webp"
  "images/product/comparison-01.webp"
  "images/product/orderbump-01.webp"
  "images/product/bundle-01.webp"
  
  # Awards (also used as founder)
  "images/awards/awards-1.webp"
  "images/awards/awards-2.webp"
  "images/awards/awards-3.webp"
  "images/awards/awards-4.webp"
  "images/awards/awards-5.webp"
  
  # Testimonials (raw, 25)
  "images/testimonials/testimonial-01.webp"
  "images/testimonials/testimonial-02.webp"
  "images/testimonials/testimonial-03.webp"
  "images/testimonials/testimonial-04.webp"
  "images/testimonials/testimonial-05.webp"
  "images/testimonials/testimonial-06.webp"
  "images/testimonials/testimonial-07.webp"
  "images/testimonials/testimonial-08.webp"
  "images/testimonials/testimonial-09.webp"
  "images/testimonials/testimonial-10.webp"
  "images/testimonials/testimonial-11.webp"
  "images/testimonials/testimonial-12.webp"
  "images/testimonials/testimonial-13.webp"
  "images/testimonials/testimonial-14.webp"
  "images/testimonials/testimonial-15.webp"
  "images/testimonials/testimonial-16.webp"
  "images/testimonials/testimonial-17.webp"
  "images/testimonials/testimonial-18.webp"
  "images/testimonials/testimonial-19.webp"
  "images/testimonials/testimonial-20.webp"
  "images/testimonials/testimonial-21.webp"
  "images/testimonials/testimonial-22.webp"
  "images/testimonials/testimonial-23.webp"
  "images/testimonials/testimonial-24.webp"
  "images/testimonials/testimonial-25.webp"
  
  # Overlays: testimonials ONLY (18) — products are NEVER overlayed
  "images/testimonials/overlayed/testimonial-01_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-02_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-03_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-04_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-05_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-06_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-07_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-08_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-09_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-10_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-11_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-12_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-13_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-14_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-15_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-16_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-17_ttbubble.webp"
  "images/testimonials/overlayed/testimonial-18_ttbubble.webp"
  
  # Founder: reuses images/awards/awards-1.webp (NO separate founder file needed)
)

# Check what exists vs required
echo ""
echo "=== SCANNING IMAGES DIRECTORY ==="

FOUND_COUNT=0
MISSING_COUNT=0
MISSING_LIST=""

for img in "${REQUIRED[@]}"; do
  if [ -f "$img" ]; then
    FOUND_COUNT=$((FOUND_COUNT + 1))
  else
    MISSING_COUNT=$((MISSING_COUNT + 1))
    MISSING_LIST="$MISSING_LIST  - $img\n"
  fi
done

echo "  Found: $FOUND_COUNT / ${#REQUIRED[@]} required images"
echo ""

if [ $MISSING_COUNT -gt 0 ]; then
  echo "=== MISSING REQUIRED IMAGES ==="
  echo -e "$MISSING_LIST"
  echo ""
fi

# Build JSON manifest using python
echo "Generating $MANIFEST..."

python3 - "$FOUND_COUNT" "$MISSING_COUNT" "${#REQUIRED[@]}" "$MANIFEST" "${REQUIRED[@]}" << 'PYTHON_SCRIPT'
import json
import os
import sys

found_count = int(sys.argv[1])
missing_count = int(sys.argv[2])
total_count = int(sys.argv[3])
manifest_path = sys.argv[4]
required = sys.argv[5:]

# Determine which exist
existing = [img for img in required if os.path.exists(img)]
missing = [img for img in required if not os.path.exists(img)]

manifest = {
    "schema_version": "1.0",
    "description": "Kitten Lander image manifest - auto-generated",
    "required_count": total_count,
    "found_count": len(existing),
    "missing_count": len(missing),
    "required_images": required,
    "existing_images": existing,
    "missing_images": missing,
    "naming_rules": {
        "product_raw": "product-NN.webp (NN = 01-06) — NEVER overlayed",
        "bundle": "bundle-01.webp (in images/product/)",
        "orderbump": "orderbump-01.webp (in images/product/)",
        "comparison": "comparison-01.webp (in images/product/)",
        "testimonial_raw": "testimonial-NN.webp (NN = 01-25)",
        "testimonial_overlay": "testimonial-NN_ttbubble.webp (NN = 01-18)",
        "awards": "awards-N.webp (N = 1-5, no zero-padding)",
        "founder": "reuses awards-1.webp (NOT separate file)"
    },
    "forbidden": [
        "*avatar* files in image directories",
        "*.json files in image directories (except overlayed subdirs)",
        "*.png, *.jpg, *.jpeg (use .webp only)"
    ]
}

with open(manifest_path, "w") as f:
    json.dump(manifest, f, indent=2)

print(f"✓ Written {manifest_path}")
PYTHON_SCRIPT

echo ""
echo "════════════════════════════════════════════"
echo "  MANIFEST GENERATION COMPLETE"
echo "════════════════════════════════════════════"

if [ $MISSING_COUNT -gt 0 ]; then
  echo "  WARNING: $MISSING_COUNT image(s) missing"
  echo "  Run image generation before building"
  exit 1
else
  echo "  All required images present"
  exit 0
fi
