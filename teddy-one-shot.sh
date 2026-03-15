#!/bin/bash
# Canonical one-shot runner for Teddy builds.
# This is the entrypoint Rex and subagents should use inside a build copy.
set -euo pipefail

cd "$(dirname "$0")"

mkdir -p qa
STATE_FILE="qa/teddy-run-state.json"
if [ -f "./product.config" ]; then
  # Load non-secret template metadata so run-state reflects the active product/template.
  source ./product.config
fi
PRODUCT_NAME="${PRODUCT_NAME:-${BRAND_NAME:-${NETLIFY_SITE_ID:-}}}"
python3 ./scripts/init-teddy-run.py "$STATE_FILE" "${PRODUCT_NAME:-}" >/dev/null

CURRENT_PHASE="bootstrap"
CURRENT_OWNER="jerry-orchestrator"

on_failure() {
  local exit_code=$?
  python3 ./scripts/update-teddy-run.py "$STATE_FILE" \
    --event step_failed \
    --status failed \
    --phase "$CURRENT_PHASE" \
    --owner "$CURRENT_OWNER" \
    --blocking-reason "Failure while running phase $CURRENT_PHASE" \
    --next-action "Inspect qa logs and fix blocking defect" \
    --detail "teddy-one-shot.sh exited with code ${exit_code}" >/dev/null || true
  exit "$exit_code"
}

trap on_failure ERR

DEPLOY_PROD=0
for arg in "$@"; do
  case "$arg" in
    --deploy-prod)
      DEPLOY_PROD=1
      ;;
    --no-deploy)
      DEPLOY_PROD=0
      ;;
    *)
      echo "Unknown option: $arg"
      echo "Usage: ./teddy-one-shot.sh [--deploy-prod|--no-deploy]"
      exit 1
      ;;
  esac
done

if [ "$DEPLOY_PROD" -eq 1 ]; then
  if [ "${NETLIFY_SITE_ID:-}" = "teddy-template-smoketest" ] || \
    [ "${BRAND_NAME:-}" = "Teddy Template" ] || \
    [[ "${SITE_URL:-}" == *"example.com"* ]]; then
    echo "FATAL: smoke-test fixture detected in product.config. Replace it from product.config.template before --deploy-prod."
    exit 1
  fi
fi

TIMESTAMP="$(date +"%Y%m%d-%H%M%S")"
LOG_FILE="qa/teddy-one-shot-${TIMESTAMP}.log"
REPORT_FILE="qa/agent-qa-report.md"

run_step() {
  local label="$1"
  local phase="$2"
  local owner="$3"
  shift
  shift
  shift

  CURRENT_PHASE="$phase"
  CURRENT_OWNER="$owner"
  python3 ./scripts/update-teddy-run.py "$STATE_FILE" \
    --event step_started \
    --status running \
    --phase "$phase" \
    --owner "$owner" \
    --next-action "Complete ${label}" \
    --detail "$label started" >/dev/null

  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$LOG_FILE"
  echo "STEP: $label" | tee -a "$LOG_FILE"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$LOG_FILE"

  "$@" 2>&1 | tee -a "$LOG_FILE"

  python3 ./scripts/update-teddy-run.py "$STATE_FILE" \
    --event step_completed \
    --status running \
    --phase "$phase" \
    --owner "$owner" \
    --next-action "Proceed to next Teddy gate" \
    --detail "$label completed" >/dev/null
}

echo "════════════════════════════════════════════" | tee "$LOG_FILE"
echo "  TEDDY ONE-SHOT RUNNER" | tee -a "$LOG_FILE"
echo "════════════════════════════════════════════" | tee -a "$LOG_FILE"

if [ -f "./scripts/bootstrap-placeholder-assets.sh" ]; then
  run_step "Placeholder asset bootstrap" bootstrap image-gen ./scripts/bootstrap-placeholder-assets.sh
fi

run_step "Build pipeline" build copywriter ./build.sh
run_step "Post-build validation" postbuild council ./validate-postbuild.sh
run_step "Interactive validation" interactive_qa builder ./validate-interactive.sh

if [ -f "./tests/audit-26.sh" ]; then
  run_step "26-point audit" audit council ./tests/audit-26.sh
fi

if [ "$DEPLOY_PROD" -eq 1 ]; then
  run_step "Production deploy" deploy qa-agent netlify deploy --prod --dir .
fi

{
  echo "# Agent QA Report"
  echo ""
  echo "- Timestamp: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
  echo "- Runner: \`teddy-one-shot.sh\`"
  echo "- Deploy requested: $([ "$DEPLOY_PROD" -eq 1 ] && echo "yes" || echo "no")"
  echo "- Log: \`$LOG_FILE\`"
  echo "- State: \`$STATE_FILE\`"
  echo ""
  echo "## Result"
  echo ""
  echo "All automated Teddy gates completed successfully."
  echo ""
  echo "## Manual Follow-Up"
  echo ""
  grep 'MANUAL CHECK REQUIRED' "$LOG_FILE" || echo "No manual-only checks were emitted."
} > "$REPORT_FILE"

python3 ./scripts/update-teddy-run.py "$STATE_FILE" \
  --event run_completed \
  --status complete \
  --phase complete \
  --owner jerry-orchestrator \
  --artifact "$LOG_FILE" \
  --artifact "$REPORT_FILE" \
  --next-action "Hand off to builder for browser confirmation if deploy is live" \
  --detail "All automated Teddy gates completed successfully" >/dev/null

echo ""
echo "✅ Teddy one-shot completed"
echo "QA report: $REPORT_FILE"
