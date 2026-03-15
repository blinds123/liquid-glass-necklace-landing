# Runware Prompt Guide - Teddy Template

This guide explains how to generate images with DUAL references (model + product).

---

## Dual Reference System

Every image uses TWO reference images:

| Reference | Parameter | Source |
|-----------|-----------|--------|
| Product | `seedImage` | User uploads per build |
| Model (celebrity) | `controlImage` | teddy-template/model-references/ |

---

## API Call Format

```json
{
  "model": "runware:400@2",
  "seedImage": "/path/to/product-reference.jpg",
  "controlImage": "/path/to/model-references/XXX-celebrity-name.jpg",
  "positivePrompt": "woman wearing [PRODUCT], [celebrity description], lookalike, professional studio lighting, high quality, photorealistic",
  "negativePrompt": "blurry, low quality, distorted, watermark, text, cartoon",
  "seed": 12345,
  "numberOfResults": 1,
  "imageStrength": 0.6
}
```

---

## Image Types (31 Total)

### Product Images (1-6)
- **Purpose**: Show the product
- **Prompt**: Focus on product, model wearing/holding product
- **Model reference**: USE - show celebrity wearing product

### Testimonial Images (7-31)
- **Purpose**: Social proof with human faces
- **Prompt**: Focus on celebrity lookalike, natural expressions
- **Model reference**: USE - consistent celebrity face

---

## Celebrity Reference Mapping

| # | Celebrity | Reference File |
|---|-----------|---------------|
| 1 | Taylor Swift | model-references/001-taylor-swift.jpg |
| 2 | Selena Gomez | model-references/002-selena-gomez.jpg |
| 3 | Kylie Jenner | model-references/003-kylie-jenner.jpg |
| 4 | Hailey Bieber | model-references/004-hailey-bieber.jpg |
| 5 | Zendaya | model-references/005-zendaya.jpg |
| 6 | Sabrina Carpenter | model-references/006-sabrina-carpenter.jpg |
| 7 | Olivia Rodrigo | model-references/007-olivia-rodrigo.jpg |
| 8 | Billie Eilish | model-references/008-billie-eilish.jpg |
| 9 | Ariana Grande | model-references/009-ariana-grande.jpg |
| 10 | Rihanna | model-references/010-rihanna.jpg |
| 11 | Dua Lipa | model-references/011-dua-lipa.jpg |
| 12 | Jenna Ortega | model-references/012-jenna-ortega.jpg |
| 13 | Addison Rae | model-references/013-addison-rae.jpg |
| 14 | Charli D'Amelio | model-references/014-charli-damelio.jpg |
| 15 | Emma Chamberlain | model-references/015-emma-chamberlain.jpg |
| 16 | Alix Earle | model-references/016-alix-earle.jpg |
| 17 | Nara Smith | model-references/017-nara-smith.jpg |
| 18 | Kendall Jenner | model-references/018-kendall-jenner.jpg |
| 19 | Kim Kardashian | model-references/019-kim-kardashian.jpg |
| 20 | Tate McRae | model-references/020-tate-mcrae.jpg |
| 21 | Mikayla Nogueira | model-references/021-mikayla-nogueira.jpg |
| 22 | Madison Beer | model-references/022-madison-beer.jpg |
| 23 | Bella Poarch | model-references/023-bella-poarch.jpg |
| 24 | Alex Consani | model-references/024-alex-consani.jpg |
| 25 | Ice Spice | model-references/025-ice-spice.jpg |
| 26 | Avani Gregg | model-references/026-avani-gregg.jpg |
| 27 | Dixie D'Amelio | model-references/027-dixie-damelio.jpg |
| 28 | Leah Halton | model-references/028-leah-halton.jpg |
| 29 | Tammy Hembrow | model-references/029-tammy-hembrow.jpg |
| 30 | Maddie Ziegler | model-references/030-maddie-ziegler.jpg |
| 31 | Rosalía | model-references/031-rosalia.jpg |

---

## Prompt Templates

### Product Image Template (1-6)

```
[CELEBRITY NAME] lookalike woman wearing [PRODUCT NAME], 
professional studio lighting, high quality fashion photography, 
clean background, photorealistic, detailed face, natural expression
```

### Testimonial Image Template (7-31)

```
[CELEBRITY NAME] lookalike woman, smiling, natural expression,
casual fashion pose, professional photography, high quality,
detailed face, friendly demeanor, photorealistic
```

---

## Example Full Prompt

**Product Image (using Taylor Swift):**
```
Taylor Swift lookalike woman wearing pink silk dress, 
professional studio lighting, high quality fashion photography, 
clean white background, photorealistic, detailed face, 
natural elegant expression, full body shot
```

**Testimonial Image (using Kendall Jenner):**
```
Kendall Jenner lookalike woman, smiling warmly, natural expression,
casual chic fashion pose, professional photography, high quality,
detailed face, friendly approachable demeanor, photorealistic
```

---

## Key Parameters

| Parameter | Value | Notes |
|-----------|-------|-------|
| model | runware:400@2 | FLUX model |
| seedImage | /path/to/product.jpg | Product reference |
| controlImage | /path/to/model-ref.jpg | Celebrity reference |
| imageStrength | 0.6 | Balance between prompt and reference |
| seed | [unique per image] | For SHA uniqueness |

---

## Output Location

Generated images go to:
- Product: `images/product/product-01.webp` through `product-06.webp`
- Testimonials: `images/testimonials/testimonial-07.webp` through `testimonial-31.webp`

---

## Notes

- ALL 31 images use the SAME celebrity reference (from user's selection)
- ALL 31 images use the SAME product reference (from user's upload)
- This creates visual consistency: same model face, same product
- Celebrity description in prompt should match the reference image
