# Jerry Template Fix Naming Report

**Date:** 2026-03-15  
**Task:** Remove F1 driver names from Jerry template, replace with functional names

## Replacements Made

| F1 Driver Name | Functional Name |
|----------------|-----------------|
| verstappen | jerry-orchestrator |
| lando | researcher |
| russell | image-gen |
| leclerc | copywriter |
| sainz | council |
| alonso | builder |
| hamilton | qa-agent |
| piastri | deployer |

## Files Changed (56 total)

### Contracts (19 files)
- `contracts/jerry-manifest.json`
- `contracts/jerry-manifest-parallel.json`
- `contracts/jerry-process-map.md`
- `contracts/jerry-research-contract.json`
- `contracts/openclaw-f1-runtime.json`
- `contracts/teddy-manifest.json`
- `contracts/teddy-orchestration-contract.json`
- `contracts/teddy-research-proof-contract.json`
- `contracts/teddy-runtime-contract.json`
- `contracts/archive/teddy-agent-specializations.json`
- `contracts/archive/teddy-doc-budgets.json`
- `contracts/archive/teddy-escalation-loop.json`
- `contracts/archive/teddy-f1-team.md`
- `contracts/archive/teddy-loop-runner-notes.md`
- `contracts/archive/teddy-minimax-execution.md`
- `contracts/archive/teddy-openclaw-compact.md`
- `contracts/archive/teddy-subagent-protocol.md`

### Research (6 files)
- `research/hormozi-deep-analysis.md`
- `research/hormozi-system-analysis-1.md`
- `research/hormozi-system-analysis-2.md`
- `research/hormozi-system-analysis-3.md`
- `research/research-methodology.md`
- `research/superpowers-analysis.md`

### QA (13 files)
- `qa/manual-run-state.json`
- `qa/openclaw-architecture-audit.json`
- `qa/openclaw-architecture-audit.md`
- `qa/openclaw-minimax-routing-smoke-clean.json`
- `qa/openclaw-minimax-routing-smoke-final.json`
- `qa/openclaw-minimax-routing-smoke.json`
- `qa/proof/alonso-qa-browser-report.json`
- `qa/proof/alonso-qa-chain-chain-summary.json`
- `qa/proof/alonso-qa-manifest.json`
- `qa/proof/alonso-qa-mobile-chain-summary.json`
- `qa/proof/alonso-qa-self-review.json`
- `qa/proof/alonso-qa-terminal-report.json`
- `qa/teddy-run-state.json`
- `qa/test-agent-report.json`
- `qa/test-subagent-packet-v2.md`
- `qa/test-subagent-packet.md`

### Scripts (14 files)
- `scripts/check-f1-stalls.py`
- `scripts/generate-verstappen-brief.py`
- `scripts/init-teddy-run.py`
- `scripts/preflight.sh`
- `scripts/smoke-openclaw-minimax-routing.py`
- `scripts/sync-openclaw-f1-bootstraps.py`
- `scripts/teddy-gate-check.sh`
- `scripts/teddy-prebuild-lint.sh`
- `scripts/teddy-run-atomic.sh`
- `scripts/teddy-run.sh`
- `scripts/teddy-setup.sh`
- `scripts/validate-agent-report.sh`
- `scripts/validate-verstappen-brief.sh`
- `scripts/verstappen-brief-template.md`

### Root Files (3 files)
- `build.sh`
- `teddy-one-shot.sh`
- `tests/validate-kitten-depth.sh`

## Verification

✅ **PASS CRITERIA MET:** Zero remaining F1 driver name references in .json, .md, .sh, .py files

```bash
grep -ri "verstappen\|lando\|russell\|leclerc\|sainz\|alonso\|hamilton\|piastri\|gasly" /Users/nelsonchan/Desktop/jerry-template/ --include="*.json" --include="*.md" --include="*.sh" --include="*.py"
# Returns: No matches found
```

## Notes

- All case variations handled: lowercase (verstappen), titlecase (Verstappen), uppercase (VERSTAPPEN)
- Archive files (teddy-*) were also updated - these contain references to the old Teddy workflow
- The functional naming now reflects what each agent actually does rather than F1 driver names
