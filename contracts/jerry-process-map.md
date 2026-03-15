# Jerry Process Map — Parallel Dependency DAG

> "Only be sequential when information is dependent." — Hormozi principle applied

## Execution Model

**NOT phase-based.** Actions launch the instant their input dependencies exist.
Multiple levels can have active agents simultaneously.

```
OLD (sequential phases):
RESEARCH (4) → COPY (5) → TEMPLATE (1) → BUILD (3) → IMAGES (3) → QA (3) → DEPLOY (1) → VERIFY (2)
Total: 22 sequential steps

NEW (dependency DAG):
LEVEL 0: ████████████████████  4 actions parallel (fetch, scrape, gen-product, gen-context)
LEVEL 1: █                     1 action  (build-avatar — waits for scrape-social only)
LEVEL 2: ████████████████████  6 actions parallel (all copy + gen-testimonials)
LEVEL 3: ██                    2 actions parallel (validate-market + apply-config)
LEVEL 4: █                     1 action  (validate-config)
LEVEL 5: █                     1 action  (render-html)
LEVEL 6: ██                    2 actions parallel (validate-output + lint)
LEVEL 7: █                     1 action  (static-qa)
LEVEL 8: █                     1 action  (netlify-deploy)
LEVEL 9: ███                   3 actions parallel (live-audit + video-verify + dns-verify)
Total: 10 levels, ~2.3x parallelism factor
```

## Dependency DAG

```
                          ┌──────────────────┐
                          │ competition_url  │
                          └────────┬─────────┘
                                   │
                    ┌──────────────▼──────────────┐
                    │    LEVEL 0 (no deps)        │
                    │                             │
                    │  fetch-competitor ───────► competitor-analysis.json
                    │  scrape-social ──────────► social-proof-raw.json
                    │  gen-product ────────────► images/product-*.webp
                    │  gen-context ────────────► images/feature-*.webp
                    └──────┬──────────┬─────────┘
                           │          │
                           ▼          │
                    ┌─────────────────┘
                    │ LEVEL 1 (needs social-proof-raw.json)
                    │
                    │  build-avatar ─────────────► buyer-avatar.md
                    └──────┬──────────────────────┘
                           │
              ┌────────────┼────────────────────────────┐
              │            │            │               │
              ▼            ▼            ▼               ▼
    ┌─────────────────────────────────────────────────────────┐
    │  LEVEL 2 (needs buyer-avatar.md OR social-proof-raw.json)│
    │                                                         │
    │  write-hero ───────► copy-hero.json          (needs: avatar)      │
    │  write-features ──► copy-features.json       (needs: avatar+competitor) │
    │  write-faq ───────► copy-faq.json            (needs: social)      │
    │  select-testimonials ► copy-testimonials.json (needs: social)      │
    │  write-order-bump ► copy-order-bump.json     (needs: avatar)      │
    │  gen-testimonials ► images/testimonial-*.webp (needs: avatar)      │
    └──────┬──────┬──────┬──────┬──────┬───────────┬─────────┘
           │      │      │      │      │           │
           ▼      ▼      ▼      ▼      ▼           │
    ┌──────────────────────────────────┐           │
    │  LEVEL 3 (needs ALL copy JSONs)  │◄──────────┘
    │                                  │
    │  apply-config ────► product.config        │
    │  validate-market ► market-proof-report.json│
    └──────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │  LEVEL 4 (needs config + template)│
    │                                  │
    │  validate-config ► config-validation.json│
    └──────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │  LEVEL 5 (render)                │
    │                                  │
    │  render-html ────► index.html    │
    └──────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │  LEVEL 6 (post-build)            │
    │                                  │
    │  validate-output ► build-validation.json│
    │  lint ──────────► qa/lint-report.json   │
    └──────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │  LEVEL 7 (static QA)             │
    │                                  │
    │  static-qa ─────► qa/static-qa-report.json│
    └──────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │  LEVEL 8 (deploy)                │
    │                                  │
    │  netlify-deploy ► deployed_url   │
    └──────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │  LEVEL 9 (live verify)           │
    │                                  │
    │  live-audit ───► qa/live-audit-report.json│
    │  video-verify ► qa/video-verify-report.json│
    │  dns-verify ──► qa/dns-verify.json│
    └──────────────────────────────────┘
```

## Atomic Actions by Dependency Level

### LEVEL 0 — Zero Dependencies (launch immediately)

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 0.1 | Fetch competitor structure | researcher | competition_url | competitor-analysis.json | ≥10 sections extracted |
| 0.2 | Scrape social proof | researcher | product_keywords | social-proof-raw.json | ≥30 comments |
| 0.3 | Generate product images | image-gen | product_info, IMAGE-MAP.md | images/product-*.webp | 6 images ≥800x800 |
| 0.4 | Generate context images | image-gen | product_info | images/feature-*.webp | 4 images ≥800x800 |

**Subagents needed: 4 (all launch simultaneously)**

### LEVEL 1 — Needs Level 0 Output Only

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 1.1 | Build buyer avatar | researcher | social-proof-raw.json | buyer-avatar.md | pain points + desires + demographics |

**Subagents needed: 1 (launches as soon as social-proof-raw.json exists)**

### LEVEL 2 — Needs Level 1 Output + Level 0 Outputs

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 2.1 | Write hero copy | deployer | buyer-avatar.md | copy-hero.json | headline≤12w, sub≤20w, cta≤4w |
| 2.2 | Write features copy | deployer | buyer-avatar.md, competitor-analysis.json | copy-features.json | 3 features with FIBS |
| 2.3 | Write FAQ copy | deployer | social-proof-raw.json | copy-faq.json | 5 Q&A pairs |
| 2.4 | Select testimonials | deployer | social-proof-raw.json | copy-testimonials.json | 5 testimonials, categories covered |
| 2.5 | Write order bump | deployer | buyer-avatar.md | copy-order-bump.json | title≤8w, pitch≤15w |
| 2.6 | Generate testimonial portraits | image-gen | buyer-avatar.md | images/testimonial-*.webp | 25 portraits, diverse |

**Subagents needed: 6 (all launch simultaneously when deps ready)**

### LEVEL 3 — Needs Level 2 Outputs

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 3.1 | Apply config | copywriter | 5 copy JSON files | product.config | all 5 mapped, zero paraphrasing |
| 3.2 | Validate market proof | researcher | competitor-analysis.json, buyer-avatar.md, social-proof-raw.json | market-proof-report.json | score ≥7 |

**Subagents needed: 2 (validate-market can run earlier — its deps exist by level 1, but we group here for clarity)**

### LEVEL 4 — Needs Config + Template

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 4.1 | Validate config | copywriter | product.config, sections/*.html | config-validation.json | 100% pass, zero mismatches |

**Subagents needed: 1**

### LEVEL 5 — Render

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 5.1 | Render HTML | copywriter | product.config, sections/*.html | index.html | >50KB, zero {{ }} |

**Subagents needed: 1**

### LEVEL 6 — Post-Build Validation

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 6.1 | Validate output | copywriter | index.html | build-validation.json | sections≥15, zero {{ }}, meta tags |
| 6.2 | Prebuild lint | builder | product.config, images/ | qa/lint-report.json | exit code 0, all checks pass |

**Subagents needed: 2 (lint runs in parallel — checks config+images, not HTML)**

### LEVEL 7 — Static QA

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 7.1 | Static QA | builder | index.html | qa/static-qa-report.json | all sections render, zero broken refs |

**Subagents needed: 1**

### LEVEL 8 — Deploy

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 8.1 | Deploy to Netlify | qa-agent | index.html, netlify.toml | deployed_url | HTTP 200 on deployed URL |

**Subagents needed: 1**

### LEVEL 9 — Live Verification

| # | Action | Owner | Input Deps | Output | Gate |
|---|--------|-------|-----------|--------|------|
| 9.1 | Live audit | builder | deployed_url | qa/live-audit-report.json | HTTP 200, sections match |
| 9.2 | Video verify | builder | deployed_url | qa/video-verify-report.json | load <3s, .webm produced |
| 9.3 | DNS verify | qa-agent | deployed_url | qa/dns-verify.json | HTTPS valid, response <3s |

**Subagents needed: 3 (all run in parallel)**

## Critical Path

The longest sequential chain (10 steps):
```
scrape-social → build-avatar → write-hero → apply-config → validate-config → render-html → validate-output → static-qa → netlify-deploy → live-audit
```

## Performance Comparison

| Metric | Sequential (v1) | Parallel (v2) | Improvement |
|--------|----------------|---------------|-------------|
| Total actions | 23 | 23 | — |
| Execution levels | 8 phases | 10 dependency levels | More granular |
| Max parallel agents | 1 | 6 | 6x |
| Est. total time | ~12 min | ~5.5 min | 2.2x faster |
| Critical path length | 23 steps | 10 steps | 57% shorter |

## Key Parallelism Wins

1. **Images start at level 0** — product shots and context images need zero copy data. They generate while research runs.
2. **All 5 copy actions run simultaneously** — none depend on each other. Hero, features, FAQ, testimonials, and order bump all fire at once.
3. **Testimonial portraits start at level 2** — they only need buyer-avatar.md, not finished copy.
4. **Lint runs in parallel with output validation** — lint checks config + images (both ready), not HTML.
5. **All 3 live verifications run simultaneously** — audit, video, and DNS check fire at once.
6. **validate-market doesn't wait for copy** — it only needs research outputs, so it runs at level 3 alongside config assembly.

## Manual Gates (Outside Auto-Pipeline)

These require human judgment or specific tooling:

| Gate | When | Owner | Action |
|------|------|-------|--------|
| Browser QA | After level 7 | builder | Launch Playwright, screenshot at 390px + 1440px, click FAQ, verify no console errors |
| Market proof review | After level 3 | Nelson | Review score + gaps, approve/reject |
| Final sign-off | After level 9 | Nelson | Review all QA reports, approve for traffic |

## Owner Summary

| Agent | Actions | Levels Active |
|-------|---------|---------------|
| researcher | 4 | 0, 1, 3 |
| deployer | 5 | 2 |
| copywriter | 4 | 3, 4, 5, 6 |
| image-gen | 3 | 0, 2 |
| builder | 3 | 6, 7, 9 |
| qa-agent | 2 | 8, 9 |
| **Total** | **23** | **10 levels** |
