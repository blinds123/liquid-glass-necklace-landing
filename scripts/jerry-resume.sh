#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
# JERRY RESUME — Resume a failed or interrupted Jerry pipeline
#
# Reads .tasks.json to find the last incomplete level,
# then re-launches jerry-run.sh from that level.
#
# Usage:
#   ./jerry-resume.sh <product-name>
#   ./jerry-resume.sh <product-name> [--from-level N]
#   ./jerry-resume.sh <product-name> [--retry-failed]
# ═══════════════════════════════════════════════════════════════════

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TASKS_FILE="$TEMPLATE_DIR/.tasks.json"
JERRY_RUN="$SCRIPT_DIR/jerry-run.sh"

# ─── Colors ───────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ─── Args ─────────────────────────────────────────────────────
PRODUCT_NAME=""
FROM_LEVEL=""
RETRY_FAILED=false
DRY_RUN=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --from-level)  FROM_LEVEL="$2"; shift 2 ;;
        --retry-failed) RETRY_FAILED=true; shift ;;
        --dry-run)     DRY_RUN=true; shift ;;
        -h|--help)
            echo "Usage: $0 <product-name> [--from-level N] [--retry-failed] [--dry-run]"
            exit 0
            ;;
        -*)            echo "Unknown flag: $1"; exit 1 ;;
        *)
            if [[ -z "$PRODUCT_NAME" ]]; then
                PRODUCT_NAME="$1"
            fi
            shift
            ;;
    esac
done

if [[ -z "$PRODUCT_NAME" ]]; then
    echo "❌ Product name required"
    echo "Usage: $0 <product-name> [--from-level N] [--retry-failed]"
    exit 1
fi

# ─── Check .tasks.json ────────────────────────────────────────

if [[ ! -f "$TASKS_FILE" ]]; then
    echo -e "${RED}❌ No .tasks.json found at $TASKS_FILE${NC}"
    echo "   Run jerry-run.sh first to create initial state."
    exit 1
fi

echo -e "${BOLD}${CYAN}"
echo "═══════════════════════════════════════════════════════════"
echo "  JERRY RESUME"
echo "  Product: $PRODUCT_NAME"
echo "═══════════════════════════════════════════════════════════"
echo -e "${NC}"

# ─── Analyze State ────────────────────────────────────────────
ANALYSIS=$(python3 -c "
import json, sys
with open('$TASKS_FILE') as f:
    tasks = json.load(f)

levels = tasks.get('levels', {})
resume_level = None
for lid in sorted(levels.keys()):
    ldata = levels[lid]
    actions = ldata.get('actions', {})
    if actions and not all(a.get('status') == 'pass' for a in actions.values()):
        resume_level = lid
        break

if resume_level:
    print(f'RESUME_LEVEL={resume_level}')
else:
    print('ALL_COMPLETE=true')

deployed_url = tasks.get('deployed_url', '')
if deployed_url:
    print(f'DEPLOYED_URL={deployed_url}')
" 2>/dev/null)

# Parse analysis
RESUME_LEVEL=$(echo "$ANALYSIS" | grep "RESUME_LEVEL=" | sed 's/RESUME_LEVEL=//' || true)
ALL_COMPLETE=$(echo "$ANALYSIS" | grep "ALL_COMPLETE=" | sed 's/ALL_COMPLETE=//' || true)
DEPLOYED_URL=$(echo "$ANALYSIS" | grep "DEPLOYED_URL=" | sed 's/DEPLOYED_URL=//' || true)

# Override with --from-level if specified
if [[ -n "$FROM_LEVEL" ]]; then
    RESUME_LEVEL="$FROM_LEVEL"
    echo -e "${YELLOW}⚠️  Overriding resume point to: $RESUME_LEVEL (--from-level)${NC}"
fi

# ─── Handle completion ────────────────────────────────────────

if [[ "$ALL_COMPLETE" == "true" ]]; then
    echo -e "${GREEN}✅ Pipeline already complete!${NC}"
    if [[ -n "$DEPLOYED_URL" ]]; then
        echo -e "${GREEN}   Deployed: $DEPLOYED_URL${NC}"
    fi
    
    if [[ "$RETRY_FAILED" == "true" ]]; then
        echo -e "${YELLOW}⚠️  --retry-failed: No failures to retry${NC}"
    fi
    exit 0
fi

if [[ -z "$RESUME_LEVEL" ]]; then
    echo -e "${RED}❌ Could not determine resume point${NC}"
    exit 1
fi

# ─── Retry failed actions ─────────────────────────────────────

if [[ "$RETRY_FAILED" == "true" ]]; then
    echo -e "${YELLOW}🔄 Resetting failed actions for retry...${NC}"
    
    python3 -c "
import json
with open('$TASKS_FILE') as f:
    tasks = json.load(f)

reset_count = 0
for lid, ldata in tasks.get('levels', {}).items():
    for aid, adata in ldata.get('actions', {}).items():
        if adata.get('status') in ('fail', 'NEEDS_CONTEXT'):
            adata['status'] = 'pending'
            adata['detail'] = 'Reset for retry'
            reset_count += 1

with open('$TASKS_FILE', 'w') as f:
    json.dump(tasks, f, indent=2)

print(f'Reset {reset_count} failed actions to pending')
"
fi

# ─── Resume ───────────────────────────────────────────────────

echo ""
echo -e "${CYAN}🔄 Resuming from level: ${BOLD}$RESUME_LEVEL${NC}"
echo ""

# Get original args from .tasks.json
COMPETITION_URL=$(python3 -c "
import json
with open('$TASKS_FILE') as f:
    tasks = json.load(f)
print(tasks.get('competition_url', ''))
" 2>/dev/null || echo "")

PRODUCT_KEYWORDS=$(python3 -c "
import json
with open('$TASKS_FILE') as f:
    tasks = json.load(f)
print(tasks.get('product_keywords', ''))
" 2>/dev/null || echo "")

if [[ "$DRY_RUN" == "true" ]]; then
    echo -e "${BLUE}📋 Would run: $JERRY_RUN --level $RESUME_LEVEL --resume $PRODUCT_NAME $COMPETITION_URL $PRODUCT_KEYWORDS${NC}"
    exit 0
fi

# Re-launch jerry-run.sh from the resume level
exec "$JERRY_RUN" \
    --level "$RESUME_LEVEL" \
    --resume \
    "$PRODUCT_NAME" \
    "$COMPETITION_URL" \
    "$PRODUCT_KEYWORDS"
