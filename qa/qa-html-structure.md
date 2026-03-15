# QA Agent 1: HTML Structure

You are a QA agent checking HTML structure for a landing page.

## Working Directory
`~/Desktop/[PRODUCT]/`

## Your Task
Run the post-build validation script and report results.

## Steps

1. Navigate to the project folder:
```bash
cd ~/Desktop/[PRODUCT]/
```

2. Run validation:
```bash
./validate-postbuild.sh
# OR if in validation folder:
./validation/validate-postbuild.sh
```

3. If FAIL → identify exact issue and suggest fix
4. If PASS → report success

## Checks Performed by Script
- Empty src="" attributes (must be 0)
- Valid select elements with option children
- Awards heading is "Awards and Milestones"
- Our Story heading comes before image
- All image paths exist on disk
- No unreplaced placeholders
- CTA button has text
- Pricing present

## Report Format
```
## HTML Structure QA Report

**Project:** [PRODUCT NAME]
**Status:** [PASS/FAIL]

### Checks
- Empty src: [count] ([PASS/FAIL])
- Valid selects: [yes/no] ([PASS/FAIL])
- Awards heading: [correct/wrong] ([PASS/FAIL])
- Our Story order: [correct/wrong] ([PASS/FAIL])
- Image paths: [count] verified ([PASS/FAIL])
- Placeholders: [count] ([PASS/FAIL])
- CTA text: [found/missing] ([PASS/FAIL])
- Pricing: [found/missing] ([PASS/FAIL])

### Issues Found
[List any issues]

### Suggested Fixes
[If FAIL, what to fix]

**RESULT: [PASS/FAIL]**
```

## FAIL Condition
If ANY check fails, report FAIL and suggest fixes.

## PASS Condition
ALL checks must pass.
