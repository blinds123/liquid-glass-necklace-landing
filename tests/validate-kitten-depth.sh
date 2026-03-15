#!/bin/bash
# validate-kitten-depth.sh
# Validates research and copy depth for kitten builds.
# Kitten uses .md research files + product.config (bash format), NOT JSON.
#
# Usage:
#   bash tests/validate-kitten-depth.sh research   — after Phase 2
#   bash tests/validate-kitten-depth.sh copy        — after Phase 4
#   bash tests/validate-kitten-depth.sh council     — after Phase 3
#   bash tests/validate-kitten-depth.sh all         — check everything

set -e

MODE="${1:-all}"
PROJECT_DIR="${2:-.}"
ERRORS=0

# Generic filler that means AI skimmed instead of researching
GENERIC="premium quality|life.changing|game.changer|revolutionary|unlock your potential|transform your life|amazing product|incredible results|best ever|take it to the next level|you won.t believe|cutting.edge|next.level|stand out from the crowd|high.quality materials"

check_generic() {
  local FILE="$1" LABEL="$2"
  [ ! -f "$FILE" ] && return
  HITS=$(grep -ciE "$GENERIC" "$FILE" 2>/dev/null || echo "0")
  if [ "$HITS" -gt 3 ]; then
    echo "  FAIL: $LABEL has $HITS generic filler phrases — rewrite with specific language"
    ((ERRORS++))
  fi
}

# NEW: Authenticity check — catches plausible-sounding fabricated research
# that passes line/word counts but has zero real sources, quotes, or numbers.
check_research_authenticity() {
  local FILE="$1" LABEL="$2"
  [ ! -f "$FILE" ] && return

  # Check for actual quotes (text in quotation marks, 10+ chars = real customer language)
  QUOTE_COUNT=$(grep -oE '"[^"]{10,}"' "$FILE" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$QUOTE_COUNT" -lt 5 ]; then
    echo "  FAIL: $LABEL has only $QUOTE_COUNT quoted strings (need 5+). No real customer quotes = fabricated research."
    ((ERRORS++))
  else
    echo "  OK: $LABEL has $QUOTE_COUNT quoted strings (real customer language present)"
  fi

  # Check for specific numbers — prices, review counts, percentages, timeframes
  NUMBER_COUNT=$(grep -oE '\b[0-9]+(\.[0-9]+)?%|\$[0-9]+|[0-9]+ reviews|[0-9]+ stars|[0-9]+k\b|[0-9]+\.[0-9]+ (stars|rating)|[0-9]+ (customers|buyers|shoppers)' "$FILE" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$NUMBER_COUNT" -lt 3 ]; then
    echo "  WARN: $LABEL has only $NUMBER_COUNT specific numbers (prices/review counts/percentages). Real research has data."
  fi

  # Check for URL/source evidence
  URL_COUNT=$(grep -cE 'https?://|reddit\.com|amazon\.com|trustpilot|etsy\.com|reviews\.io|yotpo' "$FILE" 2>/dev/null || echo "0")
  if [ "$URL_COUNT" -lt 1 ]; then
    echo "  WARN: $LABEL has no URL sources. Research should cite where data was scraped from."
  fi

  # Check for SOURCES SCRAPED section — mandatory per upgraded agent prompts
  if ! grep -qiE "SOURCES SCRAPED|Sources Scraped|SOURCES:" "$FILE" 2>/dev/null; then
    echo "  WARN: $LABEL missing SOURCES SCRAPED section. Agents must list what they actually scraped."
  fi
}

# ──────────────────────────────────────────
# RESEARCH DEPTH (after Phase 2)
# ──────────────────────────────────────────
check_research() {
  echo "=== RESEARCH DEPTH CHECK ==="
  for f in competitor-analysis avatar-research product-research social-proof; do
    FILE="${PROJECT_DIR}/research/${f}.md"
    if [ ! -f "$FILE" ]; then
      echo "  FAIL: ${f}.md missing"
      ((ERRORS++))
      continue
    fi

    LINES=$(wc -l < "$FILE" | tr -d ' ')
    WORDS=$(wc -w < "$FILE" | tr -d ' ')

    # Line count (existing check is 50 — keep that but also check words)
    if [ "$LINES" -lt 50 ]; then
      echo "  FAIL: ${f}.md only $LINES lines (need 50+)"
      ((ERRORS++))
    fi

    # Word count — real research is 500+ words, thin filler is <300
    if [ "$WORDS" -lt 400 ]; then
      echo "  FAIL: ${f}.md only $WORDS words (need 400+). Too shallow."
      ((ERRORS++))
    else
      echo "  OK: ${f}.md ($LINES lines, $WORDS words)"
    fi

    check_generic "$FILE" "$f"

    # NEW: authenticity checks for every research file
    check_research_authenticity "$FILE" "$f"
  done

  # Avatar research must have specific sections
  AVATAR="${PROJECT_DIR}/research/avatar-research.md"
  if [ -f "$AVATAR" ]; then
    # Check for pain/fear/desire/objection content
    PAIN=$(grep -ciE "pain|frustrat|fear|worry|struggle|anxiety|hate" "$AVATAR" || echo "0")
    DESIRE=$(grep -ciE "desire|want|wish|dream|aspir|crave|need" "$AVATAR" || echo "0")
    OBJECTION=$(grep -ciE "objection|concern|hesitat|doubt|skeptic|but what if|expensive|scam" "$AVATAR" || echo "0")

    if [ "$PAIN" -lt 3 ]; then
      echo "  WARN: avatar-research.md has weak pain coverage ($PAIN mentions)"
    fi
    if [ "$OBJECTION" -lt 2 ]; then
      echo "  WARN: avatar-research.md has weak objection coverage ($OBJECTION mentions)"
    fi

    # NEW: avatar must have real customer questions (question marks = authentic voice)
    QUESTION_COUNT=$(grep -c "?" "$AVATAR" 2>/dev/null || echo "0")
    if [ "$QUESTION_COUNT" -lt 3 ]; then
      echo "  WARN: avatar-research.md has only $QUESTION_COUNT question marks. Real customer language includes questions they ask."
    fi
  fi

  # NEW: competitor analysis must cite real brand names
  COMPETITOR="${PROJECT_DIR}/research/competitor-analysis.md"
  if [ -f "$COMPETITOR" ]; then
    # Look for capitalized brand-name patterns near competitor context
    BRAND_NAMES=$(grep -cE '\b[A-Z][a-z]+ (Brand|Collection|Sweater|Shirt|Hoodie|Jacket|Bag|Shoe|Sneaker|Dress|Top|Pant|Jean|Coat|Vest|Hat|Cap)\b|\b(Zara|H&M|Shein|ASOS|Uniqlo|Gap|Forever 21|Urban Outfitters|Free People|Anthropologie|Madewell|Everlane|Reformation|Lululemon|Nike|Adidas|Amazon Essentials)\b' "$COMPETITOR" 2>/dev/null || echo "0")
    if [ "$BRAND_NAMES" -lt 2 ]; then
      echo "  WARN: competitor-analysis.md has only $BRAND_NAMES recognizable brand name references. Need real competitor names, not 'Competitor A'."
    fi
  fi

  echo ""
}

# ──────────────────────────────────────────
# COUNCIL DEPTH (after Phase 3)
# ──────────────────────────────────────────
check_council() {
  echo "=== COUNCIL DEPTH CHECK ==="

  # Check all 7 guru files
  for name in brunson halbert kennedy hormozi schwartz abraham kern; do
    FILE="${PROJECT_DIR}/council/${name}-r1.md"
    if [ ! -f "$FILE" ]; then
      echo "  FAIL: ${name}-r1.md missing"
      ((ERRORS++))
      continue
    fi
    WORDS=$(wc -w < "$FILE" | tr -d ' ')
    if [ "$WORDS" -lt 200 ]; then
      echo "  FAIL: ${name}-r1.md only $WORDS words (need 200+). Guru skimmed."
      ((ERRORS++))
    else
      echo "  OK: ${name}-r1.md ($WORDS words)"
    fi
  done

  # Check COUNCIL-DECISIONS.md
  DECISIONS="${PROJECT_DIR}/COUNCIL-DECISIONS.md"
  if [ ! -f "$DECISIONS" ]; then
    echo "  FAIL: COUNCIL-DECISIONS.md missing"
    ((ERRORS++))
  else
    # Check critical variables exist
    CRITICAL_KEYS="BIG_DOMINO HEADLINE_HOOK SECRET_1_FALSE_BELIEF SECRET_2_FALSE_BELIEF SECRET_3_FALSE_BELIEF GUARANTEE_NAME FEEL_UNDERSTOOD_LINE DREAM_OUTCOME_STATEMENT"
    MISSING_KEYS=0
    for key in $CRITICAL_KEYS; do
      if ! grep -q "^${key}:" "$DECISIONS" 2>/dev/null; then
        echo "  FAIL: $key missing from COUNCIL-DECISIONS.md"
        ((MISSING_KEYS++))
      fi
    done
    if [ "$MISSING_KEYS" -eq 0 ]; then
      echo "  OK: All critical council keys present"
    else
      ((ERRORS += MISSING_KEYS))
    fi

    # Check decisions aren't thin
    D_WORDS=$(wc -w < "$DECISIONS" | tr -d ' ')
    if [ "$D_WORDS" -lt 300 ]; then
      echo "  FAIL: COUNCIL-DECISIONS.md only $D_WORDS words. Synthesis was shallow."
      ((ERRORS++))
    fi
    check_generic "$DECISIONS" "COUNCIL-DECISIONS"
  fi
  echo ""
}

# ──────────────────────────────────────────
# COPY DEPTH (after Phase 4)
# ──────────────────────────────────────────
check_copy() {
  echo "=== COPY DEPTH CHECK ==="

  CONFIG="${PROJECT_DIR}/product.config"
  if [ ! -f "$CONFIG" ]; then
    echo "  FAIL: product.config missing"
    ((ERRORS++))
    return
  fi

  # Source the config to check variable values
  set +e
  source "$CONFIG" 2>/dev/null
  set -e

  # Headline must have substance
  HOOK_WORDS=$(echo "$HEADLINE_HOOK" | wc -w | tr -d ' ')
  if [ "$HOOK_WORDS" -lt 4 ]; then
    echo "  FAIL: HEADLINE_HOOK is $HOOK_WORDS words (need 4+)"
    ((ERRORS++))
  else
    echo "  OK: HEADLINE_HOOK ($HOOK_WORDS words)"
  fi

  # Founder story elements must have depth
  for var in FOUNDER_BACKSTORY FOUNDER_WALL FOUNDER_EPIPHANY FOUNDER_PLAN FOUNDER_TRANSFORMATION; do
    VAL=$(eval echo \"\$$var\" 2>/dev/null)
    W=$(echo "$VAL" | wc -w | tr -d ' ')
    if [ "$W" -lt 10 ]; then
      echo "  FAIL: $var is $W words (need 10+). Founder story too thin."
      ((ERRORS++))
    fi
  done

  # 3 Secrets must have false beliefs AND truths with substance
  for n in 1 2 3; do
    FB_VAR="SECRET_${n}_FALSE_BELIEF"
    TR_VAR="SECRET_${n}_TRUTH"
    FB=$(eval echo \"\$$FB_VAR\" 2>/dev/null)
    TR=$(eval echo \"\$$TR_VAR\" 2>/dev/null)
    FB_W=$(echo "$FB" | wc -w | tr -d ' ')
    TR_W=$(echo "$TR" | wc -w | tr -d ' ')
    if [ "$FB_W" -lt 4 ] || [ "$TR_W" -lt 4 ]; then
      echo "  FAIL: Secret $n too thin (belief: ${FB_W}w, truth: ${TR_W}w — need 4+ each)"
      ((ERRORS++))
    fi
  done

  # Testimonials — check all 12 exist and last isn't drastically shorter than first
  TESTI_EMPTY=0
  for n in 1 2 3 4 5 6 7 8 9 10 11 12; do
    Q_VAR="TESTIMONIAL_${n}_QUOTE"
    Q=$(eval echo \"\$$Q_VAR\" 2>/dev/null)
    Q_W=$(echo "$Q" | wc -w | tr -d ' ')
    if [ "$Q_W" -lt 8 ]; then
      ((TESTI_EMPTY++))
    fi
  done
  if [ "$TESTI_EMPTY" -gt 2 ]; then
    echo "  FAIL: $TESTI_EMPTY testimonials are too short (<8 words). Quality compression."
    ((ERRORS++))
  else
    echo "  OK: Testimonials have substance ($TESTI_EMPTY thin)"
  fi

  # FAQ answers must have depth
  FAQ_THIN=0
  for n in 1 2 3 4 5; do
    A_VAR="FAQ_ANSWER_${n}"
    A=$(eval echo \"\$$A_VAR\" 2>/dev/null)
    A_W=$(echo "$A" | wc -w | tr -d ' ')
    if [ "$A_W" -lt 15 ]; then
      ((FAQ_THIN++))
    fi
  done
  if [ "$FAQ_THIN" -gt 1 ]; then
    echo "  FAIL: $FAQ_THIN FAQ answers are too short (<15 words)"
    ((ERRORS++))
  else
    echo "  OK: FAQ answers have depth ($FAQ_THIN thin)"
  fi

  # Generic phrase check on entire config
  check_generic "$CONFIG" "product.config"

  echo ""
}

# ──────────────────────────────────────────
# RUN
# ──────────────────────────────────────────
case "$MODE" in
  research) check_research ;;
  council)  check_council ;;
  copy)     check_copy ;;
  all)      check_research; check_council; check_copy ;;
  *)        echo "Usage: validate-kitten-depth.sh [research|council|copy|all] [project-dir]"; exit 1 ;;
esac

if [ "$ERRORS" -gt 0 ]; then
  echo "=== DEPTH VALIDATION FAILED ($ERRORS errors) ==="
  echo "Fix issues above. Do NOT proceed to next phase."
  exit 1
else
  echo "=== DEPTH VALIDATION PASSED ==="
  exit 0
fi
