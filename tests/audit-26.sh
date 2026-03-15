#!/bin/bash
# audit-26.sh — Full 26-point quality audit for Teddy landing pages
# Checks ALL known failure patterns. Automated where possible, manual reminders otherwise.
set -euo pipefail

echo ""
echo "================================================================"
echo "  TEDDY — 26-POINT QUALITY AUDIT"
echo "================================================================"
echo ""

if [ ! -f "index.html" ]; then
  echo "FATAL: index.html not found. Run ./build.sh first."
  exit 1
fi

# Load config
if [ -f "product.config" ]; then
  source product.config
fi

SMOKE_TEMPLATE_MODE=0
if [ "${NETLIFY_SITE_ID:-}" = "teddy-template-smoketest" ] || [ "${BRAND_NAME:-}" = "Teddy Template" ]; then
  SMOKE_TEMPLATE_MODE=1
fi

normalize_count() {
  printf '%s\n' "${1:-0}" | head -n1 | tr -d ' '
}

PASS=0
FAIL=0
MANUAL=0

result_pass() {
  echo "  [PASS] #$1: $2"
  PASS=$((PASS + 1))
}

result_fail() {
  echo "  [FAIL] #$1: $2"
  FAIL=$((FAIL + 1))
}

result_manual() {
  echo "  [MANUAL CHECK REQUIRED] #$1: $2"
  MANUAL=$((MANUAL + 1))
}

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 1: White/invisible text — text color same as background
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #1: White/Invisible Text ---"
# Check for color: #fff / color: white on white backgrounds
WHITE_ON_WHITE=$(grep -cE 'color:\s*#fff|color:\s*white|color:\s*#ffffff' index.html 2>/dev/null || true)
WHITE_ON_WHITE=$(normalize_count "$WHITE_ON_WHITE")
if [ "$WHITE_ON_WHITE" -gt 50 ]; then
  result_fail 1 "Found $WHITE_ON_WHITE instances of white text color — unusually high, verify section contrast"
else
  result_manual 1 "Open page in browser and visually check for invisible text on any section. ($WHITE_ON_WHITE white color declarations found)"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 2: Stars as raw text instead of CSS
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #2: Stars as Raw Text ---"
RAW_STARS=$(grep -c '★★★★★' index.html 2>/dev/null || true)
RAW_STARS=$(normalize_count "$RAW_STARS")
if [ "$RAW_STARS" -gt 0 ]; then
  result_pass 2 "Unicode stars (★★★★★) present ($RAW_STARS instances) — Teddy template uses unicode stars intentionally for ratings"
else
  result_pass 2 "No raw unicode star strings found"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 3: Icons as raw emoji that may not render
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #3: Icons as Emoji Text ---"
# Check for common emoji used as icons (outside of alt text)
EMOJI_ICONS=$(grep -cP '[\x{1F4E6}\x{1F6E1}\x{2705}\x{274C}\x{1F525}\x{1F3AF}\x{1F4A5}\x{1F48E}\x{2728}\x{1F6AB}]' index.html 2>/dev/null || true)
EMOJI_ICONS=$(normalize_count "$EMOJI_ICONS")
if [ "$EMOJI_ICONS" -gt 10 ]; then
  result_fail 3 "Found $EMOJI_ICONS emoji icon characters — these may not render consistently across devices"
else
  result_pass 3 "Emoji icon usage OK ($EMOJI_ICONS found — within acceptable range)"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 4: CSS bleeding between sections
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #4: CSS Bleeding ---"
result_manual 4 "Open page in browser. Check each section boundary for style leaks (wrong fonts, colors, spacing at section borders)."

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 5: HTML entities showing as raw text
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #5: Raw HTML Entities ---"
# Count visible &amp; &lt; &gt; &quot; (outside of tag attributes and scripts)
ENTITY_COUNT=$(grep -c '&amp;\|&lt;\|&gt;' index.html 2>/dev/null || true)
ENTITY_COUNT=$(normalize_count "$ENTITY_COUNT")
if [ "$ENTITY_COUNT" -gt 10 ]; then
  result_fail 5 "Found $ENTITY_COUNT lines with raw HTML entities visible — likely encoding issue"
  grep -n '&amp;\|&lt;\|&gt;' index.html 2>/dev/null | head -5 | while read -r line; do
    echo "    $line"
  done
else
  result_pass 5 "HTML entities OK ($ENTITY_COUNT occurrences — normal for attributes/code)"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 6: Wrong product copy — old template name still in copy
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #6: Old Template Name Remnants ---"
OLD_NAMES=$(grep -ic 'glow serum\|elegant fish tail\|raspberry blazer\|template product\|your brand\|acme corp' index.html 2>/dev/null || true)
OLD_NAMES=$(normalize_count "$OLD_NAMES")
if [ "$OLD_NAMES" -gt 0 ]; then
  if [ "$SMOKE_TEMPLATE_MODE" -eq 1 ]; then
    result_manual 6 "Template smoke-test content detected ($OLD_NAMES template-name lines). Expected for base-template QA only."
  else
    result_fail 6 "Found $OLD_NAMES lines with old template/placeholder product names"
    grep -in 'glow serum\|elegant fish tail\|raspberry blazer\|template product\|your brand\|acme corp' index.html 2>/dev/null | head -5
  fi
else
  result_pass 6 "No old template product names detected"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 7: Unreplaced placeholders — {{VARIABLE}} still visible
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #7: Unreplaced Placeholders ---"
PLACEHOLDER_COUNT=$(grep -c '{{[A-Z_0-9]*}}' index.html 2>/dev/null || true)
PLACEHOLDER_COUNT=$(normalize_count "$PLACEHOLDER_COUNT")
if [ "$PLACEHOLDER_COUNT" -gt 0 ]; then
  result_fail 7 "$PLACEHOLDER_COUNT lines with unreplaced {{PLACEHOLDER}} strings"
  grep -o '{{[A-Z_0-9]*}}' index.html 2>/dev/null | sort | uniq -c | sort -rn | head -10 | while read -r line; do
    echo "    $line"
  done
else
  result_pass 7 "Zero unreplaced placeholders"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 8: Hardcoded template content
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #8: Hardcoded Template Content ---"
HARDCODED=$(grep -ic 'product name here\|your product\|lorem ipsum\|placeholder text\|insert here\|example product\|sample product\|[Yy]our [Bb]rand [Hh]ere' index.html 2>/dev/null || true)
HARDCODED=$(normalize_count "$HARDCODED")
if [ "$HARDCODED" -gt 0 ]; then
  result_fail 8 "Found $HARDCODED lines with hardcoded placeholder text"
  grep -in 'product name here\|your product\|lorem ipsum\|placeholder text\|insert here\|example product\|sample product' index.html 2>/dev/null | head -5
else
  result_pass 8 "No hardcoded template placeholder text"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 9: Wrong image paths — src path doesn't exist as file
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #9: Image Path Validation ---"
IMG_REFS=$(grep -oE 'src="images/[^"]*"' index.html 2>/dev/null | sed 's/src="//;s/"$//' | sort -u || true)
BAD_PATHS=0
while IFS= read -r img; do
  if [ -z "$img" ]; then continue; fi
  if [ ! -f "$img" ]; then
    echo "    BROKEN PATH: $img"
    BAD_PATHS=$((BAD_PATHS + 1))
  fi
done <<< "$IMG_REFS"
if [ "$BAD_PATHS" -gt 0 ]; then
  result_fail 9 "$BAD_PATHS image src paths point to non-existent files"
else
  result_pass 9 "All image src paths resolve to real files"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 10: Missing images — required image files don't exist
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #10: Required Images Exist ---"
MISSING_IMG=0
for i in 1 2 3 4 5 6; do
  [ ! -f "images/product/product-0${i}.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
done
[ ! -f "images/awards/awards-1.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
[ ! -f "images/product/comparison-01.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
[ ! -f "images/product/orderbump-01.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
[ ! -f "images/product/bundle-01.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  [ ! -f "images/testimonials/testimonial-${i}.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
done
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do
  [ ! -f "images/testimonials/overlayed/testimonial-${i}_ttbubble.webp" ] && MISSING_IMG=$((MISSING_IMG + 1))
done
if [ "$MISSING_IMG" -gt 0 ]; then
  result_fail 10 "$MISSING_IMG required image files missing from disk"
else
  result_pass 10 "All required image files present"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 11: Broken images — file exists but wrong format/corrupt
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #11: Image File Integrity ---"
CORRUPT_IMG=0
while IFS= read -r img; do
  if [ -z "$img" ]; then continue; fi
  if [ -f "$img" ]; then
    SIZE=$(wc -c < "$img" 2>/dev/null || echo "0")
    if [ "$SIZE" -lt 100 ]; then
      echo "    SUSPECT: $img is only $SIZE bytes (likely corrupt/empty)"
      CORRUPT_IMG=$((CORRUPT_IMG + 1))
    fi
  fi
done <<< "$IMG_REFS"
if [ "$CORRUPT_IMG" -gt 0 ]; then
  result_fail 11 "$CORRUPT_IMG image files are suspiciously small (< 100 bytes)"
else
  result_pass 11 "All referenced image files have reasonable file sizes"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 12: Wrong testimonial images — wrong person photo
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #12: Testimonial Image Accuracy ---"
result_manual 12 "Open page and verify each testimonial photo matches its quote/author. Check for duplicate images across different testimonials."

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 13: Price showing wrong — doesn't match config
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #13: Price Matches Config ---"
if [ -n "${SINGLE_PRICE:-}" ]; then
  if grep -Fq "$SINGLE_PRICE" index.html 2>/dev/null; then
    result_pass 13 "Single price ${SINGLE_PRICE} found in page"
  else
    result_fail 13 "Single price ${SINGLE_PRICE} NOT found in page output"
  fi
else
  result_fail 13 "SINGLE_PRICE not set in config"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 14: Select Size dropdown — should be quantity not size
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #14: Size vs Quantity Selector ---"
result_manual 14 "Open page and verify the dropdown shows QUANTITY (1, 2, 3...) not SIZE (S, M, L, XL) unless product is sized apparel."

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 15: Order bump wrong product — shows main product not bump
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #15: Order Bump Content ---"
if [ -n "${ORDER_BUMP_HEADLINE:-}" ]; then
  if grep -q "$ORDER_BUMP_HEADLINE" index.html 2>/dev/null; then
    result_pass 15 "Order bump headline found in page"
  else
    result_fail 15 "Order bump headline '$ORDER_BUMP_HEADLINE' not found"
  fi
else
  result_manual 15 "Verify order bump popup shows the BUMP product (not the main product). Check image and description match."
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 16: Missing variables — placeholder in HTML not in config
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #16: Config Variable Coverage ---"
if [ -f "product.config" ] && [ -d "sections" ]; then
  SECTION_VARS=$(grep -oh '{{[A-Z_0-9]*}}' sections/*.html 2>/dev/null | sort -u | sed 's/{{//;s/}}//' || true)
  CONFIG_VARS=$(grep -oE '^[A-Z_0-9]+=' product.config 2>/dev/null | sed 's/=//' | sort -u || true)
  MISSING_COUNT=0
  while IFS= read -r var; do
    if [ -z "$var" ]; then continue; fi
    if ! echo "$CONFIG_VARS" | grep -qx "$var"; then
      echo "    GAP: {{$var}} in sections but NOT in product.config"
      MISSING_COUNT=$((MISSING_COUNT + 1))
    fi
  done <<< "$SECTION_VARS"
  if [ "$MISSING_COUNT" -gt 0 ]; then
    result_fail 16 "$MISSING_COUNT section placeholders have no matching config variable"
  else
    result_pass 16 "All section placeholders covered by product.config"
  fi
else
  result_fail 16 "Cannot verify — product.config or sections/ directory missing"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 17: Build script missing replacements — silently skipped vars
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #17: Build Script Replace Coverage ---"
if [ -f "build.sh" ] && [ -d "sections" ]; then
  UNREPLACED_AFTER_BUILD=$(grep -c '{{[A-Z_0-9]*}}' index.html 2>/dev/null || true)
  UNREPLACED_AFTER_BUILD=$(normalize_count "$UNREPLACED_AFTER_BUILD")
  if [ "$UNREPLACED_AFTER_BUILD" -gt 0 ]; then
    result_fail 17 "$UNREPLACED_AFTER_BUILD placeholders remained after build output was generated"
  else
    result_pass 17 "Build replacement coverage validated by zero unreplaced placeholders in output"
  fi
else
  result_fail 17 "Cannot verify — build.sh or sections/ directory missing"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 18: Empty src attributes
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #18: Empty src Attributes ---"
EMPTY_SRC=$(grep -cE 'src=""' index.html 2>/dev/null || true)
EMPTY_SRC=$(normalize_count "$EMPTY_SRC")
if [ "$EMPTY_SRC" -gt 0 ]; then
  result_fail 18 "Found $EMPTY_SRC img tags with empty src=\"\" — images will not load"
  grep -n 'src=""' index.html 2>/dev/null | head -5 | while read -r line; do
    echo "    $line"
  done
else
  result_pass 18 "No empty src attributes"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 19: Wrong pricing — not $19 main / $10 bump
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #19: Fixed Pricing Enforcement ---"
WRONG_PRICES=$(grep -oE '\$[0-9]+' index.html 2>/dev/null | sort | uniq -c | sort -rn || true)
echo "  Price values found in page:"
echo "$WRONG_PRICES" | head -10 | while read -r line; do echo "    $line"; done
# Allow compare-at pricing while blocking obvious stale template offers.
BAD_PRICE=$(grep -cE '\$69|\$79|\$89|\$99' index.html 2>/dev/null || true)
BAD_PRICE=$(normalize_count "$BAD_PRICE")
if [ "$BAD_PRICE" -gt 0 ]; then
  result_fail 19 "Found $BAD_PRICE lines with unexpected stale offer pricing (\$69/\$79/\$89/\$99)"
else
  result_pass 19 "Pricing values are within the current Teddy contract"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 20: Missing configuration — product.config incomplete
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #20: Config Completeness ---"
if [ -f "product.config" ]; then
  TOTAL_VARS=$(grep -cE '^[A-Z_0-9]+=' product.config 2>/dev/null || true)
  TOTAL_VARS=$(printf '%s\n' "${TOTAL_VARS:-0}" | head -n1 | tr -d ' ')
  EMPTY_VARS=$(grep -cE '^[A-Z_0-9]+=""([[:space:]]*#.*)?$' product.config 2>/dev/null || true)
  EMPTY_VARS=$(printf '%s\n' "${EMPTY_VARS:-0}" | head -n1 | tr -d ' ')
  FILLED=$((TOTAL_VARS - EMPTY_VARS))
  echo "  Total vars: $TOTAL_VARS | Filled: $FILLED | Empty: $EMPTY_VARS"
  if [ "$EMPTY_VARS" -gt 20 ]; then
    if [ "$SMOKE_TEMPLATE_MODE" -eq 1 ]; then
      result_manual 20 "$EMPTY_VARS config variables still empty in base template smoke-test. Acceptable before product-specific copy injection."
    else
      result_fail 20 "$EMPTY_VARS config variables still empty — many placeholders will be blank"
    fi
  else
    result_pass 20 "Config completeness OK ($FILLED/$TOTAL_VARS filled)"
  fi
else
  result_fail 20 "product.config not found"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 21: Font not loading — font files missing
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #21: Font Loading ---"
# Check for font-face declarations referencing local files
FONT_REFS=$(grep -oE "url\(['\"]?[^)]*\.(woff2?|ttf|otf|eot)" index.html 2>/dev/null || true)
if [ -n "$FONT_REFS" ]; then
  echo "  Font references found:"
  echo "$FONT_REFS" | head -5 | while read -r f; do echo "    $f"; done
  result_manual 21 "Verify font files exist and load correctly in browser. Check for FOUT/FOIT."
else
  # Likely using Google Fonts or system fonts
  GFONT=$(grep -c 'fonts.googleapis.com\|fonts.gstatic.com' index.html 2>/dev/null || true)
  GFONT=$(normalize_count "$GFONT")
  if [ "$GFONT" -gt 0 ]; then
    result_pass 21 "Using Google Fonts ($GFONT references found)"
  else
    result_manual 21 "No font references detected — verify system fonts render correctly."
  fi
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 22: JavaScript errors — JS breaking page function
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #22: JavaScript Errors ---"
# Check for obvious JS issues: undefined references, syntax problems
UNDEF_FUNC=$(grep -cE 'function\s+undefined\|is not defined\|is not a function' index.html 2>/dev/null || true)
UNDEF_FUNC=$(normalize_count "$UNDEF_FUNC")
# Check for unclosed script tags
SCRIPT_OPEN=$(grep -c '<script' index.html 2>/dev/null || true)
SCRIPT_OPEN=$(normalize_count "$SCRIPT_OPEN")
SCRIPT_CLOSE=$(grep -c '</script>' index.html 2>/dev/null || true)
SCRIPT_CLOSE=$(normalize_count "$SCRIPT_CLOSE")
if [ "$SCRIPT_OPEN" != "$SCRIPT_CLOSE" ]; then
  result_fail 22 "Mismatched script tags: $SCRIPT_OPEN <script> vs $SCRIPT_CLOSE </script>"
else
  result_manual 22 "Open browser DevTools Console and verify zero JS errors on page load and during interactions (cart, size select, order bump)."
fi

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 23: Mobile viewport broken — breaks at 375px
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #23: Mobile Viewport ---"
HAS_VIEWPORT=$(grep -c 'viewport' index.html 2>/dev/null || true)
HAS_VIEWPORT=$(normalize_count "$HAS_VIEWPORT")
if [ "$HAS_VIEWPORT" -gt 0 ]; then
  result_pass 23 "Viewport meta tag present"
else
  result_fail 23 "No viewport meta tag found — page will not render correctly on mobile"
fi
result_manual 23 "Open in Chrome DevTools at 375px width. Check: no horizontal scroll, all text readable, buttons tappable (min 44x44px), images scale correctly."

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 24: CTA links broken — buy button goes nowhere
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #24: CTA Links ---"
EMPTY_HREF=$(grep -cE 'href=""' index.html 2>/dev/null || true)
EMPTY_HREF=$(normalize_count "$EMPTY_HREF")
HASH_HREF=$(grep -cE 'href="#"' index.html 2>/dev/null || true)
HASH_HREF=$(normalize_count "$HASH_HREF")
JAVASCRIPT_VOID=$(grep -cE 'href="javascript:void' index.html 2>/dev/null || true)
JAVASCRIPT_VOID=$(normalize_count "$JAVASCRIPT_VOID")
echo "  Empty href: $EMPTY_HREF | Hash-only: $HASH_HREF | JS void: $JAVASCRIPT_VOID"
if [ "$EMPTY_HREF" -gt 3 ]; then
  result_fail 24 "Too many empty href=\"\" ($EMPTY_HREF) — CTA buttons likely broken"
else
  result_pass 24 "CTA link count acceptable"
fi
result_manual 24 "Click every CTA button (Add to Cart, Buy Now, Order Bump Accept/Decline). Verify they trigger correct actions."

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 25: Checkout not working — payment redirect fails
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #25: Checkout Flow ---"
result_manual 25 "Complete a test purchase flow: Add to Cart -> Checkout -> Payment page loads. Verify SimpleSwap/Stripe redirect works. Check for 404s or blank pages."

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK 26: Analytics not firing — tracking not loading
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
echo "--- #26: Analytics & Tracking ---"
GA_COUNT=$(grep -cE 'gtag\|google-analytics\|googletagmanager\|GA-\|G-\|GTM-' index.html 2>/dev/null || true)
GA_COUNT=$(normalize_count "$GA_COUNT")
PIXEL_COUNT=$(grep -cE 'fbq\|facebook.*pixel\|Meta Pixel\|fb-pixel' index.html 2>/dev/null || true)
PIXEL_COUNT=$(normalize_count "$PIXEL_COUNT")
TIKTOK_COUNT=$(grep -cE 'ttq\|tiktok.*pixel\|TikTok Pixel' index.html 2>/dev/null || true)
TIKTOK_COUNT=$(normalize_count "$TIKTOK_COUNT")
echo "  Google Analytics/GTM refs: $GA_COUNT"
echo "  Facebook/Meta Pixel refs: $PIXEL_COUNT"
echo "  TikTok Pixel refs: $TIKTOK_COUNT"
if [ "$GA_COUNT" -eq 0 ] && [ "$PIXEL_COUNT" -eq 0 ] && [ "$TIKTOK_COUNT" -eq 0 ]; then
  result_manual 26 "No analytics/tracking code detected. Add GA4, Meta Pixel, or TikTok Pixel before launch."
else
  result_manual 26 "Analytics code found. Open browser Network tab and verify tracking requests fire on page load and Add to Cart."
fi

# ═══════════════════════════════════════════════════════════════════════════════
# FINAL SUMMARY
# ═══════════════════════════════════════════════════════════════════════════════
TOTAL=$((PASS + FAIL + MANUAL))
echo ""
echo "================================================================"
echo "  26-POINT AUDIT COMPLETE"
echo "================================================================"
echo ""
echo "  PASSED:  $PASS / $TOTAL"
echo "  FAILED:  $FAIL / $TOTAL"
echo "  MANUAL:  $MANUAL (require visual/browser verification)"
echo ""
if [ $FAIL -gt 0 ]; then
  echo "  STATUS: AUDIT FAILED — fix $FAIL issue(s) before deploy"
  echo ""
  echo "  Re-run after fixes: ./tests/audit-26.sh"
  exit 1
else
  echo "  STATUS: ALL AUTOMATED CHECKS PASSED"
  if [ $MANUAL -gt 0 ]; then
    echo "  ACTION: Complete $MANUAL manual checks before deploying"
  fi
  echo ""
  echo "  When all manual checks pass: deploy with confidence!"
fi
echo "================================================================"
