# Image Mapping Guide

This document defines EXACTLY where each image goes. Follow this precisely.

---

## Required Images Overview

| Folder               | Files Needed | Purpose                              |
| -------------------- | ------------ | ------------------------------------ |
| images/product/      | 6 images     | Hero carousel, CTA, FAQ              |
| images/testimonials/ | 25 images    | Features, Secrets, Testimonial cards |
| images/founder/      | 1 image      | Founder story section                |
| images/order-bump/   | 1 image      | Order bump product                   |
| images/comparison/   | 2 images     | Before/After comparison              |
| images/awards/       | 5 images     | Awards carousel                      |

---

## Product Images (images/product/)

**Naming:** `product-01.webp` through `product-06.webp`

| File            | Used In                                    | Section                      |
| --------------- | ------------------------------------------ | ---------------------------- |
| product-01.webp | Hero carousel (main), OG image, Size chart | First image visitor sees     |
| product-02.webp | Hero carousel                              | Gallery                      |
| product-03.webp | Hero carousel, Comparison section          | Gallery + "After" comparison |
| product-04.webp | Hero carousel, Slideshow 1                 | Gallery                      |
| product-05.webp | Hero carousel, Slideshow 2, Multirow       | Gallery                      |
| product-06.webp | Hero carousel, CTA banner, FAQ image       | Multiple sections            |

**Requirements:**

- Format: WebP
- Dimensions: 1000x1000px minimum (square preferred)
- File size: Under 200KB each
- Content: Product shots on clean background

---

## Testimonial Images (images/testimonials/)

**Naming:** `testimonial-01.webp` through `testimonial-25.webp`

### Reserved Images (01-06) - DO NOT USE FOR TESTIMONIAL CARDS

| File                | Used In          | Purpose                  |
| ------------------- | ---------------- | ------------------------ |
| testimonial-01.webp | Feature Card 1   | FIBS feature image       |
| testimonial-02.webp | Feature Card 2   | FIBS feature image       |
| testimonial-03.webp | Feature Card 3   | FIBS feature image       |
| testimonial-04.webp | Secret 1 Section | Vehicle objection image  |
| testimonial-05.webp | Secret 2 Section | Internal objection image |
| testimonial-06.webp | Secret 3 Section | External objection image |

### Testimonial Card Images (07-18)

| File                | Variable             | Used In                                |
| ------------------- | -------------------- | -------------------------------------- |
| testimonial-07.webp | TESTIMONIAL_1_IMAGE  | Testimonial Card 1                     |
| testimonial-08.webp | TESTIMONIAL_2_IMAGE  | Testimonial Card 2                     |
| testimonial-09.webp | TESTIMONIAL_3_IMAGE  | Testimonial Card 3                     |
| testimonial-10.webp | TESTIMONIAL_4_IMAGE  | Testimonial Card 4                     |
| testimonial-11.webp | TESTIMONIAL_5_IMAGE  | Testimonial Card 5                     |
| testimonial-12.webp | TESTIMONIAL_6_IMAGE  | Testimonial Card 6                     |
| testimonial-13.webp | TESTIMONIAL_7_IMAGE  | Testimonial Card 7                     |
| testimonial-14.webp | TESTIMONIAL_8_IMAGE  | Testimonial Card 8                     |
| testimonial-15.webp | TESTIMONIAL_9_IMAGE  | Testimonial Card 9                     |
| testimonial-16.webp | TESTIMONIAL_10_IMAGE | Testimonial Card 10                    |
| testimonial-17.webp | TESTIMONIAL_11_IMAGE | Testimonial Card 11                    |
| testimonial-18.webp | TESTIMONIAL_12_IMAGE | Testimonial Card 12 + Custom Section 1 |

**Note:** testimonial-18 is used in both Testimonial Card 12 AND Custom Section 1 (same image, two places).

### Additional Images (19+)

| File                | Variable               | Used In          |
| ------------------- | ---------------------- | ---------------- |
| testimonial-19.webp | CUSTOM_SECTION_IMAGE_2 | Custom section 2 |

### Copywriting Note (NOT technical requirement)

When writing testimonial COPY (not images), distribute by secret:

- Testimonials 1-4: Address Secret 1 (Vehicle objection)
- Testimonials 5-8: Address Secret 2 (Internal objection)
- Testimonials 9-12: Address Secret 3 (External objection)

This is a copywriting guideline, not an image placement rule.

**Requirements:**

- Format: WebP
- Dimensions: 800x800px minimum
- Content: Person using/wearing product OR product in lifestyle context
- Style: Authentic, user-generated look (not overly polished)

---

## Founder Image (images/founder/)

**Naming:** `founder-01.webp`

| File            | Used In               |
| --------------- | --------------------- |
| founder-01.webp | Founder story section |

**Requirements:**

- Format: WebP
- Dimensions: 600x600px minimum
- Content: Founder/brand owner portrait or lifestyle shot
- Style: Approachable, relatable

---

## Order Bump Image (images/order-bump/)

**Naming:** `order-bump-01.webp`

| File               | Used In                     |
| ------------------ | --------------------------- |
| order-bump-01.webp | Order bump checkbox section |

**Requirements:**

- Format: WebP
- Dimensions: 400x400px minimum
- Content: The bonus/add-on product
- Style: Clear product shot

---

## Comparison Image (images/comparison/)

**Naming:** `comparison-01.webp` (single combined before/after graphic)

| File               | Used In            | Purpose                                        |
| ------------------ | ------------------ | ---------------------------------------------- |
| comparison-01.webp | Comparison section | Combined before/after showing clear difference |

**Requirements:**

- Format: WebP
- Dimensions: 1100x600px minimum (wide format for side-by-side)
- Content: Single image showing "Before" on left, "After" on right
- Style: Clear visual contrast between old way (pain) and new way (pleasure)
- Text overlays welcome (e.g., "Before" / "After" labels)

---

## Awards Images (images/awards/)

**Naming:** `awards-1.webp` through `awards-5.webp`

| File          | Used In                |
| ------------- | ---------------------- |
| awards-1.webp | Awards carousel slot 1 |
| awards-2.webp | Awards carousel slot 2 |
| awards-3.webp | Awards carousel slot 3 |
| awards-4.webp | Awards carousel slot 4 |
| awards-5.webp | Awards carousel slot 5 |

**Requirements:**

- Format: WebP
- Dimensions: 200x100px minimum
- Content: Award badges, trust seals, certifications
- Style: Clean, recognizable logos

---

## Hero Carousel Behavior

The hero carousel (product gallery) works as follows:

1. **Desktop:** Shows thumbnails on left, main image on right
2. **Mobile:** Swipeable carousel
3. **Images 1-6** display in order
4. **First image** (product-01) is the default/hero

**No configuration needed** - just place images correctly named.

---

## Validation Checklist

Before running build, verify:

- [ ] images/product/ has 6 images named product-01 to product-06.webp
- [ ] images/testimonials/ has 25 images named testimonial-01 to testimonial-25.webp
- [ ] images/founder/ has founder-01.webp
- [ ] images/order-bump/ has order-bump-01.webp
- [ ] images/comparison/ has comparison-01.webp (combined before/after)
- [ ] images/awards/ has awards-1 to awards-5.webp (optional)
- [ ] All images are WebP format
- [ ] All images are under 200KB

---

## Quick Reference

```
images/
├── product/
│   ├── product-01.webp  ← Hero main, OG image
│   ├── product-02.webp  ← Gallery
│   ├── product-03.webp  ← Gallery + Comparison
│   ├── product-04.webp  ← Gallery + Slideshow
│   ├── product-05.webp  ← Gallery + Slideshow + Multirow
│   └── product-06.webp  ← Gallery + CTA + FAQ
├── testimonials/
│   ├── testimonial-01.webp  ← Feature 1 (FIBS)
│   ├── testimonial-02.webp  ← Feature 2 (FIBS)
│   ├── testimonial-03.webp  ← Feature 3 (FIBS)
│   ├── testimonial-04.webp  ← Secret 1 image
│   ├── testimonial-05.webp  ← Secret 2 image
│   ├── testimonial-06.webp  ← Secret 3 image
│   ├── testimonial-07.webp  ← Testimonial 1 (Secret 1 theme)
│   ├── testimonial-08.webp  ← Testimonial 2 (Secret 1 theme)
│   ├── testimonial-09.webp  ← Testimonial 3 (Secret 1 theme)
│   ├── testimonial-10.webp  ← Testimonial 4 (Secret 1 theme)
│   ├── testimonial-11.webp  ← Testimonial 5 (Secret 2 theme)
│   ├── testimonial-12.webp  ← Testimonial 6 (Secret 2 theme)
│   ├── testimonial-13.webp  ← Testimonial 7 (Secret 2 theme)
│   ├── testimonial-14.webp  ← Testimonial 8 (Secret 2 theme)
│   ├── testimonial-15.webp  ← Testimonial 9 (Secret 3 theme)
│   ├── testimonial-16.webp  ← Testimonial 10 (Secret 3 theme)
│   ├── testimonial-17.webp  ← Testimonial 11 (Secret 3 theme)
│   ├── testimonial-18.webp  ← Testimonial 12 (Secret 3 theme)
│   └── testimonial-19 to 25.webp  ← Extra testimonials
├── founder/
│   └── founder-01.webp  ← Founder story
├── order-bump/
│   └── order-bump-01.webp  ← Order bump product
├── comparison/
│   └── comparison-01.webp  ← Combined before/after graphic
└── awards/
    ├── awards-1.webp  ← Trust badge 1
    ├── awards-2.webp  ← Trust badge 2
    ├── awards-3.webp  ← Trust badge 3
    ├── awards-4.webp  ← Trust badge 4
    └── awards-5.webp  ← Trust badge 5
```
