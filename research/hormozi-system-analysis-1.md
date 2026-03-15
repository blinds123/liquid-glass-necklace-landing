# Hormozi AI Methodology → Workflow System Analysis

## Part 1: Hormozi's Core AI Framework (from all 3 videos)

### Principle 1: Workflow Thinking, Not Role Thinking
> *"The biggest shift that has to happen for business owners in the age of AI is shifting from role-based thinking to workflow-based thinking."* — Video 2

Hormozi argues org charts are obsolete. Every business should be drawn as workflows with inputs and outputs, not departments with job titles. Each "role" is actually 6-7 workflows a person plugs into. The question isn't "who do I hire?" but "which workflows need filling and which can be automated?"

**System implication:** Agents should be defined by their atomic actions (workflows), not by personality traits or job titles. Jerry manifest already does this correctly — atomic actions with explicit behavioral specs. Teddy still uses role names (researcher, deployer, etc.) that obscure the actual work.

### Principle 2: Domain Knowledge Is the Moat
> *"What kind of domain specific information you have that is not on the open web — that is your IP."* — Video 2

Hormozi built ACQ AI by embedding his private consultation notes, benchmark data across hundreds of industries, and decision trees that no blog covers. The AI that wins isn't the one with the best model — it's the one with the best proprietary data layer. His ACQ AI asks questions FIRST (context layer) before answering, mirroring how Hormozi would actually consult.

**System implication:** Research agents must extract and encode domain knowledge that competitors can't access. The social proof scraping, buyer comment analysis, and benchmark extraction in our workflows IS the moat-building step. It's not busywork — it's IP creation.

### Principle 3: Data-First, Then AI-Enabled
> *"You can't be AI first, you need to be data first. And then once you're data first and have a data capture and enrichment layer first, then you can be AI enabled."* — Video 2

Hormozi's operating thesis for 2+ years: capture structured data before applying AI to it. Most AI businesses fail because they slap a chatbot on unstructured noise. The winners capture data in a specific format, enrich it, THEN train AI on it.

**System implication:** Every phase must produce structured artifacts (JSON, markdown with specific fields) before the next phase can use AI effectively. The copy JSON, config file, and research pack formats in our manifests are correct — they enforce structured data capture.

### Principle 4: Multi-Agent Specialization
> *"It started to make more sense to have an AI that was only trained on first message, and another AI that was trained only on second message... the more specialized we can make them."* — Video 2

> *"Multi-agent system... the architect will look at the code... kicks it back... we also have a testing agent."* — Video 2 (Replit demo)

Hormozi uses different AI models for different tasks: Gemini for first outreach, OpenAI for follow-up, GPT-5 for detailed work. Replit's agent system has a main coder + architect reviewer + testing agent. Each agent has ONE job and gets very good at it.

**System implication:** Don't make one agent do everything. The current F1 team approach (specialized agents per phase) is correct in structure but wrong in granularity. We need even more specialization WITHIN phases — e.g., separate agents for hero copy vs. features copy vs. FAQ copy.

### Principle 5: The Feedback Loop = Speed of Learning
> *"It would make a mistake and I would say hey do this next time, and immediately every time it would do it. And I was like, man, I've trained a lot of sales people — scary in a cool way of just how quick you can learn and it just doesn't make a mistake after."* — Video 2

AI's superpower is instant, perfect learning from feedback. Unlike humans, it doesn't forget corrections. Hormozi trained an SDR agent by correcting it once and it never repeated the mistake. The speed of the feedback loop determines the quality of output.

**System implication:** Every agent output must have a validation gate that feeds back specific corrections. The current gate system in both manifests is good but the feedback isn't specific enough — "failed" doesn't tell the agent WHAT to fix. Behavioral specs should include explicit pass/fail criteria with examples of good AND bad output.

### Principle 6: Sell the Outcome, Not the Mechanism
> *"Sell the transformation and avoid the mechanism. Tell them what life's going to be like once this thing is done and ask them if they want that."* — Video 3

AI is irrelevant to the customer. They don't care if you use AI, a trained monkey, or magic. They want the result. Businesses that market "we use AI" attract tech-curious tire-kickers. Businesses that market outcomes attract buyers.

**System implication:** Copy agents should never mention AI in the output. The product copy must describe transformation, not technology. Our copy prompts should explicitly forbid AI/tech jargon.

### Principle 7: Question All Requirements (Elon's Algorithm)
> *"Question all requirements, delete the unnecessary requirements, optimize what's left, accelerate, and then automate."* — Video 1 (Hormozi citing Musk)

Before building anything, interrogate every requirement. Most "requirements" are inherited assumptions. After deleting the unnecessary, optimize what remains, THEN automate.

**System implication:** Every workflow phase should be stress-tested: "Is this step actually necessary? Does it directly contribute to the final artifact? Could it be deleted without quality loss?" The current 8-phase Teddy workflow should be audited against this algorithm.

### Principle 8: Remove Friction, Don't Add Hacks
> *"Structuring the environment to maximize your time on goal is about removing everything that's not on goal. It's not like what are the 20 hacks that I have. It's really just what are the 20 things I removed."* — Video 1

Focus = doing literally nothing besides the task. Anything not the task is, by definition, less focused. Adding productivity hacks is the wrong move. Removing distractions is the right move.

**System implication:** Agent environments should be minimal. Each agent should receive ONLY the files needed for its task, with zero access to unrelated artifacts. Current manifests do this somewhat (explicit input files) but agents still get loaded with context they don't need.

### Principle 9: Value Equation Governs Everything
> *"How painful do you make it for a business to actually get it implemented?"* — Video 3

Hormozi's value equation: (Dream Outcome × Perceived Likelihood of Success) / (Time Delay × Effort/Sacrifice). The denominator kills most implementations. Even great solutions fail if implementation is painful.

**System implication:** Agent outputs must be immediately usable by the next agent without transformation. If the research output requires reformatting before copy can use it, that's implementation friction. Artifacts should be consumable as-is.

### Principle 10: Narrow Problem → Easy to Solve → Easy to Scale
> *"The more narrow the problem that you're defining, the easier it is to do it well... if you're really narrow in the beginning it makes it a little bit harder in the beginning but then really easy to scale."* — Video 3

Generalists: easy start, hard to scale, heavy operational drag.
Specialists: hard start, easy to scale, better margins.

**System implication:** Each agent should solve ONE narrow problem extremely well. The current atomic action decomposition in Jerry is correct. Teddy's broader phase definitions (e.g., "research" covering everything) should be decomposed further.

---

## Part 2: System-Level Application (How Agents Should Be Structured)

### 2.1 The Hormozi Agent Architecture

Based on the principles above, the ideal agent system has these layers:

```
LAYER 1: CONTEXT CAPTURE (Data-First)
├── Permanently embedded context (like ACQ AI's context layer)
├── Buyer avatar as structured data
├── Market benchmarks as JSON
└── Competitor analysis as structured extraction

LAYER 2: SPECIALIZED WORKERS (Multi-Agent)
├── Each worker = ONE atomic action
├── Explicit behavioral spec (input → transform → output)
├── Examples of good AND bad output
└── Single model per worker (matched to task type)

LAYER 3: VALIDATION GATES (Feedback Loops)
├── Binary pass/fail per artifact
├── Specific failure reasons (not just "failed")
├── Auto-retry with corrections
└── Escalation after 3 attempts with concrete blocker

LAYER 4: ORCHESTRATION (Workflow Engine)
├── Process map defines sequence
├── Dependencies are explicit
├── No phase proceeds without validated artifacts
└── Reports include evidence (file paths, counts, screenshots)
```

### 2.2 Agent Communication Protocol Enhancement

Current minimax-agent-comm skill is good but missing Hormozi's intent-explanation principle. Enhanced protocol:

**Parent → Child Brief MUST include:**
1. WHAT to do (task description)
2. WHERE to read (input files with paths)
3. WHAT to produce (output format, exact path)
4. HOW to verify (pass criteria with examples)
5. WHY it matters (intent explanation — improves MiniMax performance)
6. WHAT good looks like (examples of correct output)
7. WHAT bad looks like (anti-patterns to avoid)
8. WHAT to do if stuck (error handling with escalation trigger)

**Child → Parent Report MUST include:**
1. WHAT was attempted (specific actions taken)
2. WHAT happened (success/fail counts, not vague "done")
3. PROOF it worked (file paths, URLs, line counts, screenshots)
4. WHAT'S NEXT (readiness status for downstream phase)
5. IF BLOCKED (3 attempts made, specific issue, concrete next option)

### 2.3 The Context Layer Pattern

Hormozi's ACQ AI works because it asks questions BEFORE answering. For our agents:

```
BEFORE executing any task:
1. Load the buyer avatar (permanently embedded context)
2. Load the market benchmarks (industry-specific data)
3. Load the competitor analysis (structural reference)
4. THEN execute the atomic action with full context
```

This should be built into every agent's initialization, not passed ad-hoc.

---

## Part 3: Workflow-Specific Improvements (Teddy & Jerry)

### 3.1 Jerry Workflow Analysis

**What Jerry gets RIGHT (aligned with Hormozi):**
- ✅ Atomic actions with explicit behavioral specs
- ✅ One output per brief
- ✅ Structured artifact chain (JSON → JSON → HTML)
- ✅ Binary gate rules (no partial pass)
- ✅ Process map first philosophy
- ✅ Clear input/output mapping

**What Jerry gets WRONG (violates Hormozi principles):**
- ❌ Missing intent explanation in agent briefs
- ❌ No examples of good vs. bad output in behavioral specs
- ❌ Validation gates don't provide specific feedback for retry
- ❌ No context layer — agents don't get buyer avatar embedded
- ❌ Copy phase doesn't forbid AI language in output
- ❌ No model matching — all agents use same model (should use different models for different tasks like Hormozi does)

### 3.2 Teddy Workflow Analysis

**What Teddy gets RIGHT:**
- ✅ F1 team specialization (different agents per phase)
- ✅ Phase gates with validation
- ✅ Research → Copy → Images → Build → QA → Deploy pipeline
- ✅ Locked pricing and rules (reduces decision fatigue)
- ✅ Evidence-based reporting requirements

**What Teddy gets WRONG (violates Hormozi principles):**
- ❌ Role names (researcher, deployer) obscure the actual work — violates "workflow thinking"
- ❌ Phases are too broad ("research" is not atomic)
- ❌ No explicit behavioral specs per atomic action
- ❌ Missing the "question all requirements" step — phases inherited without audit
- ❌ Agent communication doesn't explain intent
- ❌ Reports are sometimes vague ("done") without evidence
- ❌ No feedback loop specificity — gates are pass/fail without correction guidance

### 3.3 Critical Gap: The Feedback Loop

Both workflows treat validation as a checkpoint, not a feedback loop. Hormozi's SDR example shows the power: correct once, never repeat. Our system should:

```
CURRENT:  Agent → Output → Gate → Pass/Fail → Next Agent
IMPROVED: Agent → Output → Gate → Specific Feedback → Agent Corrects → Re-validate → Next Agent
```

When a gate fails, the validator should produce:
```json
{
  "status": "failed",
  "failures": [
    {
      "field": "HERO_HEADLINE",
      "issue": "Exceeds 12 word limit (has 16)",
      "current_value": "The Revolutionary New Way To Transform Your Health Forever",
      "expected": "12 words max, formula: [pain] + [solution]",
      "example_good": "Tired of Joint Pain? Move Freely Again",
      "example_bad": "The Revolutionary New Way To Transform Your Health Forever"
    }
  ]
}
```

---

## Part 4: Restructured Workflow Design (Exact Action Mappings)

### 4.1 Restructured Phase Architecture

Based on Hormozi's algorithm (Question → Delete → Optimize → Accelerate → Automate):

```
PHASE 0: REQUIREMENTS AUDIT [NEW - Hormozi's "Question All Requirements"]
├── Owner: jerry-orchestrator
├── Input: product_info, target_niche
├── Atomic Actions:
│   ├── audit-requirements: Question every step in the pipeline. Is each necessary? 
│   │   Output: requirements-audit.json {keep[], delete[], optimize[]}
│   └── define-scope: Based on audit, define exact scope for this lander.
│       Output: scope-definition.md
└── Gate: Audit complete, scope defined

PHASE 1: CONTEXT CAPTURE [RESTRUCTURED - Hormozi's "Data-First"]
├── Owner: researcher (research-head)
├── Atomic Actions:
│   ├── fetch-competitor: Extract sections, CTAs, prices, testimonials from competitor URL
│   │   Input: competition_url
│   │   Output: competitor-analysis.json
│   │   Spec: Open URL. Extract every section heading, CTA text, price point, testimonial count. 
│   │         Output JSON with keys: sections[], ctas[], prices[], testimonial_count.
│   ├── scrape-social: Extract buyer intent comments from TikTok/Reddit
│   │   Input: product_keywords
│   │   Output: social-proof-raw.json
│   │   Spec: Search TikTok/Reddit. Extract top 50 comments with buyer intent.
│   │         Each comment: {text, platform, intent: buy|question|complaint}.
│   ├── build-avatar: Create structured buyer avatar from social proof
│   │   Input: social-proof-raw.json
│   │   Output: buyer-avatar.md
│   │   Spec: Extract: top 3 pain points (exact words), top 3 desires (exact words),
│   │         demographic signals, price sensitivity.
│   │         Format: "This person is... They struggle with... They want..."
│   └── validate-market: Cross-reference product vs. avatar pain points
│       Input: all_research_outputs
│       Output: market-proof-report.json
│       Spec: Score 1-10. Must pass ≥7 to proceed. List gaps.
└── Gate: All 4 artifacts exist, market score ≥7

PHASE 2: COPY GENERATION [ENHANCED with model matching]
├── Owner: deployer (copy-head)
├── Context Layer: buyer-avatar.md (permanently embedded)
├── Model Strategy: Use best model per task (like Hormozi's Gemini→OpenAI→GPT-5)
├── Atomic Actions:
│   ├── write-hero: Generate hero section copy
│   │   Input: buyer-avatar.md (embedded context)
│   │   Output: copy-hero.json
│   │   Spec: 1 headline (max 12 words, formula: [pain] + [solution]),
│   │         1 subheadline (max 20 words), 1 CTA button text (max 4 words).
│   │         Match avatar's EXACT language from their comments.
│   │         NEVER mention AI or technology. Sell outcome only.
│   │         GOOD: "Tired of Joint Pain? Move Freely Again"
│   │         BAD: "AI-Powered Joint Health Solution" [NO TECH JARGON]
│   │         BAD: "Revolutionary Breakthrough in Wellness Technology" [NO HYPE]
│   ├── write-features: Generate features section copy
│   │   Input: buyer-avatar.md, competitor-analysis.json
│   │   Output: copy-features.json
│   │   Spec: Exactly 3 features. Each: title (max 6 words), benefit (max 15 words),
│   │         proof point. Use FIBS: Feature → Impact → Benefit → Social proof.
│   ├── write-faq: Generate FAQ section copy
│   │   Input: social-proof-raw.json
│   │   Output: copy-faq.json
│   │   Spec: Exactly 5 Q&A pairs from top questions in social proof.
│   │         Question max 10 words. Answer max 30 words.
│   │         First FAQ addresses price objection.
│   ├── select-testimonials: Select and format testimonials
│   │   Input: social-proof-raw.json
│   │   Output: copy-testimonials.json
│   │   Spec: Exactly 5 comments. Must include: 1 specific result, 1 emotional
│   │         transformation, 1 addressing objection, 2 general praise.
│   │         Preserve EXACT wording — no paraphrasing.
│   └── write-order-bump: Generate order bump copy
│       Input: buyer-avatar.md
│       Output: copy-order-bump.json
│       Spec: bump title (max 8 words), price (≤40% of main product),
│             1-line pitch (max 15 words). Addresses secondary pain point.
└── Gate: All 5 copy artifacts exist, pass field-level validation

PHASE 3: TEMPLATE & CONFIG [unchanged from Jerry]
├── Owner: copywriter
├── Atomic Actions:
│   ├── apply-config: Map copy artifacts to config fields
│   │   Input: all copy JSON files
│   │   Output: product.config
│   │   Spec: Map each copy artifact to config fields. Preserve exact text.
│   │         Zero paraphrasing.
│   └── validate-config: Check config against HTML templates
│       Input: product.config, sections_html
│       Output: config-validation.json
│       Spec: Every {{variable}} has matching config field. 
│             Every field has non-empty value. Price fields are valid numbers.
│             Must pass 100%.
└── Gate: Config validation passes 100%

PHASE 4: IMAGES [unchanged from Jerry structure]
├── Owner: image-gen
├── Atomic Actions:
│   ├── gen-product: 6 product images (Runware FLUX, WebP, ≥800x800)
│   ├── gen-testimonials: 25 testimonial portraits with celebrity references
│   └── gen-context: 4 lifestyle/context images
└── Gate: All 35 images exist, correct format and dimensions

PHASE 5: BUILD [unchanged from Jerry]
├── Owner: copywriter
├── Atomic Actions:
│   ├── render-html: Concatenate sections, replace variables
│   └── validate-output: Check for remaining {{ }}, broken refs, section count
└── Gate: Zero {{ }}, all sections present, file size >50KB

PHASE 6: QA [ENHANCED with specific feedback]
├── Owner: builder
├── Atomic Actions:
│   ├── lint: Prebuild linter with specific failure reasons
│   ├── static-qa: HTML structure validation with line-level errors
│   ├── browser-qa: Playwright screenshots at 390px + 1440px
│   └── live-audit: Post-deploy verification
└── Gate: All checks pass. Failures include specific correction guidance.

PHASE 7: DEPLOY [unchanged]
├── Owner: qa-agent
├── Atomic Actions:
│   └── netlify-deploy: Deploy + verify HTTP 200
└── Gate: Deployed URL returns 200
```

### 4.2 Agent Brief Template (Hormozi-Enhanced)

Every agent brief follows this exact structure:

```markdown
# Agent Brief: [ATOMIC_ACTION_ID]

## WHAT to do
[Exact task description — one atomic action]

## WHERE to read
- Input 1: [exact file path]
- Input 2: [exact file path]

## WHAT to produce
- Output: [exact file path]
- Format: [JSON/Markdown/HTML with schema]

## HOW to verify
- Criterion 1: [specific, measurable]
- Criterion 2: [specific, measurable]

## WHY it matters
[Intent explanation — improves MiniMax performance]
Your output will be consumed by [next agent/phase] which needs [specific format]
because [reason]. This matters because [downstream impact].

## Examples
### GOOD output:
[paste actual example of correct output]

### BAD output:
[paste actual example of incorrect output]
[explain WHY it's bad]

## ERROR HANDLING
- If [specific error]: retry with [correction]
- If 3 attempts fail: report BLOCKED with [specific issue + attempts made]
```

### 4.3 Agent Report Template (Hormozi-Enhanced)

```json
{
  "action_id": "write-hero",
  "status": "success|failed|blocked",
  "attempted": ["generated headline", "generated subheadline", "generated CTA"],
  "outcome": {
    "success_count": 3,
    "failed_count": 0,
    "total": 3
  },
  "evidence": {
    "output_file": "copy/copy-hero.json",
    "field_count": 3,
    "word_counts": {"headline": 8, "subheadline": 14, "cta": 3},
    "validation": "pass"
  },
  "next_lane": "ready|blocked|needs_review",
  "if_blocked": {
    "issue": "specific description",
    "attempts_made": 3,
    "next_option": "concrete suggestion"
  }
}
```

### 4.4 Key Changes Summary

| Current System | Hormozi-Improved System | Principle |
|---|---|---|
| Role-based agent names | Workflow-based (atomic action IDs) | Workflow Thinking |
| Generic "research" phase | Atomic: fetch-competitor, scrape-social, build-avatar, validate-market | Granularity |
| Same model for all tasks | Model matching per task type (Gemini for outreach, GPT-5 for detailed analysis) | Multi-Agent Specialization |
| Pass/fail gates | Gates with specific failure reasons + correction examples | Feedback Loop Speed |
| No intent in briefs | Every brief explains WHY | Train Like a Human |
| No output examples | Good + Bad examples in every spec | Explicit Behavioral Specs |
| Vague agent reports | Evidence-based JSON reports with counts and file paths | Evidence > Claims |
| Missing context layer | Buyer avatar permanently embedded in copy phase | Data-First, AI-Second |
| No requirements audit | Phase 0: Question all requirements before starting | Elon's Algorithm |
| Copy can mention AI | Explicit ban on AI/tech jargon in all copy | Sell Outcome, Not Mechanism |
| 8 broad phases | 8 phases with 20+ atomic actions | Decompose Until Atomic |

---

## Appendix: Hormozi Quotes That Define Each Principle

| Principle | Source | Quote |
|---|---|---|
| Workflow Thinking | Video 2 | "Every business owner should be able to draw their business in terms of workflows of inputs and outputs rather than this is an org chart." |
| Domain Knowledge = Moat | Video 2 | "What kind of domain specific information you have that is not on the open web — that is your IP." |
| Data-First | Video 2 | "You can't be AI first, you need to be data first." |
| Multi-Agent Specialization | Video 2 | "The more specialized we can make them... each of them optimized around a singular goal." |
| Feedback Loop Speed | Video 2 | "It would make a mistake and I would say hey do this next time, and immediately every time it would do it." |
| Sell Outcome | Video 3 | "Sell the transformation and avoid the mechanism." |
| Question Requirements | Video 1 | "Question all requirements, delete the unnecessary, optimize what's left, accelerate, and then automate." |
| Remove Friction | Video 1 | "It's really just what are the 20 things I removed so there was nothing left but the thing that I needed to do." |
| Value Equation | Video 3 | "How painful do you make it for a business to actually get it implemented?" |
| Narrow Focus | Video 3 | "The more narrow the problem that you're defining, the easier it is to do it well." |
| Risk = Value | Video 2 | "The last bastion of value that a human can have is they can choose to take on risk." |
| Mental Stability | Video 1 | "Toughness: your fuse. Fortitude: steepness of behavior change. Resilience: how quickly you bounce back." |
