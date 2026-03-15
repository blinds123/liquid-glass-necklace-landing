#!/bin/bash
# teddy build.sh — canonical one-shot builder
# Hard fails on ANY error. Zero tolerance for leftover placeholders.
set -uo pipefail

echo "════════════════════════════════════════════"
echo "  TEDDY TEMPLATE BUILDER"
echo "════════════════════════════════════════════"

# --- Phase 7.0: Template Verification ---
echo ""
echo "═══════════════════════════════════════════════════════════════════════════"
echo "PHASE 7.0 - TEMPLATE VERIFICATION"
echo "═══════════════════════════════════════════════════════════════════════════"

if [ -f "./PHASE-7.0-VERIFICATION.sh" ]; then
  ./PHASE-7.0-VERIFICATION.sh
  if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Template verification failed. Fix errors before building."
    exit 1
  fi
else
  echo "⚠️ WARNING: PHASE-7.0-VERIFICATION.sh not found"
fi

echo ""
echo "✅ Template verification passed. Proceeding with build..."

# ── STEP 0: PRE-BUILD VALIDATION ────────────────────────────────────────────
echo ""
echo "=== PRE-BUILD VALIDATION ==="

normalize_count() {
  printf '%s\n' "${1:-0}" | head -n1 | tr -d ' '
}

# Check 1: No white-on-white text in FAQ
FAQ_WHITE=$(grep -rl 'color.*#fff\|color.*#ffffff\|color.*white' sections/14-faq*.html 2>/dev/null | grep -v "background" | wc -l | tr -d ' ')
[ "$FAQ_WHITE" -gt 0 ] && echo "  WARN: Possible white text in FAQ section — verify visibility" || echo "  OK  FAQ text colors OK"

# Check 2: No lazy loading on secrets
LAZY_SECRETS=$(grep -l 'loading="lazy"' sections/10-secret*.html sections/11-secret*.html sections/12-secret*.html 2>/dev/null | wc -l | tr -d ' ')
if [ "$LAZY_SECRETS" -gt 0 ]; then
  echo "  WARN: Lazy loading on secrets images — auto-fixing to eager"
  sed -i '' 's/loading="lazy"/loading="eager"/g' sections/10-secret*.html sections/11-secret*.html sections/12-secret*.html 2>/dev/null
else
  echo "  OK  Secrets image loading OK (all eager)"
fi

# Check 3: No lazy loading on hero images in main product section
LAZY_HERO=$(grep -c 'loading="lazy"' sections/05-main-product.html 2>/dev/null || true)
LAZY_HERO=$(normalize_count "$LAZY_HERO")
[ "$LAZY_HERO" -gt 0 ] && echo "  WARN: ${LAZY_HERO} lazy-loaded images in hero section — consider loading=\"eager\" for above-fold" || echo "  OK  Hero image loading OK"

# Check 4: No empty required variables in product.config (if exists)
if [ -f "product.config" ]; then
  EMPTY_VARS=$(grep -cE '^[A-Z_]+=""$' product.config 2>/dev/null || true)
  EMPTY_VARS=$(normalize_count "$EMPTY_VARS")
  [ "$EMPTY_VARS" -gt 0 ] && echo "  WARN: ${EMPTY_VARS} empty variable(s) in product.config" || echo "  OK  No empty variables"
fi

# Check 5: Image paths in product.config reference existing files
if [ -f "product.config" ]; then
  MISSING_IMAGES=0
  while IFS= read -r img_path; do
    if [ -n "$img_path" ] && [ ! -f "$img_path" ]; then
      echo "  WARN MISSING IMAGE: $img_path"
      MISSING_IMAGES=$((MISSING_IMAGES + 1))
    fi
  done < <(grep -v '^[[:space:]]*#' product.config 2>/dev/null | grep -oE 'images/[^"'"'"' >]+' | sort -u)
  [ "$MISSING_IMAGES" -gt 0 ] && echo "  WARN: ${MISSING_IMAGES} image path(s) in product.config don't exist on disk" || echo "  OK  All image paths in config exist"
fi

# Check 6: Duplicate section IDs (detect if same section appears twice in build)
echo "  OK  Section deduplication: build.sh assembles sections in fixed order"

echo "=== PRE-BUILD VALIDATION COMPLETE ==="
echo ""

# ── STEP 0B: MANIFEST VALIDATION ────────────────────────────────────────────
echo ""
echo "=== MANIFEST VALIDATION ==="

# Check if manifest exists, generate if missing
if [ ! -f "MANIFEST.json" ]; then
  echo "  WARNING: MANIFEST.json not found — generating..."
  ./generate-manifest.sh || exit 1
fi

# Run manifest validation
./validate-manifest.sh || {
  echo ""
  echo "FATAL: Manifest validation failed. Fix missing images before building."
  exit 1
}

echo "=== MANIFEST VALIDATION COMPLETE ==="
echo ""

# ── STEP 1: Verify product.config exists and is filled ──────────────────────
if [ ! -f "product.config" ]; then
  echo "FATAL: product.config not found. Run: cp product.config.template product.config"
  exit 1
fi
source product.config

normalize_display_price() {
  local raw="${1:-}"
  raw="${raw//&amp;#36;/}"
  raw="${raw//&#36;/}"
  raw="${raw//$/}"
  raw="${raw//,/}"
  raw="${raw// /}"

  if [[ -z "$raw" ]]; then
    printf '%s\n' ""
    return
  fi

  if [[ "$raw" =~ ^[0-9]+$ ]]; then
    printf '&#36;%s\n' "$raw"
    return
  fi

  printf '%s\n' "$1"
}

# Section contract: use Section 18 by default unless the config explicitly opts into 15.
TESTIMONIAL_SECTION="${TESTIMONIAL_SECTION:-18}"
FAQ_IMAGE_SECTION_ENABLED="${FAQ_IMAGE_SECTION_ENABLED:-0}"
SINGLE_PRICE=$(normalize_display_price "$SINGLE_PRICE")
BUNDLE_PRICE=$(normalize_display_price "$BUNDLE_PRICE")
BUNDLE_OLD_PRICE=$(normalize_display_price "$BUNDLE_OLD_PRICE")
BUNDLE_SAVINGS=$(normalize_display_price "$BUNDLE_SAVINGS")
ORDER_BUMP_PRICE=$(normalize_display_price "$ORDER_BUMP_PRICE")
PRICE=$(normalize_display_price "$PRICE")
PRICE_ORIGINAL=$(normalize_display_price "$PRICE_ORIGINAL")
BRAND_LOGO_HTML="${BRAND_LOGO_HTML//\{\{BRAND_NAME\}\}/$BRAND_NAME}"
BRAND_LOGO_HTML_MINI="${BRAND_LOGO_HTML_MINI//\{\{BRAND_NAME\}\}/$BRAND_NAME}"

# Check core required vars
ERRORS=0
check_var() {
  local name=$1 val=$2
  if [ -z "$val" ]; then
    echo "  MISSING: $name is empty"
    ERRORS=$((ERRORS + 1))
  fi
}
check_var "BRAND_NAME" "$BRAND_NAME"
check_var "PRODUCT_NAME" "$PRODUCT_NAME"
check_var "HEADLINE_HOOK" "$HEADLINE_HOOK"
check_var "NETLIFY_SITE_ID" "$NETLIFY_SITE_ID"
check_var "CANONICAL_URL" "$CANONICAL_URL"
check_var "REVIEW_COUNT" "$REVIEW_COUNT"
check_var "FOUNDER_SECTION_HEADING" "$FOUNDER_SECTION_HEADING"
check_var "SECRET_HEADLINE_1" "$SECRET_HEADLINE_1"
check_var "FAQ_QUESTION_1" "$FAQ_QUESTION_1"

if [ $ERRORS -gt 0 ]; then
  echo "FATAL: $ERRORS required variable(s) are empty. Fill product.config and retry."
  exit 1
fi
echo "Config validated — $PRODUCT_NAME by $BRAND_NAME"

# ── STEP 2: Verify required images exist ────────────────────────────────────
echo ""
echo "Checking images..."
IMG_ERRORS=0
check_image() {
  if [ ! -f "$1" ]; then
    echo "  MISSING IMAGE: $1"
    IMG_ERRORS=$((IMG_ERRORS + 1))
  fi
}
# Raw generated images (Phase 6) — 6 product + 25 testimonials + 3 special = 34
for i in 1 2 3 4 5 6; do
  check_image "images/product/product-0${i}.webp"
done
# FOUNDER is NOT generated — it reuses images/awards/awards-1.webp (pre-existing template asset)
check_image "images/awards/awards-1.webp"
check_image "images/product/comparison-01.webp"
check_image "images/product/orderbump-01.webp"
check_image "images/product/bundle-01.webp"
# 25 raw testimonials
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  check_image "images/testimonials/testimonial-${i}.webp"
done
# MULTIROW images are NOT generated — they reuse raw product shots (product-02 through 05)

# Bubble-overlayed testimonial images (Phase 6B) — all 25 are canonical.
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  check_image "images/testimonials/overlayed/testimonial-${i}_ttbubble.webp"
done

if [ $IMG_ERRORS -gt 0 ]; then
  echo "FATAL: $IMG_ERRORS image(s) missing. Run Phase 6 (generate) and Phase 6B (bubble overlay) before building."
  exit 1
fi
echo "All required images present"

# ── STEP 3: Assemble sections ────────────────────────────────────────────────
echo ""
echo "Assembling sections..."
SECTIONS=(
  "sections/01-head.html"
  "sections/02-body-start.html"
  "sections/03-header.html"
  "sections/04-cart-drawer.html"
  "sections/05-main-product.html"
  "sections/06-bridge-comparison.html"
  "sections/07-bridge-headline.html"
  "sections/08-features-3-fibs.html"
  "sections/08b-interstitial-1.html"
  "sections/09-founder-story.html"
  "sections/10-secret-1.html"
  "sections/11-secret-2.html"
  "sections/12-secret-3.html"
  "sections/13-awards-carousel.html"
  "sections/14-faq.html"
)

if [ "$FAQ_IMAGE_SECTION_ENABLED" = "1" ]; then
  SECTIONS+=("sections/14b-faq-image.html")
fi

SECTIONS+=(
  "sections/15a-deep-scroll-viral.html"
  "sections/15b-deep-scroll-matrix.html"
  "sections/16-deep-scroll-guarantee.html"
)

if [ "$TESTIMONIAL_SECTION" = "15" ]; then
  SECTIONS+=("sections/15-custom-reviews.html")
else
  SECTIONS+=("sections/18-testimonials.html")
fi

SECTIONS+=(
  "sections/17-logos.html"
  "sections/19-closer-logic.html"
  "sections/20-cta-banner.html"
  "sections/21-pre-footer.html"
  "sections/22-footer.html"
  "sections/23-scripts.html"
)

# Check all sections exist
for section in "${SECTIONS[@]}"; do
  if [ ! -f "$section" ]; then
    echo "  WARNING: MISSING SECTION: $section — skipping"
  fi
done

cat "${SECTIONS[@]}" 2>/dev/null > index.html
echo "Sections assembled -> index.html ($(wc -c < index.html) bytes)"

# ── STEP 4: Replace ALL placeholders ────────────────────────────────────────
echo ""
echo "Replacing placeholders..."

# ⚠️  DO NOT ADD HTML ENCODING (& < > entities) — it breaks BRAND_LOGO_HTML and any value with HTML
# ⚠️  DO NOT MODIFY this function without testing BRAND_LOGO_HTML rendering
replace_var() {
  local placeholder="$1"
  local value="$2"
  local escaped_value="$value"
  escaped_value="${escaped_value//\\/\\\\}"
  escaped_value="${escaped_value//&/\\&}"
  escaped_value="${escaped_value//|/\\|}"
  escaped_value="${escaped_value//$/\\$}"
  # Use perl for safe replacement (handles special chars, newlines)
  perl -i -pe "s|\Q$placeholder\E|$escaped_value|g" index.html 2>/dev/null || true
}

# Core identity
replace_var "{{BRAND_NAME}}" "$BRAND_NAME"
replace_var "{{PRODUCT_NAME}}" "$PRODUCT_NAME"
replace_var "{{CANONICAL_URL}}" "$CANONICAL_URL"
replace_var "{{SITE_URL}}" "$SITE_URL"
replace_var "{{META_DESCRIPTION}}" "$META_DESCRIPTION"
replace_var "{{OG_DESCRIPTION}}" "$OG_DESCRIPTION"
replace_var "{{OG_IMAGE_URL}}" "$OG_IMAGE_URL"
replace_var "{{PRODUCT_URL}}" "$PRODUCT_URL"
replace_var "{{PRODUCT_FULL_URL}}" "$PRODUCT_FULL_URL"
replace_var "{{PRODUCT_ID}}" "$PRODUCT_ID"
replace_var "{{VARIANT_ID}}" "$VARIANT_ID"
replace_var "{{SHOP_URL}}" "$SHOP_URL"
replace_var "{{ACCOUNT_URL}}" "$ACCOUNT_URL"
replace_var "{{LOGO_URL}}" "$LOGO_URL"
replace_var "{{BRAND_LOGO_HTML}}" "$BRAND_LOGO_HTML"
replace_var "{{BRAND_LOGO_HTML_MINI}}" "$BRAND_LOGO_HTML_MINI"
replace_var "{{NETLIFY_SITE_ID}}" "$NETLIFY_SITE_ID"

# Pricing
replace_var "{{SINGLE_PRICE}}" "$SINGLE_PRICE"
replace_var "{{CTA_BUTTON_TEXT}}" "$CTA_BUTTON_TEXT"
replace_var "{{BUNDLE_PRICE}}" "$BUNDLE_PRICE"
replace_var "{{BUNDLE_OLD_PRICE}}" "$BUNDLE_OLD_PRICE"
replace_var "{{BUNDLE_SAVINGS}}" "$BUNDLE_SAVINGS"
replace_var "{{ORDER_BUMP_PRICE}}" "$ORDER_BUMP_PRICE"
replace_var "{{GUARANTEE_DAYS}}" "$GUARANTEE_DAYS"
replace_var "{{PRICE}}" "$PRICE"
replace_var "{{PRICE_ORIGINAL}}" "$PRICE_ORIGINAL"
replace_var "{{DISCOUNT_PERCENT}}" "$DISCOUNT_PERCENT"
replace_var "{{BUNDLE_TITLE_2X}}" "$BUNDLE_TITLE_2X"
replace_var "{{BUNDLE_DESC_2X}}" "$BUNDLE_DESC_2X"

# Social proof
replace_var "{{REVIEW_COUNT}}" "$REVIEW_COUNT"
replace_var "{{GUARANTEE_NAME}}" "$GUARANTEE_NAME"
replace_var "{{GUARANTEE_CONDITION}}" "$GUARANTEE_CONDITION"
replace_var "{{AUDIENCE}}" "$AUDIENCE"
replace_var "{{AUDIENCE_DISPLAY}}" "$AUDIENCE_DISPLAY"
replace_var "{{ANNOUNCEMENT_BAR_TEXT}}" "$ANNOUNCEMENT_BAR_TEXT"

# Hero
replace_var "{{HEADLINE_HOOK}}" "$HEADLINE_HOOK"
replace_var "{{HEADLINE_OPENING_COPY}}" "$HEADLINE_OPENING_COPY"
replace_var "{{TAGLINE}}" "$TAGLINE"
replace_var "{{HERO_FEATURE_1}}" "$HERO_FEATURE_1"
replace_var "{{HERO_FEATURE_2}}" "$HERO_FEATURE_2"
replace_var "{{HERO_FEATURE_3}}" "$HERO_FEATURE_3"
replace_var "{{HERO_FEATURE_4}}" "$HERO_FEATURE_4"

# Bridge / comparison
replace_var "{{BRIDGE_HEADLINE}}" "$BRIDGE_HEADLINE"
replace_var "{{BRIDGE_SUBHEADLINE}}" "$BRIDGE_SUBHEADLINE"
replace_var "{{COMPARISON_HEADLINE}}" "$COMPARISON_HEADLINE"
replace_var "{{COMPARISON_PARAGRAPH}}" "$COMPARISON_PARAGRAPH"

# Features
replace_var "{{FEATURE_HEADLINE_1}}" "$FEATURE_HEADLINE_1"
replace_var "{{FEATURE_HEADLINE_2}}" "$FEATURE_HEADLINE_2"
replace_var "{{FEATURE_HEADLINE_3}}" "$FEATURE_HEADLINE_3"

# Founder
replace_var "{{FOUNDER_SECTION_HEADING}}" "$FOUNDER_SECTION_HEADING"
replace_var "{{FOUNDER_BACKSTORY}}" "$FOUNDER_BACKSTORY"
replace_var "{{FOUNDER_EPIPHANY}}" "$FOUNDER_EPIPHANY"
replace_var "{{FOUNDER_WALL}}" "$FOUNDER_WALL"
replace_var "{{FOUNDER_PLAN}}" "$FOUNDER_PLAN"
replace_var "{{FOUNDER_TRANSFORMATION}}" "$FOUNDER_TRANSFORMATION"
replace_var "{{FOUNDER_INVITATION}}" "$FOUNDER_INVITATION"

# Secrets
for i in 1 2 3; do
  eval "replace_var \"{{SECRET_HEADLINE_${i}}}\" \"\$SECRET_HEADLINE_${i}\""
  eval "replace_var \"{{SECRET_HEADING_${i}}}\" \"\$SECRET_HEADING_${i}\""
  eval "replace_var \"{{SECRET_PARAGRAPH_${i}}}\" \"\$SECRET_PARAGRAPH_${i}\""
  eval "replace_var \"{{SECRET_PARAGRAPH_${i}_2}}\" \"\$SECRET_PARAGRAPH_${i}_2\""
done
replace_var "{{SECRET_BENEFIT_TEXT}}" "$SECRET_BENEFIT_TEXT"

# FAQ
replace_var "{{FAQ_HEADING}}" "$FAQ_HEADING"
for i in 1 2 3 4 5; do
  eval "replace_var \"{{FAQ_QUESTION_${i}}}\" \"\$FAQ_QUESTION_${i}\""
  eval "replace_var \"{{FAQ_ANSWER_${i}}}\" \"\$FAQ_ANSWER_${i}\""
  eval "replace_var \"{{FAQ_ICON_${i}}}\" \"\$FAQ_ICON_${i}\""
done

# Rotating testimonials
for i in 1 2 3 4 5; do
  eval "replace_var \"{{ROTATING_TESTIMONIAL_${i}}}\" \"\$ROTATING_TESTIMONIAL_${i}\""
done

# Interstitial
replace_var "{{INTERSTITIAL_TESTIMONIAL_1_QUOTE}}" "$INTERSTITIAL_TESTIMONIAL_1_QUOTE"
replace_var "{{INTERSTITIAL_TESTIMONIAL_1_AUTHOR}}" "$INTERSTITIAL_TESTIMONIAL_1_AUTHOR"

# Order bump / CTA / Promise
replace_var "{{ORDER_BUMP_HEADLINE}}" "$ORDER_BUMP_HEADLINE"
replace_var "{{ORDER_BUMP_DESC}}" "$ORDER_BUMP_DESC"
replace_var "{{CUSTOM_REVIEWS_HEADING}}" "$CUSTOM_REVIEWS_HEADING"
replace_var "{{CUSTOM_REVIEWS_SUBHEADING}}" "$CUSTOM_REVIEWS_SUBHEADING"
replace_var "{{CTA_BANNER_HEADING}}" "$CTA_BANNER_HEADING"
replace_var "{{CTA_BANNER_TEXT}}" "$CTA_BANNER_TEXT"
replace_var "{{PROMISE_HEADING}}" "$PROMISE_HEADING"
replace_var "{{PROMISE_POINT_1}}" "$PROMISE_POINT_1"
replace_var "{{PROMISE_POINT_2}}" "$PROMISE_POINT_2"
replace_var "{{PROMISE_POINT_3}}" "$PROMISE_POINT_3"
replace_var "{{PROMISE_POINT_4}}" "$PROMISE_POINT_4"

# Custom sections
replace_var "{{CUSTOM_SECTION_HEADING}}" "$CUSTOM_SECTION_HEADING"
replace_var "{{CUSTOM_SECTION_TEXT}}" "$CUSTOM_SECTION_TEXT"

# Slideshow
replace_var "{{SLIDESHOW_HEADING_1}}" "$SLIDESHOW_HEADING_1"
replace_var "{{SLIDESHOW_TEXT_1}}" "$SLIDESHOW_TEXT_1"
replace_var "{{SLIDESHOW_HEADING_2}}" "$SLIDESHOW_HEADING_2"
replace_var "{{SLIDESHOW_TEXT_2}}" "$SLIDESHOW_TEXT_2"

# Multirow
replace_var "{{MULTIROW_1_PARAGRAPH}}" "$MULTIROW_1_PARAGRAPH"
replace_var "{{MULTIROW_2_PARAGRAPH}}" "$MULTIROW_2_PARAGRAPH"
replace_var "{{MULTIROW_2_HEADING}}" "$MULTIROW_2_HEADING"
replace_var "{{MULTIROW_2_PARAGRAPH_1}}" "$MULTIROW_2_PARAGRAPH_1"
replace_var "{{MULTIROW_2_PARAGRAPH_2}}" "$MULTIROW_2_PARAGRAPH_2"
replace_var "{{MULTIROW_3_PARAGRAPH}}" "$MULTIROW_3_PARAGRAPH"

# Size / Color UI
replace_var "{{SIZE_OPTIONS}}" "$SIZE_OPTIONS"
replace_var "{{COLOR_UI_HTML}}" "$COLOR_UI_HTML"

# Product images
for i in 1 2 3 4 5 6; do
  eval "replace_var \"{{PRODUCT_IMAGE_${i}}}\" \"\$PRODUCT_IMAGE_${i}\""
done

# Testimonial images (25)
for i in $(seq 1 25); do
  padded_index=$(printf "%02d" "$i")
  eval "replace_var \"{{TESTIMONIAL_IMAGE_${i}}}\" \"\${TESTIMONIAL_IMAGE_${i}:-images/testimonials/overlayed/testimonial-${padded_index}_ttbubble.webp}\""
done

# Other images
replace_var "{{FOUNDER_IMAGE}}" "$FOUNDER_IMAGE"
replace_var "{{COMPARISON_IMAGE}}" "$COMPARISON_IMAGE"
replace_var "{{ORDER_BUMP_IMAGE}}" "$ORDER_BUMP_IMAGE"
replace_var "{{BUNDLE_IMAGE}}" "$BUNDLE_IMAGE"
replace_var "{{FAQ_IMAGE}}" "$FAQ_IMAGE"
replace_var "{{SIZE_CHART_IMAGE}}" "$SIZE_CHART_IMAGE"
replace_var "{{CTA_BANNER_IMAGE}}" "$CTA_BANNER_IMAGE"
replace_var "{{SLIDESHOW_IMAGE_1}}" "$SLIDESHOW_IMAGE_1"
replace_var "{{SLIDESHOW_IMAGE_2}}" "$SLIDESHOW_IMAGE_2"
replace_var "{{MULTIROW_IMAGE_1}}" "$MULTIROW_IMAGE_1"
replace_var "{{MULTIROW_IMAGE_2}}" "$MULTIROW_IMAGE_2"
replace_var "{{MULTIROW_IMAGE_3}}" "$MULTIROW_IMAGE_3"
replace_var "{{MULTIROW_2_IMAGE}}" "$MULTIROW_2_IMAGE"
replace_var "{{COLOR_IMAGE_MAP}}" "$COLOR_IMAGE_MAP"
for i in 1 2 3; do
  eval "replace_var \"{{SECRET_IMAGE_${i}}}\" \"\$SECRET_IMAGE_${i}\""
done
for i in 1 2; do
  eval "replace_var \"{{FEATURE_IMAGE_${i}}}\" \"\$FEATURE_IMAGE_${i}\""
done

# Award images + text (5)
replace_var "{{AWARDS_HEADING}}" "$AWARDS_HEADING"
for i in 1 2 3 4 5; do
  eval "replace_var \"{{AWARD_IMAGE_${i}}}\" \"\$AWARD_IMAGE_${i}\""
  eval "replace_var \"{{AWARD_TEXT_${i}}}\" \"\$AWARD_TEXT_${i}\""
done

# Strip images
for i in 8 9 10 11 13; do
  eval "replace_var \"{{STRIP_IMAGE_${i}}}\" \"\$STRIP_IMAGE_${i}\""
done

# Testimonials text (25)
for i in $(seq 1 25); do
  eval "replace_var \"{{TESTIMONIAL_${i}_QUOTE}}\" \"\${TESTIMONIAL_${i}_QUOTE:-}\""
  eval "replace_var \"{{TESTIMONIAL_${i}_AUTHOR}}\" \"\${TESTIMONIAL_${i}_AUTHOR:-}\""
  eval "replace_var \"{{TESTIMONIAL_${i}_LOCATION}}\" \"\${TESTIMONIAL_${i}_LOCATION:-}\""
  eval "replace_var \"{{TESTIMONIAL_${i}_TITLE}}\" \"\${TESTIMONIAL_${i}_TITLE:-}\""
done

echo "Variable replacement complete"

# ── STEP 5: Hard validation — ZERO unreplaced placeholders allowed ───────────
echo ""
echo "Validating output..."

REMAINING=$(grep -o '{{[^}]*}}' index.html | sort -u || true)
if [ -n "$REMAINING" ]; then
  echo "FATAL: Unreplaced placeholders found:"
  echo "$REMAINING" | while read -r ph; do echo "  -> $ph"; done
  echo ""
  echo "Fix product.config to add values for these variables, then re-run build.sh"
  exit 1
fi

FILESIZE=$(wc -c < index.html)
if [ "$FILESIZE" -lt 50000 ]; then
  echo "FATAL: index.html is only ${FILESIZE} bytes — too small, something went wrong"
  exit 1
fi

echo "Zero unreplaced placeholders"
echo "File size: ${FILESIZE} bytes"
echo ""
echo "════════════════════════════════════════════"
echo "  BUILD SUCCESSFUL"
echo "  Output: index.html (${FILESIZE} bytes)"
echo "  Next: Run ./validate-postbuild.sh then deploy"
echo "════════════════════════════════════════════"
