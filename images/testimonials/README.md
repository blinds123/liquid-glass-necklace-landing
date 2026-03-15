# Testimonial Images Folder

This folder contains customer testimonial photos for the landing page.

## Structure

```
images/testimonials/
├── testimonial-01.webp    # Customer photo 1
├── testimonial-02.webp    # Customer photo 2
├── ... (through 25)
├── testimonial-25.webp    # Customer photo 25
└── overlayed/             # Bubble overlayed versions
    ├── testimonial-01_ttbubble.webp
    ├── testimonial-02_ttbubble.webp
    ├── ... (through 12)
    └── testimonial-12_ttbubble.webp
```

## Image Requirements

| Image | Size | Content | Notes |
|-------|------|---------|-------|
| testimonial-01 to 12 | 1024x1024 | Customer wearing product | Used in testimonials section |
| testimonial-13 to 25 | 1024x1024 | Customer wearing product | Used in Real People strip |

## Overlayed Images

The `overlayed/` folder contains bubble overlayed versions for testimonials 1-12.

**IMPORTANT:**
- Only testimonials 1-12 get bubble overlays
- Testimonials 13-25 are used RAW in the Real People strip
- Do NOT overlay testimonials 13-25

## Usage in HTML

| Section | Images Used |
|---------|-------------|
| Testimonials section | `overlayed/testimonial-01_ttbubble.webp` through `12_ttbubble.webp` |
| Real People strip | `testimonial-13.webp` through `25.webp` (RAW, no overlay) |

## Common Mistakes

❌ **WRONG:** Using product images in Real People section
✅ **RIGHT:** Use testimonial images (13-25)

❌ **WRONG:** Overlaying testimonials 13-25
✅ **RIGHT:** Only overlay testimonials 1-12

❌ **WRONG:** Using overlayed images in strip
✅ **RIGHT:** Use raw testimonial images in strip
