# MODEL REFERENCE GUIDE - Teddy Template

Complete guide for using the 31 celebrity model references in Runware image generation.

---

## QUICK REFERENCE

| # | Celebrity | Key Traits | Best For |
|---|-----------|------------|----------|
| 1 | Taylor Swift | Blonde waves, red lips, elegant | Premium, fashion |
| 2 | Selena Gomez | Dark hair, warm smile, approachable | Casual, relatable |
| 3 | Kylie Jenner | Full lips, contour, glamorous | Beauty, luxury |
| 4 | Hailey Bieber | Minimalist, natural, model | High fashion |
| 5 | Zendaya | Tall, bold style, confident | Bold products |
| 6 | Sabrina Carpenter | Girl-next-door, youthful | Casual, teen |
| 7 | Olivia Rodrigo | Gen Z, edgy, authentic | Trendy, music |
| 8 | Billie Eilish | Unique style, green hair, avant-garde | Edgy, alternative |
| 9 | Ariana Grande | Ponytail, small frame, pop star | Pop, energetic |
| 10 | Rihanna | Confident, bold, mogul | Luxury, confidence |
| 11 | Dua Lipa | Disco vibes, tall, model | Fashion, upbeat |
| 12 | Jenna Ortega | Dark hair, serious, Wednesday | Trendy, mysterious |
| 13 | Addison Rae | TikTok dancer, youthful | Casual, dance |
| 14 | Charli D'Amelio | Dance, relatable, blonde | Gen Z, casual |
| 15 | Emma Chamberlain | Y2K, quirky, authentic | Vintage, fun |
| 16 | Alix Earle | Miami vibes, tan, glamour | Beach, summer |
| 17 | Nara Smith | Model, minimalist, tall | Minimalist, luxury |
| 18 | Kendall Jenner | Model, tall, minimal | High fashion |
| 19 | Kim Kardashian | Curves, glamour, business | Curves, confidence |
| 20 | Tate McRae | Dance, teen, athletic | Dance, active |
| 21 | Mikayla Nogueira | Skincare, relatable, beauty | Beauty, tutorials |
| 22 | Madison Beer | Pop star, blonde, glamorous | Music, glamour |
| 23 | Bella Poarch | Viral, tattoos, edgy | Edgy, alternative |
| 24 | Alex Consani | Model, trans, tall | Fashion, diversity |
| 25 | Ice Spice | Rapper, Bronx, orange hair | Rap, edgy |
| 26 | Avani Gregg | TikTok, makeup, creative | Creative, makeup |
| 27 | Dixie D'Amelio | Singer, influencer, blonde | Music, influencer |
| 28 | Leah Halton | Model, Australian, natural | Natural, model |
| 29 | Tammy Hembrow | Fitness, curves, Australia | Fitness, active |
| 30 | Maddie Ziegler | Dancer, young, expressive | Dance, expressive |
| 31 | Rosalía | Spanish, unique, avant-garde | Unique, music |

---

## PROMPT TEMPLATES BY CATEGORY

### Product Images (1-6)
**Focus: Model wearing/using the product**

```
[CELEBRITY NAME] lookalike woman wearing/using [PRODUCT], 
[celebrity-specific traits], professional studio lighting, 
high quality fashion photography, clean background, 
photorealistic, detailed face, natural expression
```

### Testimonial Images (7-31)
**Focus: Celebrity lookalike with natural expression**

```
[CELEBRITY NAME] lookalike woman, [expression], 
[pose], professional photography, high quality, 
detailed face, [mood], photorealistic
```

---

## celebrity-Specific Prompt Adjustments

### Taylor Swift (1)
- Hair: blonde wavy hair
- Style: elegant, red carpet ready
- Prompt add: "elegant blonde woman, red lip, sophisticated"

### Kendall Jenner (18)
- Height: tall, long legs
- Style: minimal, model-off-duty
- Prompt add: "tall model silhouette, minimalist style"

### Kim Kardashian (19)
- Figure: curves, hourglass
- Style: Glamorous, business chic
- Prompt add: "curvy figure, confident pose, glamorous"

### Billie Eilish (8)
- Hair: green highlights, distinctive
- Style: avant-garde, unique
- Prompt add: "unique fashion sense, bold, distinctive"

### Rihanna (10)
- Presence: confident, bold
- Style: mogul, luxurious
- Prompt add: "confident gaze, luxurious vibe"

---

## Runware API PARAMETERS

### Dual Reference Call

```json
{
  "model": "runware:400@2",
  "seedImage": "/path/to/product-reference.jpg",
  "controlImage": "/path/to/model-references/XXX-celebrity-name.jpg",
  "positivePrompt": "[prompt based on celebrity above]",
  "negativePrompt": "blurry, low quality, distorted, watermark, text, cartoon, ugly, deformed",
  "seed": [unique integer],
  "numberOfResults": 1,
  "imageStrength": 0.65
}
```

### Key Parameters

| Parameter | Recommended Value | Notes |
|-----------|------------------|-------|
| imageStrength | 0.60-0.70 | Higher = more reference influence |
| seed | Unique per image | Required for SHA uniqueness |

---

## File Paths

**Model references:**
```
~/Desktop/teddy-template/model-references/001-taylor-swift.jpg
~/Desktop/teddy-template/model-references/002-selena-gomez.jpg
... (all 31)
```

**Product reference (per build):**
```
~/Desktop/teddy-template/product-reference/product.jpg
```

---

## Validation Checklist

Before generating images, verify:
- [ ] Model reference number (1-31) selected
- [ ] Celebrity reference file exists
- [ ] Product reference image uploaded
- [ ] Product reference path correct in API call
- [ ] All 31 prompts include celebrity name
- [ ] All 31 prompts include product name
