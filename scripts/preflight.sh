#!/bin/bash
# preflight.sh — Run BEFORE any work begins
# Creates missing folders, validates template cleanliness

cd "$(dirname "$0")"

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                    PREFLIGHT CHECK                            ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

ERRORS=0

# Check 1: Create required folders
echo "📁 Creating required folders..."
mkdir -p images/product
mkdir -p images/testimonials/overlayed
mkdir -p images/awards
# NOTE: images/product/overlayed is NOT created — products are NEVER overlayed
mkdir -p research
mkdir -p council
mkdir -p qa
mkdir -p .kitten

echo "✅ Folders created"
echo ""

# Check 2: Verify template is clean (no placeholders in index.html)
echo "🔍 Checking template cleanliness..."
if [ -f "index.html" ]; then
  PLACEHOLDERS=$(grep -c '{{' index.html 2>/dev/null || echo "0")
  if [ "$PLACEHOLDERS" -gt 0 ]; then
    echo "⚠️  WARNING: index.html has $PLACEHOLDERS placeholders (expected in template)"
  else
    echo "✅ index.html is built (no placeholders)"
  fi
fi

# Check 3: Verify product.config exists
if [ -f "product.config" ]; then
  echo "✅ product.config exists"
else
  if [ -f "product.config.template" ]; then
    echo "⚠️  product.config not found, copying from template..."
    cp product.config.template product.config
    echo "✅ product.config created from template"
  else
    echo "❌ FAIL: Neither product.config nor product.config.template found"
    ERRORS=$((ERRORS + 1))
  fi
fi

# Check 4: Verify awards images exist (permanent assets)
echo ""
echo "🖼️  Checking awards images..."
AWARDS_COUNT=$(ls images/awards/*.webp 2>/dev/null | wc -l)
if [ "$AWARDS_COUNT" -lt 5 ]; then
  echo "❌ FAIL: Only $AWARDS_COUNT awards images (need 5)"
  echo "   These are permanent Auralo assets - do NOT regenerate"
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Awards images: $AWARDS_COUNT found"
fi

# Check 5: Verify build.sh exists
if [ -f "build.sh" ]; then
  echo "✅ build.sh exists"
else
  echo "❌ FAIL: build.sh not found"
  ERRORS=$((ERRORS + 1))
fi

# Check 6: Verify validation scripts exist
if [ -d "validation" ]; then
  echo "✅ validation/ folder exists"
else
  echo "⚠️  WARNING: validation/ folder not found"
fi

# Check 7: Check for common template issues
echo ""
echo "🔍 Checking for common template issues..."

# Check for "As Seen In" heading
if [ -f "index.html" ]; then
  if grep -q 'As Seen In' index.html 2>/dev/null; then
    echo "⚠️  WARNING: Found 'As Seen In' - should be 'Awards and Milestones'"
  fi
fi

# Check for empty src attributes
if [ -f "index.html" ]; then
  EMPTY_SRC=$(grep -c 'src=""' index.html 2>/dev/null || true)
  EMPTY_SRC=$(printf '%s\n' "${EMPTY_SRC:-0}" | head -n1 | tr -d ' ')
  if [ "$EMPTY_SRC" -gt 0 ]; then
    echo "⚠️  WARNING: $EMPTY_SRC empty src=\"\" attributes found"
  fi
fi

# Final summary
echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                    PREFLIGHT SUMMARY                          ║"
echo "╠═══════════════════════════════════════════════════════════════╣"
if [ $ERRORS -eq 0 ]; then
  echo "║  ✅ PASSED - Ready to start work                              ║"
  echo "╚═══════════════════════════════════════════════════════════════╝"
  exit 0
else
  echo "║  ❌ FAILED - $ERRORS errors must be fixed                       ║"
  echo "╚═══════════════════════════════════════════════════════════════╝"
  exit 1
fi
