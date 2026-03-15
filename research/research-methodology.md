# Jerry Research Methodology

> The research phase is the foundation of every Jerry landing page. Garbage in, garbage out. This methodology ensures clean, actionable intelligence flows into copy and design.

---

## 1. Competitor Analysis Depth

### How Deep to Go

Competitor analysis must extract **structural intelligence**, not subjective opinions. The goal is to understand *what works* in the market so the copy phase can differentiate.

### Required Data Points

| Data Point | Why It Matters | Minimum Extraction |
|---|---|---|
| **Section headings** (exact text) | Reveals the messaging hierarchy competitors use | All visible headings |
| **CTA text** (exact wording) | Shows what action language converts in this niche | Every CTA button/link |
| **Price points** (amount + context) | Establishes market pricing expectations | All prices on page |
| **Testimonial count + types** | Shows proof depth competitors rely on | Count + categorize types |
| **Guarantee language** | Sets buyer expectation for risk reversal | Verbatim text |
| **Social proof elements** | Trust signals competitors deploy | Badges, counts, logos |
| **Page structure** (section count, order) | Reveals conversion-optimized layouts | Section-by-section map |

### Depth Guidelines

- **Shallow analysis** (REJECT): "The competitor has a hero section and some features." — No specifics, useless.
- **Minimum pass**: Section headings extracted, 3+ CTAs, 1+ price, testimonial count, page structure.
- **Ideal analysis**: Every section mapped with heading + type + summary, all CTAs with exact text, all prices with context, guarantee verbatim, social proof catalogued.

### What NOT to Do

- Do NOT write opinions about design quality
- Do NOT compare to "best practices" generically
- Do NOT paraphrase any extracted text — exact words only
- Do NOT skip mobile view (check if page structure differs)

---

## 2. Extracting Buyer Intent from Social Comments

### Platform Strategy

| Platform | Search Method | Comment Quality | Volume Potential |
|---|---|---|---|
| **TikTok** | Search product name + "review", check top 10 videos | High — raw, emotional, unfiltered | Very High — hundreds of comments per video |
| **Reddit** | `site:reddit.com [product]` or niche subreddits | Very High — detailed, honest, comparison-heavy | Medium — 20-50 comments per thread |
| **YouTube** | Product review video comments | Medium — mix of genuine and spam | Medium |
| **Instagram** | Hashtag search | Low — mostly promotional | Low |

### Intent Classification System

Every comment must be classified into exactly ONE intent category:

```
buy     → Mentions purchasing, ordering, receiving, or wanting to buy
          Signals: "just ordered", "where can I get this", "take my money"
          
question → Asks about the product, how it works, suitability, or price
           Signals: "does this work for...", "how long...", "is it worth..."
           
complaint → Reports a negative experience or unmet expectation
            Signals: "didn't work", "waste of money", "broke after..."
            
praise   → Reports positive experience or satisfaction
           Signals: "love this", "best purchase", "actually works"
           
comparison → Mentions competitor products or alternatives
             Signals: "better than [brand]", "switched from", "tried both"
```

### Extraction Rules

1. **Exact words only** — Never paraphrase. "this product literally saved my skin" stays exactly that.
2. **Preserve spelling/grammar** — Typos and slang are data, not errors.
3. **Capture demographics when available** — Profile pics, usernames, location tags, age hints from language.
4. **Note engagement metrics** — Upvotes/likes indicate community agreement.
5. **Skip spam/ads** — If comment is clearly promotional, exclude it.
6. **Minimum 30 comments** before proceeding. Target 50+.

### Search Query Templates

```
TikTok:  "[product name] review"
TikTok:  "[product name] before and after"
TikTok:  "[product keyword] tiktok"
Reddit:  "site:reddit.com [product name]"
Reddit:  "site:reddit.com [product keyword] worth it"
Reddit:  "[product keyword] review reddit"
Reddit:  "r/[relevant_niche] [product name]"
```

---

## 3. Building the Buyer Avatar

### The Avatar Is Not Fiction — It's Aggregation

The buyer avatar is built by clustering real data from social comments into a coherent persona. Every claim in the avatar must trace back to specific comments.

### Build Process

**Step 1: Identity Assembly**
Scan buy-intent and praise comments for demographic signals:
- Age indicators: "as a mom in my 30s", "college student", language maturity
- Gender signals: pronouns, profile context, product usage context
- Lifestyle markers: "busy schedule", "working from home", "gym routine"
- Income hints: "expensive but worth it", "affordable", willingness to pay

**Step 2: Pain Point Extraction** (Exact Words)
Filter to complaint + question comments. Cluster similar complaints:
```
"nothing works for my acne"      → Pain 1: product efficacy frustration
"tired of 10 step routine"       → Pain 2: complexity fatigue  
"breakouts keep coming back"     → Pain 3: lack of lasting results
```
Top 3 clusters by frequency become the 3 pain points. Use exact phrasing from the most representative comment in each cluster.

**Step 3: Desire Extraction** (Exact Words)
Filter to buy + praise comments. Cluster what people want or love:
```
"clear skin without all the effort"  → Desire 1: simplicity
"something that actually lasts"      → Desire 2: durability
"simple routine that works"          → Desire 3: efficacy without complexity
```
Top 3 clusters by frequency become the 3 desires.

**Step 4: Objection Mining**
From question + complaint comments, identify the top hesitations:
- Price objections ("is it worth the price")
- Skepticism ("sounds too good to be true")
- Sunk cost ("I've tried everything already")

**Step 5: Voice Capture**
Select 2-3 comments that best represent how this person talks about their problem and desired outcome. These become direct quotes in the avatar. They drive copy language.

**Step 6: Price Sensitivity**
From price mentions, determine:
- **High**: Most comments say "too expensive", price is barrier
- **Medium**: Mixed signals, "kind of pricey but if it works"
- **Low**: "Worth any price", price rarely mentioned as concern

### Validation Check

Before finalizing, verify:
- [ ] Each pain point traces to ≥3 similar comments
- [ ] Each desire traces to ≥3 similar comments
- [ ] Demographic signals come from ≥5 comments
- [ ] Price sensitivity has ≥3 supporting quotes
- [ ] Voice quotes are verbatim from actual comments

---

## 4. Validating Market Demand (1-10 Score)

### Scoring Framework

The market demand score is a **weighted composite** of 5 dimensions:

| Dimension | Weight | What It Measures |
|---|---|---|
| Pain Point Alignment | 30% | Does the product directly solve the avatar's stated pains? |
| Demand Volume | 20% | Is there enough social proof to indicate real demand? |
| Price Viability | 20% | Is the price within buyer expectations? |
| Competitive Position | 15% | Does the product have differentiation? |
| Social Proof Strength | 15% | Quality (not just quantity) of testimonials |

### Scoring Rubric

**Pain Point Alignment (30%)**
- 10: Product benefits directly address all 3 avatar pain points
- 8: Addresses 2 of 3 directly, 1 partially
- 6: Addresses 1 directly, 2 partially
- 4: Addresses 1 directly, others loosely related
- 1: Product benefits don't align with stated pain points

**Demand Volume (20%)**
- 10: 100+ comments, strong buy intent (>30%)
- 8: 70-99 comments, moderate buy intent
- 6: 50-69 comments
- 4: 30-49 comments
- 1: <30 comments or no social proof found

**Price Viability (20%)**
- 10: Price is within or below what buyers expect
- 8: Price is 1-20% above expectations but justified
- 6: Price is 20-50% above expectations, some resistance
- 4: Price is 50%+ above expectations, strong resistance
- 1: Price wildly out of range

**Competitive Position (15%)**
- 10: Clear unique angle, addresses competitor gaps
- 8: Moderate differentiation
- 6: Similar to competition but with minor advantages
- 4: No clear differentiation
- 1: Worse than existing solutions

**Social Proof Strength (15%)**
- 10: Diverse, specific testimonials with results/transformation
- 8: Good mix of praise with some specifics
- 6: Mostly generic praise
- 4: Few testimonials, mostly neutral
- 1: Dominant negative sentiment

### Calculation

```
market_demand_score = (
  pain_point_alignment × 0.30 +
  demand_volume × 0.20 +
  price_viability × 0.20 +
  competitive_position × 0.15 +
  social_proof_strength × 0.15
)
```

### Decision Thresholds

| Score | Verdict | Action |
|---|---|---|
| 7.0 - 10.0 | **PROCEED** | Full confidence. Move to copy phase. |
| 5.0 - 6.9 | **CONDITIONAL** | Proceed with noted gap mitigations. Document risks. |
| 1.0 - 4.9 | **STOP** | Insufficient market proof. Return to Nelson for product repositioning. |

### What a Score Breakdown Looks Like

```json
{
  "market_demand_score": 7.3,
  "score_breakdown": {
    "pain_point_alignment": { "score": 9, "notes": "Directly addresses all 3 pain points" },
    "demand_volume": { "score": 7, "notes": "67 comments collected, 28% buy intent" },
    "price_viability": { "score": 7, "notes": "$45 vs $39 competitor, within tolerance" },
    "competitive_position": { "score": 6, "notes": "Similar to top competitor, slight edge in simplicity" },
    "social_proof_strength": { "score": 7, "notes": "Good praise, some specific results" }
  },
  "verdict": "PROCEED"
}
```

---

## 5. Parallel Execution Model

### What Runs Concurrently

```
TIME ──────────────────────────────────────────────────►

T+0        T+2min      T+4min      T+6min      T+8min
 │           │           │           │           │
 ▼           ▼           ▼           ▼           ▼

 ┌─────────────────────────────────┐
 │   fetch-competitor (researcher-1)    │──── completes ────┐
 │   Runs: headless browser scrape │                   │
 └─────────────────────────────────┘                   │
                                                       │
 ┌───────────────────────────────────────────┐         │
 │   scrape-social (researcher-2)                 │──── completes ──┐
 │   Runs: TikTok + Reddit search + extract  │                 │
 └───────────────────────────────────────────┘                 │
                                                               │
                                    ┌──────────────────────────┤
                                    │  build-avatar (researcher-3)  │── completes ──┐
                                    │  Runs: cluster + write   │               │
                                    └──────────────────────────┘               │
                                                                               │
                                                              ┌────────────────┘
                                                              ▼
                                              ┌──────────────────────────┐
                                              │  validate-market         │
                                              │  (researcher-4)               │
                                              │  Runs: cross-ref + score │
                                              └──────────┬───────────────┘
                                                         │
                                                         ▼
                                              [Research Gate: PROCEED?]
```

### Parallel Rules

| Actions | Parallel? | Reason |
|---|---|---|
| fetch-competitor + scrape-social | ✅ YES | No shared dependencies. Competitor URL and social keywords are independent inputs. |
| fetch-competitor + build-avatar | ❌ NO | build-avatar depends on scrape-social output. |
| scrape-social + build-avatar | ❌ NO | Sequential dependency: avatar needs comment data. |
| build-avatar + validate-market | ❌ NO | validate-market needs ALL 3 previous outputs. |

### Dependency Chain

```
fetch-competitor ───────────────────────┐
                                        ├──→ validate-market
scrape-social ──→ build-avatar ─────────┘
```

### Launch Sequence

1. **Immediately at T+0**: Spawn `fetch-competitor` and `scrape-social` as parallel subagents.
2. **When scrape-social completes**: Spawn `build-avatar` (depends on social-proof-raw.json).
3. **When ALL THREE complete**: Spawn `validate-market` (depends on all 3 outputs).
4. **When validate-market completes**: Research phase done. Gate check: market_demand_score >= 7.

### What Can't Run in Parallel

- `validate-market` must wait for everything. It is the final gate.
- `build-avatar` must wait for `scrape-social`. It can't analyze comments that don't exist yet.

---

## 6. Gate Mechanics

### Gate Philosophy

Every atomic action produces ONE artifact. That artifact is the gate. The gate is **binary**: the artifact either exists and validates, or it doesn't. No partial passes.

### Gate Check Sequence

```
For each action output:
  1. Does the file exist at the expected path?
  2. Is it valid (JSON parses, Markdown readable)?
  3. Does it meet minimum thresholds (comment counts, section counts, etc.)?
  4. Does it contain all required fields/sections?

IF all gates pass → Phase complete, proceed to next phase
IF any gate fails → Halt pipeline, fix the artifact, re-validate
```

### Gate Validation per Action

| Action | Gate File | Key Thresholds |
|---|---|---|
| fetch-competitor | competitor-analysis.json | >= 5 sections, >= 1 CTA, >= 1 price, >= 200 bytes |
| scrape-social | social-proof-raw.json | >= 30 comments, >= 2 platforms, >= 3 pain points, >= 3 desires |
| build-avatar | buyer-avatar.md | >= 500 bytes, 6 sections present, >= 3 pain points (exact phrases), >= 1 quote |
| validate-market | market-proof-report.json | market_demand_score >= 7, all 5 sub-scores present, verdict is PROCEED |

### Gate Failure Handling

```
GATE FAILURE:
  → Identify which action's output failed validation
  → Re-run that specific action with the failure reason as context
  → Re-validate the output
  → If max retries exceeded: ABORT with BLOCKED report

GATE SOFT FAILURE (conditional):
  → validate-market scores 5-6.9
  → Verdict = CONDITIONAL
  → Log gaps to market-proof-report.json
  → Escalate to Nelson: "Market proof is conditional. Gaps: [list]. Proceed anyway?"
```

---

## 7. Failure Cascade Behavior

### Dependency Graph & Failure Propagation

```
fetch-competitor ───────────────────────┐
     │                                  │
     ▼                                  ▼
  [FAIL]                           validate-market
     │                                  │
     │  Missing competitor data         │
     │  → Runs with competitive_        │
     │    position = avg(other 4)       │
     │  → Warning added to gaps         │
     │  → Still may PROCEED             │
     │                                  │
scrape-social ──→ build-avatar ─────────┘
     │              │
     ▼              ▼
  [FAIL]        [FAIL]
     │              │
     │              │
     ▼              ▼
  HARDBLOCK    validate-market
  Pipeline     runs with
  stops.       avatar data = null
  Cannot       Pain alignment = 5
  build        (unknown). Verdict
  avatar       capped at
  without      CONDITIONAL.
  comments.
```

### Cascade Rules

| Failure | Impact | Recovery |
|---|---|---|
| **fetch-competitor fails** | validate-market loses competitive_position scoring | Sub with average of other 4 scores. Add warning gap. Pipeline continues. |
| **scrape-social fails** | **HARDBLOCK** — both build-avatar and validate-market depend on this | Pipeline ABORTS. Must fix social scraping before anything proceeds. |
| **build-avatar fails** | validate-market loses avatar data | Pain alignment defaults to 5 (unknown). Verdict capped at CONDITIONAL. |
| **validate-market fails** | No market score | Pipeline ABORTS. Research phase cannot be declared complete. |
| **validate-market scores < 7** | Verdict = STOP or CONDITIONAL | STOP halts pipeline. CONDITIONAL requires Nelson approval to proceed. |

### When to Halt vs When to Proceed with Warnings

**HALT (no further action possible):**
- scrape-social fails (cascade blocks build-avatar and validate-market)
- validate-market produces STOP verdict (score < 5)
- 3+ actions fail (insufficient data)

**PROCEED WITH WARNINGS:**
- fetch-competitor fails (competitor gap noted, other scores used)
- build-avatar fails (pain alignment unknown, capped at CONDITIONAL)
- validate-market produces CONDITIONAL verdict (score 5-6.9, gaps documented)

### Escalation Protocol

After any halt:
1. Write a `STUCK.md` file in `research/` containing:
   - Which action failed
   - Failure reason
   - Retries attempted
   - What was produced before failure
   - Concrete next option
2. Report to parent agent with BLOCKED status
3. Await instruction from Nelson

---

## Appendix: Research Phase Quick Reference

```
INPUTS:  competition_url, product_name, product_keywords, product_price, product_benefits

PARALLEL: fetch-competitor ∥ scrape-social
SEQUENTIAL: scrape-social → build-avatar → validate-market

OUTPUTS: competitor-analysis.json
         social-proof-raw.json
         buyer-avatar.md
         market-proof-report.json

GATE:    market_demand_score >= 7 → PROCEED to copy phase

FAIL:    scrape-social = hard block
         fetch-competitor = soft block (continues with gap)
         build-avatar = soft block (capped at CONDITIONAL)
         validate-market = hard block if STOP
```
