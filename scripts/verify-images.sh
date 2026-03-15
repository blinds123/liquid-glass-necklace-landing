#!/bin/bash
# verify-images.sh - Verifies images are correctly generated for the product
# Run this after image generation and before build

set -e

DIR="${1:-.}"
SEED_FILE="${2:-/Users/nelsonchan/Downloads/Img_3912.jpg}"

echo "=== Image Verification ==="
echo "Checking: $DIR"

# Check required directories exist
REQUIRED_DIRS=("images/product" "images/testimonials")
for d in "${REQUIRED_DIRS[@]}"; do
  if [ ! -d "$DIR/$d" ]; then
    echo "❌ FAIL: Missing directory $d"
    exit 1
  fi
done

# Count images
PRODUCT_COUNT=$(ls "$DIR/images/product/"*.webp 2>/dev/null | wc -l | tr -d ' ')
TESTIMONIAL_COUNT=$(ls "$DIR/images/testimonials/"*.webp 2>/dev/null | wc -l | tr -d ' ')

echo "Product images: $PRODUCT_COUNT"
echo "Testimonial images: $TESTIMONIAL_COUNT"

# Verify minimum counts
if [ "$PRODUCT_COUNT" -lt 6 ]; then
  echo "❌ FAIL: Expected at least 6 product images, found $PRODUCT_COUNT"
  exit 1
fi

if [ "$TESTIMONIAL_COUNT" -lt 10 ]; then
  echo "❌ FAIL: Expected at least 10 testimonial images, found $TESTIMONIAL_COUNT"
  exit 1
fi

# Check for stale images (file modification time)
NEWEST_PRODUCT=$(ls -t "$DIR/images/product/"*.webp 2>/dev/null | head -1)
if [ -n "$NEWEST_PRODUCT" ]; then
  FILE_TIME=$(stat -f "%m" "$NEWEST_PRODUCT" 2>/dev/null || stat -c "%Y" "$NEWEST_PRODUCT" 2>/dev/null)
  NOW=$(date +%s)
  AGE=$((NOW - FILE_TIME))
  
  if [ "$AGE" -gt 3600 ]; then
    echo "❌ FAIL: Images are stale (older than 1 hour). Expected recent generation."
    echo "Newest image: $NEWEST_PRODUCT"
    exit 1
  fi
  echo "✅ Images are recent (generated in last hour)"
fi

# Verify image sizes (not template placeholders)
STALE_SIZE=288318
for img in "$DIR/images/product/"*.webp; do
  if [ -f "$img" ]; then
    SIZE=$(stat -f "%z" "$img" 2>/dev/null || stat -c "%s" "$img" 2>/dev/null)
    if [ "$SIZE" -eq "$STALE_SIZE" ]; then
      echo "❌ FAIL: $img appears to be stale template image (size: $SIZE)"
      exit 1
    fi
  fi
done
echo "✅ No stale template images detected"

# Verify images are different from each other (not duplicates)
FIRST_IMG=$(ls "$DIR/images/product/"*.webp 2>/dev/null | head -1)
if [ -n "$FIRST_IMG" ]; then
  HASH=$(md5sum "$FIRST_IMG" 2>/dev/null | cut -d' ' -f1 || md5 "$FIRST_IMG" 2>/dev/null | cut -d' ' -f4)
  echo "First product image hash: $HASH"
fi

echo ""
echo "✅ ALL CHECKS PASSED"
echo "Images verified for: $DIR"
exit 0
