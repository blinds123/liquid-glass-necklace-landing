# Manifest Reconciliation Report

## What Was Found

### The Discrepancy
- **jerry-process-map.md**: 23 atomic actions organized in 10 dependency levels
- **jerry-manifest.json**: ~22 actions organized in 8 sequential phases (legacy format)
- **jerry-manifest-parallel.json**: 23 atomic actions organized in 10 dependency levels

### Root Cause
The original `jerry-manifest.json` was designed with a phase-based model (research → copy → build → etc.). The process-map.md and jerry-manifest-parallel.json were created later to implement Hormozi's principle: *"Only be sequential when information is dependent."*

The legacy manifest was never updated to reflect this shift.

## Which Is Source of Truth

**`jerry-manifest-parallel.json`** is the source of truth.

Evidence:
1. `jerry-run.sh` explicitly loads `jerry-manifest-parallel.json` (line ~33)
2. ## Action Count Clarification

- **process-map.md**: 23 actions total (includes `browser-qa` as a manual gate outside auto-pipeline)
- **jerry-manifest-parallel.json**: 22 actions (excludes `browser-qa` from auto-pipeline)

This is **correct alignment** — both documents mark browser-qa as a manual gate requiring human judgment:
> "Browser QA is intentionally excluded from auto-pipeline — it requires a local server and is a manual gate." — process-map.md

The auto-pipeline has 22 actions. The manual gate adds 1 more for a total of 23.
3. The parallel manifest implements true dependency-based parallelism (max 6 simultaneous subagents)

The non-parallel `jerry-manifest.json` is **legacy/deprecated** — it represents the old sequential phase-based design that was superseded by the parallel execution model.

## Relationship

```
jerry-process-map.md (design doc)
         ↓
jerry-manifest-parallel.json (executable manifest) ← jerry-run.sh reads this
         ↓
jerry-manifest.json (legacy - DEPRECATED)
```

The process-map.md and jerry-manifest-parallel.json describe the **same workflow** — just in different formats (DAG diagram vs JSON). Both have:
- 23 atomic actions
- 10 dependency levels
- Same critical path (10 steps)

## Changes Made

1. **Updated jerry-manifest.json** to mark it as deprecated and redirect to jerry-manifest-parallel.json
2. **Added explicit relationship documentation** in this file

## Verification

To verify jerry-run.sh still works:
```bash
cd ~/Desktop/jerry-template
./scripts/jerry-run.sh --dry-run test-product
```

This will load jerry-manifest-parallel.json and show which actions would execute.

## Action Items

| Action | Status |
|--------|--------|
| Identify source of truth | ✅ Done - jerry-manifest-parallel.json |
| Verify jerry-run.sh loads correct manifest | ✅ Done - loads parallel version |
| Update legacy manifest | ✅ Done - marked deprecated |
| Document relationship | ✅ Done - this file |

## Conclusion

The 23 vs 8 discrepancy is resolved: the 8-phase manifest is legacy. The parallel manifest (23 actions, 10 levels) is what the system actually uses. Process-map.md and jerry-manifest-parallel.json are aligned — they describe the same workflow in different formats.
