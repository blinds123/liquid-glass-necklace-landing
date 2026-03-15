#!/bin/bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 path/to/report.json"
  exit 1
fi

report="$1"

if [ ! -f "$report" ]; then
  echo "FAIL: report not found: $report"
  exit 1
fi

required_keys=(
  phase
  owner
  task
  status
  verdict_reason
  confidence
  inputs_used
  files_touched
  artifacts
  findings
  evidence
  blocking
  next_action
)

for key in "${required_keys[@]}"; do
  if ! rg -q "\"$key\"" "$report"; then
    echo "FAIL: missing key: $key"
    exit 1
  fi
done

if ! rg -q '"status"[[:space:]]*:[[:space:]]*"(pass|fail|blocked)"' "$report"; then
  echo "FAIL: status must be pass, fail, or blocked"
  exit 1
fi

python3 - "$report" <<'PY'
import json
import sys

path = sys.argv[1]
report = json.load(open(path, encoding="utf-8"))
errors = []

def require(condition, message):
    if not condition:
        errors.append(message)

require(isinstance(report.get("verdict_reason"), str) and report["verdict_reason"].strip(), "verdict_reason must be non-empty")
confidence = report.get("confidence")
require(isinstance(confidence, (int, float)) and 0 <= confidence <= 1, "confidence must be a number between 0 and 1")
require(isinstance(report.get("inputs_used"), list), "inputs_used must be an array")

evidence = report.get("evidence")
require(isinstance(evidence, dict), "evidence must be an object")
if isinstance(evidence, dict):
    for key in ["source_urls", "search_queries", "browser_checks", "raw_inputs_checked", "subagent_reports"]:
        require(isinstance(evidence.get(key), list), f"evidence.{key} must be an array")

phase = report.get("phase")
status = report.get("status")
owner = report.get("owner")
artifacts = report.get("artifacts") or []

if status == "pass" and isinstance(evidence, dict):
    if phase == "research":
        require(len(evidence["source_urls"]) >= 2, "research pass requires at least 2 evidence.source_urls entries")
        require(len(evidence["raw_inputs_checked"]) >= 1, "research pass requires evidence.raw_inputs_checked")
        require((len(evidence["search_queries"]) + len(evidence["browser_checks"])) >= 1, "research pass requires search_queries or browser_checks")
        if owner == "researcher":
            require(len(evidence["subagent_reports"]) >= 2, "researcher research pass requires at least 2 evidence.subagent_reports")
    if phase in ("local-browser-qa", "live-browser-qa"):
        require(len(artifacts) >= 1, f"{phase} pass requires screenshot or report artifacts")

if errors:
    for error in errors:
        print(f"FAIL: {error}")
    raise SystemExit(1)

print("PASS: report evidence checks passed")
PY

echo "PASS: report matches Teddy handoff schema"
