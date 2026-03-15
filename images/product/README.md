# Product Images Folder

This folder contains the main product shots for the landing page.

## Structure

```
images/product/
├── product-01.webp        # Hero shot 1 (with model)
├── product-02.webp        # Hero shot 2
├── product-03.webp        # Hero shot 3
├── product-04.webp        # Hero shot 4
├── product-05.webp        # Hero shot 5
├── product-06.webp        # Hero shot 6
├── bundle-01.webp         # Bundle image (2 products, no model)
├── comparison-01.webp     # Before/after comparison
├── orderbump-01.webp      # Order bump product (accessory)
└── overlayed/             # Bubble overlayed versions
    ├── product-01_ttbubble.webp
    ├── product-02_ttbubble.webp
    ├── product-03_ttbubble.webp
    ├── product-04_ttbubble.webp
    ├── product-05_ttbubble.webp
    └── product-06_ttbubble.webp
```

## Image Requirements

| Image | Size | Content | Notes |
|-------|------|---------|-------|
| product-01 to 06 | 1024x1024 | Product with model | Hero shots |
| bundle-01 | 1024x1024 | 2 products flat lay | NO model |
| comparison-01 | 1024x1024 | Before/after split | Single source policy |
| orderbump-01 | 1024x1024 | Accessory/add-on | Complementary product |

## Overlayed Images

The `overlayed/` folder contains bubble overlayed versions created by the bubble-overlay tool.

**IMPORTANT:**
- Do NOT manually create overlayed images
- Run `bubble-overlay generate` to create them
- product.config should keep `PRODUCT_IMAGE_1-6` on the clean product shots under `images/product/`
- Product overlays may exist as derivatives, but the canonical Teddy build does not use them

## Common Mistakes

❌ **WRONG:** Using bundle-01.webp for order bump
✅ **RIGHT:** Use orderbump-01.webp for order bump

❌ **WRONG:** Using product images in Real People section
✅ **RIGHT:** Use testimonial images in Real People section

❌ **WRONG:** Forgetting to run bubble-overlay
✅ **RIGHT:** Run bubble-overlay AFTER generating all raw images
