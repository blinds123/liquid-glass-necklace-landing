#!/bin/bash
# validate-postbuild.sh — Phase Gate 6: Post-Build Validation
# MUST PASS before QA/deploy

cd "$(dirname "$0")"

echo "=== POST-BUILD VALIDATION ==="
ERRORS=0

# Determine HTML file location
if [ -f "dist/index.html" ]; then
  HTML_FILE="dist/index.html"
  HTML_DIR="dist"
elif [ -f "index.html" ]; then
  HTML_FILE="index.html"
  HTML_DIR="."
else
  echo "❌ FAIL: index.html not found (checked dist/ and root)"
  exit 1
fi

echo "Validating: $HTML_FILE"
echo ""

normalize_count() {
  printf '%s\n' "${1:-0}" | head -n1 | tr -d ' '
}

get_config_value() {
  local key="$1"
  if [ -f "product.config" ]; then
    # shellcheck disable=SC1091
    source product.config
    printf '%s\n' "${!key:-}"
  fi
}

find_first_line() {
  local pattern="$1"
  grep -n "$pattern" "$HTML_FILE" 2>/dev/null | head -1 | cut -d: -f1
}

# Check 1: No unreplaced placeholders
PLACEHOLDERS=$(grep -c '{{' "$HTML_FILE" 2>/dev/null)
PLACEHOLDERS=${PLACEHOLDERS:-0}
if [ "$PLACEHOLDERS" -gt 0 ]; then
  echo "❌ FAIL: $PLACEHOLDERS unreplaced placeholders"
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Placeholders: 0"
fi

# Check 2: CTA button has text (check for Add to cart or similar)
if grep -q "Add to cart" "$HTML_FILE" 2>/dev/null || grep -q "ADD TO CART" "$HTML_FILE" 2>/dev/null; then
  echo "✅ CTA button text: found"
else
  echo "❌ FAIL: Add to Cart button has no visible text"
  ERRORS=$((ERRORS + 1))
fi

# Check 3: Pricing present
SINGLE_PRICE=$(get_config_value "SINGLE_PRICE")
BUNDLE_PRICE=$(get_config_value "BUNDLE_PRICE")
if [ -n "$SINGLE_PRICE" ] && grep -Fq "$SINGLE_PRICE" "$HTML_FILE" 2>/dev/null; then
  echo "✅ Single price (${SINGLE_PRICE}): found"
else
  echo "❌ FAIL: Single price not found (${SINGLE_PRICE:-missing from product.config})"
  ERRORS=$((ERRORS + 1))
fi

if [ -n "$BUNDLE_PRICE" ] && grep -Fq "$BUNDLE_PRICE" "$HTML_FILE" 2>/dev/null; then
  echo "✅ Bundle price (${BUNDLE_PRICE}): found"
else
  echo "⚠️  WARNING: Bundle price not found (${BUNDLE_PRICE:-missing from product.config})"
fi

# Check 4: Product name present
PRODUCT_NAME=$(get_config_value "PRODUCT_NAME")
if [ -n "$PRODUCT_NAME" ] && grep -Fq "$PRODUCT_NAME" "$HTML_FILE" 2>/dev/null; then
  echo "✅ Product name: found ($PRODUCT_NAME)"
else
  echo "❌ FAIL: Product name not found (${PRODUCT_NAME:-missing from product.config})"
  ERRORS=$((ERRORS + 1))
fi

# Check 5: Viewport meta (mobile)
if grep -q 'viewport' "$HTML_FILE" 2>/dev/null; then
  echo "✅ Viewport meta: present"
else
  echo "❌ FAIL: Viewport meta tag missing"
  ERRORS=$((ERRORS + 1))
fi

# Check 6: NO empty src="" attributes (STRICT - any empty src is a failure)
EMPTY_SRC=$(grep -c 'src=""' "$HTML_FILE" 2>/dev/null || true)
EMPTY_SRC=$(normalize_count "$EMPTY_SRC")
if [ "$EMPTY_SRC" -gt 0 ]; then
  echo "❌ FAIL: $EMPTY_SRC empty src=\"\" attributes found (must be 0)"
  grep -n 'src=""' "$HTML_FILE" | head -5
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Empty src attributes: 0"
fi

# Check 7: Valid select elements (must have option children)
INVALID_SELECTS=$(grep -A 2 '<select' "$HTML_FILE" | grep -B 1 '</select>' | grep -v '<option' | grep -v '</select>' | grep '<select' | wc -l | tr -d ' ')
INVALID_SELECTS=${INVALID_SELECTS:-0}
if [ "$INVALID_SELECTS" -gt 0 ]; then
  echo "❌ FAIL: $INVALID_SELECTS select elements missing option tags"
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Select elements: valid"
fi

# Check 8: Awards section heading is correct
if grep -q 'Awards and Milestones' "$HTML_FILE" 2>/dev/null; then
  echo "✅ Awards heading: correct"
else
  if grep -q 'As Seen In' "$HTML_FILE" 2>/dev/null; then
    echo "❌ FAIL: Awards heading says 'As Seen In' (should be 'Awards and Milestones')"
    ERRORS=$((ERRORS + 1))
  else
    echo "⚠️  WARNING: Could not verify awards heading"
  fi
fi

# Check 9: No hardcoded awards captions
AWARDS_CAPTIONS=$(grep -c 'aw-caption-title' "$HTML_FILE" 2>/dev/null || true)
AWARDS_CAPTIONS=$(normalize_count "$AWARDS_CAPTIONS")
if [ "$AWARDS_CAPTIONS" -gt 0 ]; then
  echo "⚠️  WARNING: $AWARDS_CAPTIONS awards captions found (should be removed)"
else
  echo "✅ Awards captions: none"
fi

# Check 10: Founder section order (heading before image)
FOUNDER_HEADING=$(get_config_value "FOUNDER_SECTION_HEADING")
FOUNDER_IMAGE=$(get_config_value "FOUNDER_IMAGE")
FOUNDER_HEADING_LINE=""
FOUNDER_IMAGE_LINE=""

if [ -n "$FOUNDER_HEADING" ]; then
  FOUNDER_HEADING_LINE=$(grep -nF "$FOUNDER_HEADING" "$HTML_FILE" 2>/dev/null | head -1 | cut -d: -f1)
fi

if [ -n "$FOUNDER_IMAGE" ]; then
  FOUNDER_IMAGE_LINE=$(grep -nF "$FOUNDER_IMAGE" "$HTML_FILE" 2>/dev/null | head -1 | cut -d: -f1)
fi

if [ -n "$FOUNDER_HEADING_LINE" ] && [ -n "$FOUNDER_IMAGE_LINE" ]; then
  if [ "$FOUNDER_IMAGE_LINE" -lt "$FOUNDER_HEADING_LINE" ]; then
    echo "❌ FAIL: Founder section image comes before heading"
    ERRORS=$((ERRORS + 1))
  else
    echo "✅ Founder section: correct order (heading before image)"
  fi
else
  echo "⚠️  WARNING: Could not verify founder section order"
fi

# Check 11: All image paths exist (full check, not sample)
BROKEN_IMAGES=0
for img in $(grep -o 'src="images/[^"]*"' "$HTML_FILE" 2>/dev/null | sed 's/src="//;s/"//'); do
  if [ ! -f "$HTML_DIR/$img" ]; then
    echo "❌ Broken image: $img"
    BROKEN_IMAGES=$((BROKEN_IMAGES + 1))
  fi
done
if [ $BROKEN_IMAGES -gt 0 ]; then
  echo "❌ FAIL: $BROKEN_IMAGES broken image paths"
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Image paths: all verified"
fi

# Check 12: Reviews/testimonials section mutual exclusion
HAS_CUSTOM_REVIEWS=$(grep -c 'id="custom-reviews-section"' "$HTML_FILE" 2>/dev/null || true)
HAS_CUSTOM_REVIEWS=$(normalize_count "$HAS_CUSTOM_REVIEWS")
HAS_GRID_TESTIMONIALS=$(grep -c 'id="kt-testimonials-section"' "$HTML_FILE" 2>/dev/null || true)
HAS_GRID_TESTIMONIALS=$(normalize_count "$HAS_GRID_TESTIMONIALS")
if [ "${HAS_CUSTOM_REVIEWS:-0}" -gt 0 ] && [ "${HAS_GRID_TESTIMONIALS:-0}" -gt 0 ]; then
  echo "❌ FAIL: Both custom reviews and section 18 testimonials are present"
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Testimonial section exclusivity: valid"
fi

# Check 13: FAQ image section follows config flag
FAQ_IMAGE_SECTION_ENABLED=$(get_config_value "FAQ_IMAGE_SECTION_ENABLED")
FAQ_IMAGE_SECTION_ENABLED=${FAQ_IMAGE_SECTION_ENABLED:-0}
HAS_FAQ_IMAGE_SECTION=$(grep -c 'id="faq-image-section"' "$HTML_FILE" 2>/dev/null || true)
HAS_FAQ_IMAGE_SECTION=$(normalize_count "$HAS_FAQ_IMAGE_SECTION")
if [ "$FAQ_IMAGE_SECTION_ENABLED" = "1" ]; then
  if [ "$HAS_FAQ_IMAGE_SECTION" -gt 0 ]; then
    echo "✅ FAQ image section: enabled and present"
  else
    echo "❌ FAIL: FAQ image section enabled in product.config but missing from build"
    ERRORS=$((ERRORS + 1))
  fi
else
  if [ "$HAS_FAQ_IMAGE_SECTION" -gt 0 ]; then
    echo "❌ FAIL: FAQ image section disabled in product.config but still present in build"
    ERRORS=$((ERRORS + 1))
  else
    echo "✅ FAQ image section: disabled and absent"
  fi
fi

# Check 14: Checkout order matches canonical flow
ORDER_BUMP_LINE=$(find_first_line 'id="order-bump-section"')
CTA_LINE=$(find_first_line 'id="product-checkout-btn"')
SHIPPING_LINE=$(find_first_line 'shipping-checkpoints')
if [ -n "$ORDER_BUMP_LINE" ] && [ -n "$CTA_LINE" ] && [ -n "$SHIPPING_LINE" ]; then
  if [ "$ORDER_BUMP_LINE" -lt "$CTA_LINE" ] && [ "$CTA_LINE" -lt "$SHIPPING_LINE" ]; then
    echo "✅ Checkout order: order bump -> CTA -> shipping"
  else
    echo "❌ FAIL: Checkout order drifted (expected order bump -> CTA -> shipping)"
    ERRORS=$((ERRORS + 1))
  fi
else
  echo "❌ FAIL: Could not verify checkout order"
  ERRORS=$((ERRORS + 1))
fi

# Check 15: Selected testimonial section is the only one present and sits below deep scroll
TESTIMONIAL_SECTION=$(get_config_value "TESTIMONIAL_SECTION")
TESTIMONIAL_SECTION=${TESTIMONIAL_SECTION:-18}
DEEP_SCROLL_GUARANTEE_LINE=$(find_first_line 'shopify-section-template--17453745111139__slideshow_g8hDTQ')
LOGOS_LINE=$(find_first_line 'shopify-section-template--17453745111139__logo_list_DffV89')
if [ "$TESTIMONIAL_SECTION" = "15" ]; then
  SELECTED_TESTIMONIAL_LINE=$(find_first_line 'id="custom-reviews-section"')
  UNSELECTED_TESTIMONIAL_LINE=$(find_first_line 'id="kt-testimonials-section"')
else
  SELECTED_TESTIMONIAL_LINE=$(find_first_line 'id="kt-testimonials-section"')
  UNSELECTED_TESTIMONIAL_LINE=$(find_first_line 'id="custom-reviews-section"')
fi

if [ -n "$UNSELECTED_TESTIMONIAL_LINE" ]; then
  echo "❌ FAIL: Non-selected testimonial section is present in the build"
  ERRORS=$((ERRORS + 1))
elif [ -z "$SELECTED_TESTIMONIAL_LINE" ]; then
  echo "❌ FAIL: Selected testimonial section ${TESTIMONIAL_SECTION} missing from build"
  ERRORS=$((ERRORS + 1))
elif [ -n "$DEEP_SCROLL_GUARANTEE_LINE" ] && [ -n "$LOGOS_LINE" ] && \
  [ "$DEEP_SCROLL_GUARANTEE_LINE" -lt "$SELECTED_TESTIMONIAL_LINE" ] && \
  [ "$SELECTED_TESTIMONIAL_LINE" -lt "$LOGOS_LINE" ]; then
  echo "✅ Testimonial section order: deep scroll -> testimonials -> logos"
else
  echo "❌ FAIL: Testimonial section is not positioned after deep scroll and before logos"
  ERRORS=$((ERRORS + 1))
fi

# Final verdict
echo ""
if [ $ERRORS -eq 0 ]; then
  echo "✅ PASS: Post-build validation complete"
  echo "Ready for QA"
  exit 0
else
  echo "❌ FAIL: $ERRORS validation errors"
  echo "Fix required before QA"
  exit 1
fi
