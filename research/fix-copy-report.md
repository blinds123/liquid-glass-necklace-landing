# Jerry Copy Fix Report

**Date:** 2026-03-15  
**Task:** Fix Jerry copy generation to be outcome-first and ban AI jargon

---

## Summary

Successfully updated the Jerry manifest to enforce outcome-first copy language and ban generic AI jargon.

---

## Changes Made

### Manifest Updated: `contracts/jerry-manifest-parallel.json`

Added to all 4 copy-writing actions:

| Action | Status |
|--------|--------|
| write-hero | ✅ Updated |
| write-features | ✅ Updated |
| write-faq | ✅ Updated |
| write-order-bump | ✅ Updated |

### Added to Each behavioral_spec:

1. **BANNED WORDS list** (15 terms):
   - game-changer, revolutionary, cutting-edge, innovative, leverage, utilize, seamless, comprehensive, robust, dynamic, empower, transform, elevate, next-level, best-in-class

2. **REQUIRED STYLE**:
   - Lead with OUTCOME (what buyer gets/experiences), not features
   - Use 'you' language
   - Short sentences
   - Specific numbers over vague claims

3. **EXAMPLE FORMAT**:
   - BAD: "This innovative product leverages cutting-edge technology"
   - GOOD: "You'll get 3x more compliments. Guaranteed or money back."

4. **Updated gate_criteria**:
   - Added: "NO banned words detected"
   - Added: "Every headline/feature title starts with benefit to buyer"

---

## Existing Copy Scan

**Directory:** `/Users/nelsonchan/Desktop/jerry-template/copy/`

Files checked:
- `copy-hero.json` — ✅ No banned words
- `copy-features.json` — ✅ No banned words
- `copy-faq.json` — ✅ No banned words
- `copy-order-bump.json` — ✅ No banned words
- `copy-testimonials.json` — ✅ No banned words

**Result:** Existing copy is clean. No banned words detected.

---

## Pass Criteria Status

| Criteria | Status |
|----------|--------|
| All 4+ copy actions have banned word list | ✅ PASS |
| All 4+ have outcome-first requirement | ✅ PASS |
| All 4+ have example format | ✅ PASS |
| Gate criteria updated | ✅ PASS |

---

## Files Modified

- `/Users/nelsonchan/Desktop/jerry-template/contracts/jerry-manifest-parallel.json`
