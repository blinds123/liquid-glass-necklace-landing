#!/usr/bin/env bash
# validate-jerry-orchestrator-brief.sh
# Validates a jerry-orchestrator task brief before spawning.
# Usage: ./scripts/validate-jerry-orchestrator-brief.sh <brief-file>
# Exit 0 = PASS, Exit 1 = FAIL with errors printed to stderr.

set -euo pipefail

BRIEF="${1:?Usage: $0 <brief-file>}"
ERRORS=0

fail() { echo "❌ FAIL: $1" >&2; ERRORS=$((ERRORS + 1)); }
pass() { echo "✅ PASS: $1" >&2; }

if [[ ! -f "$BRIEF" ]]; then
  echo "❌ FAIL: File not found: $BRIEF" >&2
  exit 1
fi

CONTENT=$(cat "$BRIEF")

# Check 1: jerry-orchestrator model = MiniMax (F1 team must be on MiniMax, Rex model is separate)
if echo "$CONTENT" | grep -qi "minimax.*M2.5\|MiniMax-M2.5\|minimax/MiniMax-M2.5"; then
  pass "Model is MiniMax M2.5"
else
  fail "Model not set to MiniMax M2.5"
fi

# Check 2: All 10 standard phases listed
PHASES=("research" "copy-framework" "template-prep" "image-pipeline" "build" "prebuild-lint" "static-qa" "local-browser-qa" "deploy" "video-verify")
for phase in "${PHASES[@]}"; do
  if echo "$CONTENT" | grep -qi "$phase"; then
    pass "Phase listed: $phase"
  else
    fail "Missing phase: $phase"
  fi
done

# Check 3: Continuous execution instruction
if echo "$CONTENT" | grep -qi "do not stop\|do not wait.*input\|execute all phases\|continuous"; then
  pass "Continuous execution instruction present"
else
  fail "Missing continuous execution instruction (need 'do not stop' or 'execute all phases')"
fi

# Check 4: minimax-agent-comm skill reference
if echo "$CONTENT" | grep -qi "minimax-agent-comm"; then
  pass "minimax-agent-comm skill referenced"
else
  fail "Missing minimax-agent-comm skill reference"
fi

# Check 5: runware-prompter skill reference
if echo "$CONTENT" | grep -qi "runware-prompter\|runware.*prompt\|runware.*skill"; then
  pass "runware-prompter skill referenced"
else
  fail "Missing runware-prompter skill reference"
fi

# Check 6: Inline subagent brief rules (the 5 elements)
if echo "$CONTENT" | grep -qi "task description\|input files.*paths\|output format\|pass criteria\|error handling"; then
  pass "Inline subagent brief rules present"
else
  fail "Missing inline subagent brief rules (task description, input files, output format, pass criteria, error handling)"
fi

# Check 7: Inline Runware rules
if echo "$CONTENT" | grep -qi "35.*prompt\|35.*image\|6 product.*25 testimonial"; then
  pass "Inline Runware rules present (35 images)"
else
  fail "Missing inline Runware rules (need 35 images specification)"
fi

# Check 8: Forbidden phrases
FORBIDDEN=("report back when complete" "start with research phase and report back" "stop after research")
for phrase in "${FORBIDDEN[@]}"; do
  if echo "$CONTENT" | grep -qi "$phrase"; then
    fail "Forbidden phrase found: '$phrase'"
  fi
done
pass "No forbidden phrases detected"

# Check 9: task packet template reference
if echo "$CONTENT" | grep -qi "teddy-subagent-packet-template\|packet template"; then
  pass "Subagent packet template referenced"
else
  fail "Missing subagent packet template reference"
fi

# Check 10: validate-agent-report.sh reference
if echo "$CONTENT" | grep -qi "validate-agent-report"; then
  pass "Agent report validator referenced"
else
  fail "Missing validate-agent-report.sh reference"
fi

echo "" >&2
if [[ $ERRORS -gt 0 ]]; then
  echo "❌ VALIDATION FAILED: $ERRORS error(s) found" >&2
  exit 1
else
  echo "✅ ALL CHECKS PASSED — brief is valid for spawn" >&2
  exit 0
fi
