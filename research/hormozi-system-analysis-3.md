# KIRA System Design — Grounded in Hormozi's AI Framework

## Part 1: Hormozi's Complete AI Framework (Synthesized from 3 Videos)

### 1.1 The Core Philosophy: Workflows Over Roles

Hormozi's central insight for 2026: **shift from role-based thinking to workflow-based thinking.**

> "Every business owner should be able to draw their business in terms of workflows of inputs and outputs rather than this is an org chart." — Video 1

A person's "role" is really a circle with 6-7 workflows they're interjected into. Each workflow is a discrete input→process→output chain that can be individually automated, measured, or delegated. Titles are becoming meaningless. What matters is: **what are the atomic workflows, and what can be automated within each?**

### 1.2 The Elon Algorithm (Applied to AI Systems)

Hormozi repeatedly references Elon's operational algorithm:

1. **Question all requirements** — Why does this step exist?
2. **Delete the unnecessary requirements** — Remove anything that doesn't directly produce value
3. **Optimize what's left** — Make the remaining steps faster/cheaper/better
4. **Accelerate** — Speed up the optimized pipeline
5. **Automate** — Only automate AFTER optimization (never automate waste)

**Key implication for agent systems:** Most current agent architectures automate BEFORE optimizing. KIRA must enforce: decompose → delete → optimize → THEN automate.

### 1.3 Decomposition to Atomic Actions

> "Decompose until you can't reduce further." — Jerry Manifest principle derived from Hormozi

Every complex task breaks into atomic actions. Each atomic action:
- Has exactly ONE input and ONE output
- Produces exactly ONE artifact
- Can be verified independently
- Has explicit behavioral specifications (not vague traits)

This is the "inch wide, mile deep" principle applied to workflow design. A narrow problem solved extremely well beats a broad problem solved poorly.

### 1.4 The Value Equation (Applied to Agent Outputs)

Hormozi's value equation for business applies directly to agent system design:

```
Value = (Dream Outcome × Perceived Likelihood of Achievement) / (Time Delay × Effort & Sacrifice)
```

For agent systems, this translates to:
- **Dream Outcome** = The quality of final output (lander, copy, research pack)
- **Perceived Likelihood** = Gate pass rates, validator confidence scores
- **Time Delay** = Pipeline latency, from brief to deployed artifact
- **Effort** = Human intervention required, retries, context switching

**Design rule:** Every agent decision should maximize this ratio. If a phase adds delay without increasing quality, it violates the equation.

### 1.5 Sell the Transformation, Not the Mechanism

> "Tell them what life's going to be like once this thing is done and ask them if they want that. Sell the transformation and avoid the mechanism." — Video 3

For agent systems: **the human interface should describe desired outcomes, not technical steps.** The user says "build me a lander for this product" — not "run phase 1, then phase 2, then check the validator." The system abstracts complexity. Only the orchestrator (jerry-orchestrator) needs to see the pipeline.

### 1.6 Train Like a Human

> "AI learns almost exactly the same way humans do — through reinforcement training. You do a thing and you get an outcome. Yay or nay." — Video 2

Hormozi's training principles for AI agents:
- **Show what good looks like AND what to avoid** (examples + anti-patterns)
- **Give immediate, specific feedback** (not vague "that's wrong")
- **Behavioral specs, not personality traits** ("Write exactly 3 features, each max 6 words" — not "be creative")
- **Context before answers** — Always gather business context before generating output (the ACQ AI model)

### 1.7 Data First, AI Second

> "You can't be AI first, you need to be data first. Once you're data first and have a data capture and enrichment layer, then you can be AI enabled." — Video 2

Domain-specific data that's NOT on the open web is the real IP. For agent systems: the research artifacts, buyer avatars, social proof data — these are the proprietary knowledge base that makes outputs better than generic AI. Capture structured data at every phase, build a knowledge layer over time.

### 1.8 The Society of Agents Vision

> "We're going to get to a world where AIs will be able to go contract out to other AIs. I'm going to have a society of AIs running my business." — Video 2

Hormozi envisions agents that can:
- Identify a capability gap in real-time
- Find an external agent that specializes in that capability
- Facilitate the transaction automatically
- Integrate the result back into the workflow

The Replit architect model: a coding agent builds, an architect agent reviews and kicks back bad code, a testing agent validates. Multi-agent loops with specialized roles and feedback cycles.

### 1.9 Niche = Scale

> "If you're a generalist, it's really easy in the beginning, really hard to scale. If you're really narrow in the beginning, it makes it a little bit harder in the beginning but then really easy to scale." — Video 3

Applied to agent design: each agent should be EXTREMELY narrow. One agent = one domain of expertise. The orchestrator composes narrow agents into complex workflows. No generalist agents.

### 1.10 Human as Risk-Taker, AI as Executor

> "In a world where all human tasks can get automated by robots and AI, the last bastion of value that a human can have is they can choose to take on risk." — Video 1

Humans make decisions about WHAT to build and WHETHER to proceed. AI executes the HOW. Quality gates are human-approved, execution is AI-driven.

---

## Part 2: KIRA System Design

### 2.1 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    NELSON (Human Operator)                   │
│  Commands: /kira <product> | /status | /gate approve|reject  │
└───────────────────────┬─────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────┐
│                  REX (Launcher-Planner)                      │
│  • Receives product brief                                   │
│  • Writes plan with full phase breakdown                    │
│  • Spawns Orchestrator                                      │
│  • Reports status upward                                    │
│  MUST NOT: self-approve phases, micromanage execution       │
└───────────────────────┬─────────────────────────────────────┘
                        │ Plan + Contracts
                        ▼
┌─────────────────────────────────────────────────────────────┐
│              JERRY-ORCHESTRATOR (Execution Orchestrator)             │
│  • Owns live execution of ALL phases                        │
│  • Enforces phase gates (binary pass/fail)                  │
│  • Spawns Department Heads ≤3 concurrent                    │
│  • Independent verification (never trusts agent output)     │
│  • Escalates to REX after 2× department head failures       │
│  MUST NOT: delegate final QA, treat output as truth         │
└──────┬──────────┬──────────┬──────────┬──────────┬─────────┘
       │          │          │          │          │
       ▼          ▼          ▼          ▼          ▼
┌──────────┐┌──────────┐┌──────────┐┌──────────┐┌──────────┐
│  RESEARCHER   ││ DEPLOYER  ││ COUNCIL    ││ IMAGE-GEN  ││ COPYWRITER  │
│ Research ││  Copy    ││ Template ││  Images  ││  Build   │
│  Head    ││  Head    ││  Head    ││   Head   ││   Head   │
└────┬─────┘└────┬─────┘└────┬─────┘└────┬─────┘└────┬─────┘
     │           │           │           │           │
     ▼           ▼           ▼           ▼           ▼
┌──────────┐┌──────────┐┌──────────┐┌──────────┐┌──────────┐
│ Subagents││ Subagents││ Subagents││ Subagents││ Subagents│
│ (atomic  ││ (atomic  ││ (atomic  ││ (atomic  ││ (atomic  │
│ actions) ││ actions) ││ actions) ││ actions) ││ actions) │
└──────────┘└──────────┘└──────────┘└──────────┘└──────────┘

       ┌──────────────────────────────────────┐
       │        BUILDER (QA Head)              │
       │  • Static QA    • Browser QA         │
       │  • Live Audit   • Video Verify       │
       └──────────────────┬───────────────────┘
                          │
                          ▼
       ┌──────────────────────────────────────┐
       │       QA-AGENT (Deploy Head)         │
       │  • Netlify deploy • URL verification │
       └──────────────────────────────────────┘
```

### 2.2 Agent Roles and Communication

**Communication Protocol** (Hormozi "train like a human" principle):

**Parent → Child Brief** (required fields):
1. **Task description** — Exactly what to do (behavioral spec, not personality)
2. **Input files** — Where to read from (≤6 files, absolute paths)
3. **Output format** — What to produce, exact path and schema
4. **Pass criteria** — How to verify success (binary, measurable)
5. **Error handling** — Retry strategy, skip/abort logic
6. **Intent explanation** — WHY this task matters (improves model performance)
7. **Examples** — Show good output AND anti-patterns

**Child → Parent Report** (required fields):
1. What was attempted
2. Outcome (success/failed counts)
3. Evidence (file paths, URLs, screenshots)
4. Next lane status
5. Blocker description (if failed after 3 attempts)

**Escalation Chain:**
```
Subagent → Department Head (max 2 retries)
  → jerry-orchestrator (max 2 retries)
    → REX (re-scope, switch owner, split into smaller units)
```

### 2.3 Decomposition Model

**3-Level Granularity:**

```
Level 1: PHASE (owned by Department Head)
  ├── Level 2: ATOMIC ACTION (spawned as subagent)
  │     ├── Level 3: OPERATIONS (within subagent prompt)
  │     └── One artifact per atomic action
  └── Gate: binary pass/fail before next phase
```

**Atomic Action Rules** (Hormozi decomposition):
- Exactly ONE input source
- Exactly ONE output artifact
- Explicit behavioral specification (exact counts, word limits, format)
- Independent verifiability
- No cross-dependencies between sibling atomic actions (only sequential deps)

### 2.4 Execution Model

**Sequential phases, parallel subagents within phase:**

```
Phase 1 (Research) ──→ Gate ──→ Phase 2 (Copy) ──→ Gate ──→ ...
  │                              │
  ├── fetch-competitor           ├── write-hero
  ├── scrape-social              ├── write-features
  ├── build-avatar               ├── write-faq
  └── validate-market            └── select-testimonials
     (parallel)                     (parallel within constraints)
```

**Rules:**
- Max 3 concurrent Department Heads active
- Max 6 total subagents in flight
- One phase at a time (no phase-skipping)
- One owner per phase (no ambiguous ownership)
- Pass raw inputs to subagents, never summaries

### 2.5 Quality Gates and Review System

**Hormozi's Gate Principles:**
- Each gate is **binary** — pass or fail, no "partial pass"
- Failed gates **halt the pipeline** — fix the artifact, re-validate, then proceed
- No action proceeds until its dependencies' artifacts exist and validate
- jerry-orchestrator performs **independent verification** — never trusts agent output as truth

**Gate Types:**

| Gate | Type | Owner | Criteria |
|------|------|-------|----------|
| Research Validation | Threshold ≥7/10 | researcher | Does product solve avatar's pain points? |
| Config Validation | 100% match | copywriter | Every {{variable}} has config field, no empty values |
| Prebuild Lint | Binary | jerry-orchestrator | All fields present, ≥6 product images, prices valid |
| Static QA | Section count | builder | All sections render, no broken refs, no {{ }} |
| Browser QA | Screenshot + scroll | builder | 390px + 1440px screenshots, FAQ interactive, no console errors |
| Live Audit | HTTP + content | builder | HTTP 200, all sections present, pricing visible |
| Video Verify | Full walkthrough | builder | Page load <3s, all prices visible, no errors |

### 2.6 State Management and Persistence

**Artifact-Based State** (not conversation-based):

```
project-root/
├── contracts/
│   └── kira-manifest.json          # Phase definitions, agents, gates
├── research/
│   ├── researcher-research-pack.md       # L1 output
│   ├── buyer-avatar.md              # Atomic action output
│   ├── social-proof-raw.json        # Atomic action output
│   └── market-proof-report.json     # Gate artifact
├── copy/
│   ├── copy-hero.json               # Atomic action output
│   ├── copy-features.json
│   ├── copy-faq.json
│   └── product.config               # Aggregated config
├── images/
│   ├── product-*.webp
│   └── testimonial-*.webp
├── build/
│   └── index.html                   # Final rendered output
├── qa/
│   ├── lint-report.json
│   ├── static-qa-report.json
│   ├── browser-qa-report.json
│   └── live-audit-report.json
└── state.json                       # Current phase, status, blockers
```

**State Machine:**
```json
{
  "current_phase": "copy",
  "phases_completed": ["research"],
  "active_subagents": ["write-hero", "write-features"],
  "blockers": [],
  "gate_status": {
    "research-validation": "passed",
    "config-validation": "pending"
  },
  "retry_counts": {}
}
```

### 2.7 Context and Memory System

**Hormozi's "Data First" Principle Applied:**

1. **Per-Project Context** — All artifacts persist as files (the knowledge base)
2. **Cross-Project Learning** — Successful patterns saved to `~/.openclaw/research/patterns/`
3. **Agent Memory** — Each agent gets only the files it needs (≤6 input files, ≤180 words brief)
4. **No Context Pollution** — Agents never receive full conversation history, only their brief + inputs

**Context Budget Rules:**
- Brief: ≤180 words (forces precision)
- Input files: ≤6 per agent call
- Success bullets: ≤3 in reports
- Raw inputs preferred over summaries (anti-bloat principle)
- JSON contracts are source of truth, not narrative

### 2.8 Human Interface

**Commands:**

```
/kira <product> [options]     # Launch full pipeline
  --no-deploy                 # Run everything except deploy
  --deploy-prod               # Full pipeline including deploy
  --from <phase>              # Resume from specific phase

/status                       # Show current phase, active agents, blockers
/gate approve|reject [reason] # Human gate decision
/blocker <message>            # Report a blocker to REX
/retry <phase|agent>          # Force retry of specific component
/abort                        # Cancel current pipeline
```

**Status Display:**
```
KIRA Pipeline: "BlueWidget Pro"
Phase: 4/10 (BUILD) — copywriter active
├─ ✅ Research (researcher) — 4 artifacts
├─ ✅ Copy (deployer) — 5 artifacts
├─ ✅ Template Prep (council) — sections/*.html
├─ 🔄 Build (copywriter) — rendering index.html
├─ ⏸️ Prebuild Lint — waiting
├─ ⏸️ Static QA — waiting
├─ ⏸️ Browser QA — waiting
├─ ⏸️ Deploy — waiting
├─ ⏸️ Live Audit — waiting
└─ ⏸️ Video Verify — waiting
Active Subagents: 0/6
Blockers: None
```

---

## Part 3: Implementation Roadmap

### Phase 1: MVP (Week 1-2) — "Atomic Actions Work"

**Goal:** Prove that Hormozi-style decomposition produces better outputs than monolithic agents.

- [ ] Write `kira-manifest.json` with all phase definitions and behavioral specs
- [ ] Implement REX → jerry-orchestrator handoff with brief template
- [ ] Implement 3 Department Heads (researcher, deployer, copywriter) with atomic action subagents
- [ ] Wire up file-based artifact passing (no conversation state)
- [ ] Implement 3 gates: Research Validation, Config Validation, Build Validation
- [ ] Test with single product end-to-end
- [ ] Measure: time-to-lander, gate pass rates, human intervention count

**Success Metric:** Land a product from brief to deployable HTML with ≤3 human interventions.

### Phase 2: Polish (Week 3-4) — "The Full Team"

**Goal:** Add all Department Heads and the complete QA chain.

- [ ] Add council (template prep), image-gen (images), builder (QA), qa-agent (deploy)
- [ ] Implement full QA chain (lint → static → browser → live → video verify)
- [ ] Add image generation pipeline (Runware FLUX integration)
- [ ] Implement escalation chain (subagent → dept head → jerry-orchestrator → rex)
- [ ] Add `/status`, `/gate`, `/blocker` commands
- [ ] Implement retry logic with tighter briefs on each retry
- [ ] Measure: end-to-end latency, QA pass rates, deploy success rate

**Success Metric:** Full pipeline runs autonomously except for 2 human gates (pre-deploy, post-deploy).

### Phase 3: Advanced (Week 5-8) — "The Society of Agents"

**Goal:** Implement Hormozi's vision of agents contracting other agents.

- [ ] Build pattern library from successful runs (cross-project learning)
- [ ] Implement dynamic agent selection (Orchestrator picks best agent for task)
- [ ] Add external agent marketplace integration (agents contracting agents)
- [ ] Implement ACQ AI-style context layer (business data enriches all decisions)
- [ ] Add self-improvement loop (agents learn from gate failures)
- [ ] Build analytics dashboard (track value equation metrics over time)
- [ ] Measure: output quality improvement over iterations, human intervention reduction

**Success Metric:** System self-improves across 10 consecutive runs with measurable quality increase.

---

## Part 4: Migration Strategy (Teddy/Jerry → KIRA)

### 4.1 What Stays (Proven Contracts)

From **Teddy:**
- Agent roster with specialized roles (Rex, jerry-orchestrator, researcher, deployer, etc.)
- Minimax constraints (180-word briefs, 6 input files, 3 max dept heads)
- Escalation chain structure
- Phase-based sequential execution
- Binary gate enforcement

From **Jerry:**
- Atomic action decomposition model
- Behavioral specifications for each action
- One-output-per-brief rule
- Process map first philosophy
- Gate rules (binary, halt-on-fail, dependency-based)

### 4.2 What Changes (Hormozi Upgrades)

| Teddy/Jerry | KIRA | Why (Hormozi Principle) |
|-------------|------|------------------------|
| 10 phases | 10 phases (same count) | Working well, don't change |
| F1 driver names | Keep F1 names | Convention works |
| Manual state tracking in conversation | File-based `state.json` | Data first, not conversation first |
| Briefs sometimes vague | Enforce 7-field brief template | "Train like a human" — explicit specs |
| No cross-project learning | Pattern library in `~/.openclaw/research/` | Data compounds over time |
| Sequential subagents | Parallel subagents within phase | Optimize before automating |
| No value equation tracking | Track latency × quality metrics | Hormozi value equation |
| Validator as external script | Integrated gate system | Atomic action = ONE gate |
| Teddy-only (lander focused) | Domain-agnostic architecture | "Inch wide" per domain, not per system |

### 4.3 Migration Steps

1. **Don't migrate existing Teddy/Jerry** — they work for their domain. KIRA is a new system.
2. **Extract contracts** — Port `teddy-manifest.json` structure into `kira-manifest.json` with Hormozi upgrades
3. **Port agent definitions** — Same agents, add behavioral specs from Jerry's atomic actions
4. **Build alongside** — Run KIRA in parallel on new products while Teddy handles existing pipeline
5. **Validate** — Compare KIRA outputs against Teddy outputs on same product (quality benchmark)
6. **Gradual cutover** — Move products to KIRA as it proves equal or better quality

### 4.4 Key Differentiators: Why KIRA Over Teddy

| Dimension | Teddy | KIRA |
|-----------|-------|------|
| Scope | Landing pages only | Domain-agnostic (any complex workflow) |
| Learning | Per-run only | Cross-run pattern library |
| Agent Selection | Fixed per phase | Dynamic, data-driven |
| Quality Model | Gate pass/fail | Value equation (outcome/delay/effort) |
| Human Interface | CLI scripts | Structured commands with status display |
| Self-Improvement | None | Agents learn from gate failures |
| Context | Per-conversation | Per-project files + cross-project patterns |

---

## Appendix: Hormozi Principles → KIRA Design Decision Map

| Hormozi Principle | Source | KIRA Design Decision |
|-------------------|--------|---------------------|
| Workflows over roles | Video 1 | Phase = workflow, not role. Agents own workflows. |
| Elon's algorithm | Video 1 | Decompose → delete → optimize → accelerate → automate (in order) |
| Atomic decomposition | Jerry (derived) | 3-level: Phase → Atomic Action → Operations |
| Value equation | Videos 1-3 | Track (quality × likelihood) / (latency × effort) per pipeline run |
| Sell transformation | Video 3 | Human interface = outcome commands, not technical steps |
| Train like a human | Video 2 | 7-field brief template with examples + anti-patterns |
| Data first, AI second | Video 2 | File-based artifacts, pattern library, no conversation state |
| Society of agents | Video 2 | Orchestrator can spawn external specialized agents |
| Niche = scale | Video 3 | Each agent = narrow specialty, no generalist agents |
| Human = risk-taker | Video 1 | Human approves gates, AI executes within gates |
| Don't automate waste | Elon algorithm | Behavioral specs enforce efficiency before automation |
| Environment shapes behavior | Video 1 | ≤6 input files, ≤180 word briefs = friction-free agent focus |

---

*Document generated from analysis of 3 Hormozi interview transcripts (4,416 lines total) plus existing Teddy/Jerry contract schemas. Total word target: 4,000-5,000.*
