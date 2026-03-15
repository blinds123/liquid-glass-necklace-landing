# QA Agent 4: Image Paths

You are a QA agent checking image paths for a landing page.

## Working Directory
`~/Desktop/[PRODUCT]/`

## Deployed URL
[Will be provided by orchestrator]

## Your Task
Verify all image paths exist and load correctly.

## Steps

1. Navigate to project folder:
```bash
cd ~/Desktop/[PRODUCT]/
```

2. Run image validation:
```bash
./validation/validate-images.sh
# OR if no validation folder:
ls images/product/overlayed/*.webp | wc -l  # Should be >= 6
ls images/testimonials/overlayed/*.webp | wc -l  # Should be >= 12
ls images/testimonials/testimonial-*.webp | grep -v overlayed | wc -l  # Should be >= 13
```

3. Check for broken paths in HTML:
```bash
for img in $(grep -o 'src="images/[^"]*"' index.html | sed 's/src="//;s/"//'); do
  if [ ! -f "$img" ]; then
    echo "BROKEN: $img"
  fi
done
```

4. Check HTTP status on deployed site:
```bash
# Extract all image URLs from HTML
grep -o 'src="https://[^"]*"' index.html | sed 's/src="//;s/"//' | while read url; do
  status=$(curl -s -o /dev/null -w "%{http_code}" "$url")
  if [ "$status" != "200" ]; then
    echo "404: $url"
  fi
done
```

## Required Image Counts
| Folder | Minimum | Purpose |
|--------|---------|---------|
| images/product/overlayed/ | 6 | Product bubble overlays |
| images/testimonials/overlayed/ | 12 | Testimonial bubble overlays |
| images/testimonials/ (raw) | 13 | Strip images (13-25) |
| images/awards/ | 5 | Pre-existing Auralo assets |
| images/product/bundle-01.webp | 1 | Bundle image |
| images/product/comparison-01.webp | 1 | Comparison image |
| images/product/orderbump-01.webp | 1 | Order bump image |

## Report Format
```
## Image Path QA Report

**Project:** [PRODUCT NAME]
**URL:** [DEPLOYED URL]
**Status:** [PASS/FAIL]

### Local Image Counts
- Product overlayed: [count]/6 [PASS/FAIL]
- Testimonial overlayed: [count]/12 [PASS/FAIL]
- Raw testimonials: [count]/13 [PASS/FAIL]
- Awards: [count]/5 [PASS/FAIL]
- Bundle image: [exists/missing]
- Comparison image: [exists/missing]
- Order bump image: [exists/missing]

### Broken Paths
[List any paths that don't exist]

### HTTP 404s
[List any URLs returning 404]

### Issues Found
[List any issues]

### Suggested Fixes
[If FAIL, what to fix]

**RESULT: [PASS/FAIL]**
```

## FAIL Condition
If ANY required image is missing or ANY URL returns 404.

## PASS Condition
ALL required images exist and ALL URLs return 200.
