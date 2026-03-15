# Superpowers Framework — Deep Analysis for Jerry Integration

> Sources: [pcvelz/superpowers](https://github.com/pcvelz/superpowers) (Claude Code fork), [obra/superpowers](https://github.com/obra/superpowers) (upstream), and minimax-agent-comm SKILL.md
> Date: 2026-03-15

---

## 1. MEMORY SYSTEMS — State, Decisions & Context Across Sessions

Superpowers does **not** use a persistent memory store. Instead, it encodes memory through **three artifact layers**:

### 1.1 Design Documents (specs)
- Saved to `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`
- Committed to git → survives session boundaries
- Contains: architecture decisions, component breakdown, trade-off rationale, acceptance criteria
- **Not just a spec** — it's the canonical memory of *why* decisions were made

### 1.2 Plan Documents
- Saved to `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md`
- Contains: file-level decomposition, exact code snippets, verification commands, commit messages
- Every step is bite-sized (2-5 min) with expected output documented

### 1.3 Task Persistence Files (`.tasks.json`)
- Co-located with plan: `plan.md` → `plan.md.tasks.json`
- JSON structure: `[{id, subject, status, blockedBy}]`
- Updated after every status change
- **Key innovation**: Any new session can resume by reading this file. The `executing-plans` skill auto-restores native tasks from JSON if they're missing from the runtime.

### 1.4 What Jerry Can Learn
| Superpowers Pattern | Jerry Equivalent |
|---|---|
| `docs/superpowers/specs/` | `research/` directory (already exists) |
| `docs/superpowers/plans/` | Jerry plan files in workspace |
| `.tasks.json` persistence | **MISSING** — Jerry has no cross-session task state file |
| Git-committed specs | Partially exists (CLAUDE.md, AGENTS.md) |

**Gap**: Jerry currently relies on LCM (Lossless Context Management) for memory across sessions. Superpowers' `.tasks.json` approach is more explicit and machine-readable. Consider a `jerry-tasks.json` per project.

---

## 2. WORKFLOW PATTERNS — Decomposition Into Atomic Tasks

### 2.1 The Complete Pipeline

```
User Idea
    ↓
[1] BRAINSTORMING → Socratic Q&A → Design Doc → Spec Review Loop → User Approval
    ↓
[2] GIT WORKTREES → Isolated branch + setup + baseline test verification
    ↓
[3] WRITING PLANS → File decomposition → Bite-sized tasks → Native task creation → Dependency wiring → Plan Review Loop
    ↓
[4] EXECUTION (choose one path):
    ├── [4a] SUBAGENT-DRIVEN DEV → Per-task dispatch → Implementer → Spec Review → Code Quality Review → Next task
    └── [4b] EXECUTING PLANS → Sequential batch execution → Human checkpoints
    ↓
[5] FINAL REVIEW → Full codebase review
    ↓
[6] FINISHING BRANCH → Verify tests → Merge/PR/Keep/Discard → Cleanup worktree
```

### 2.2 Brainstorming — The Design Gate

**Key rules:**
- **Hard gate**: No code, no scaffolding, no implementation until design approved
- **One question at a time** — never overwhelm
- **2-3 approaches with trade-offs** — always explore alternatives
- **Section-by-section approval** — present design in chunks, get sign-off per section
- **Spec review loop**: Dispatch a `spec-document-reviewer` subagent; fix issues and re-dispatch (max 5 iterations, then escalate to human)
- **Anti-pattern busted**: "This is too simple to need design" — EVERY project goes through brainstorming, even a todo list

**Scope check**: If request describes multiple independent subsystems, decompose first. Each sub-project gets its own spec → plan → implementation cycle.

### 2.3 Writing Plans — The Decomposition Gate

**Key rules:**
- Each step = one atomic action (2-5 minutes)
- Every step has: exact file paths, complete code, verification commands, expected output
- TDD-first: "Write failing test" → "Verify it fails" → "Write minimal code" → "Verify it passes" → "Commit"
- **Plan review loop**: Same pattern as spec review — dispatch `plan-document-reviewer`, fix, re-dispatch
- Native task creation with dependency wiring via `TaskCreate` + `TaskUpdate(blockedBy)`
- **Execution handoff**: User chooses Subagent-Driven (same session) vs Parallel Session (separate)

### 2.4 What Jerry Can Learn

| Superpowers Atomic Pattern | Jerry's Current Approach | Gap |
|---|---|---|
| 2-5 min task granularity | Variable — some tasks are large | Jerry needs harder granularity enforcement |
| Exact file paths in every task | Often specified but not always | Make file paths mandatory in briefs |
| Expected output per step | Sometimes implicit | Require explicit expected output in contracts |
| TDD per task (red-green-refactor) | Not enforced in Jerry lander flow | Could add for Jerry's code-producing agents |
| Spec/plan review loops (subagent) | Exists via qa-chief / toto | More formal review-loop structure |
| Scope check → decompose | Partial in brainstorming | Formalize "if >N subsystems, decompose first" |

---

## 3. SUBAGENT ORCHESTRATION — Dispatch, Monitor & Gate

### 3.1 Subagent-Driven Development (Primary Pattern)

This is the core Superpowers subagent pattern. **Not parallel** — it's sequential with quality gates:

```
For each task in plan:
  1. DISPATCH implementer subagent (fresh, isolated context)
     - Provide FULL task text (never make subagent read plan file)
     - Provide curated context (never dump session history)
     - Subagent asks questions → answer before proceeding
     - Subagent implements → tests → commits → self-reviews
  
  2. DISPATCH spec-compliance reviewer subagent
     - Checks: does code match the spec? Nothing missing? Nothing extra?
     - If issues → implementer fixes → re-review (loop until approved)
  
  3. DISPATCH code-quality reviewer subagent
     - Checks: clean code, test coverage, patterns
     - If issues → implementer fixes → re-review (loop until approved)
  
  4. MARK task completed (only after both reviews pass)
  
After all tasks:
  5. DISPATCH final code reviewer (full implementation review)
  6. FINISH branch (verify tests → merge/PR/keep/discard)
```

**Key design decisions:**
- **One implementation subagent at a time** (no parallel implementation — prevents file conflicts)
- **Two-stage review**: spec compliance FIRST, then code quality (order matters — wrong order wastes reviews on code that doesn't match spec)
- **Fresh subagent per task** — no context pollution between tasks
- **Controller (parent) curates context** — subagent never inherits parent's session history
- **Model selection by task complexity**: cheap model for mechanical tasks, standard for integration, most capable for architecture/review

### 3.2 Implementer Status Handling

The implementer reports one of four statuses. **Critical pattern for Jerry:**

| Status | Meaning | Action |
|---|---|---|
| `DONE` | Work complete | Proceed to spec review |
| `DONE_WITH_CONCERNS` | Complete but flagged doubts | Read concerns, address if correctness/scope issue, then review |
| `NEEDS_CONTEXT` | Missing information | Provide context, re-dispatch |
| `BLOCKED` | Cannot complete | Assess: context gap? Needs more capable model? Task too large? Plan wrong? Fix and re-dispatch |

**Rule**: Never ignore an escalation. If subagent says it's stuck, something needs to change.

### 3.3 Dispatching Parallel Agents (Secondary Pattern)

For **independent** problem domains (debugging, investigating multiple failures):

```
Identify independent domains → Dispatch one agent per domain → Agents work concurrently → Review and integrate
```

**When to use**: 3+ test files failing with different root causes, multiple subsystems broken independently, no shared state between investigations.

**When NOT to use**: Related failures, need full system context, shared state (agents editing same files).

**Key**: No `blockedBy` for parallel tasks (they're independent by definition). Controller syncs `.tasks.json` after completion (not the dispatched agents).

### 3.4 What Jerry Can Learn — Mapping to minimax-agent-comm

Superpowers' subagent patterns map directly to Jerry's agent hierarchy via minimax-agent-comm:

| Superpowers | Jerry/minimax-agent-comm | Key Insight |
|---|---|---|
| Controller curates context | Parent → Child brief: include inputs, outputs, pass criteria, error handling | **Never dump session history** — construct exactly what child needs |
| Implementer asks questions | Child reports `NEEDS_CONTEXT` | Parent must answer before letting child proceed |
| Spec reviewer checks compliance | qa-chief / toto validates gates | Formal review checklist per phase |
| Model selection by complexity | Different agents for different tasks (image-gen for images, researcher for code) | Route to specialist, not generalist |
| Status: `DONE_WITH_CONCERNS` | **MISSING in Jerry** — only pass/fail | Add concern-reporting to contracts |
| `.tasks.json` persistence | **MISSING** — Jerry has no task state file | Add task persistence for cross-session resume |
| Sequential with gates | Sequential phases with gates | Already exists in pink-flow / teddy |

---

## 4. TASK DEPENDENCY ENFORCEMENT

### 4.1 Native Task Management (Claude Code v2.1.16+)

Superpowers' CC fork uses Claude Code's native task tools:

```
TaskCreate → subject, description, activeForm
TaskUpdate → taskId, addBlockedBy: [prereq-task-ids]
TaskList → show all tasks with status and dependencies
TaskUpdate → status: in_progress | completed
```

**Dependency enforcement is runtime**: Task 2 is literally blocked until Task 1 completes. The agent **cannot** front-run or skip tasks because the native task manager enforces ordering.

### 4.2 Dual Persistence

Tasks exist in two places simultaneously:

1. **Native task runtime** — real-time status visible to user (pending/in_progress/completed), dependency enforcement
2. **`.tasks.json` file** — JSON persistence co-located with plan, updated after every status change

The `.tasks.json` enables cross-session resume: a new session reads the file, recreates native tasks if empty, and picks up from the first `pending`/`in_progress` task.

### 4.3 What Jerry Can Learn

| Superpowers Pattern | Jerry Current | Gap |
|---|---|---|
| Native `blockedBy` enforcement | Contracts specify dependencies in text, but not machine-enforced | Could add dependency metadata to agent packets |
| Runtime dependency blocking | Relies on sequential phase ordering | Phase gates are strong but not fine-grained |
| `.tasks.json` persistence | No equivalent | **High-value addition**: task state file per workflow |
| `TaskList` visibility | No equivalent — relies on Nelson checking logs | Could expose task status to user |

---

## 5. BRAINSTORMING → PLANS → EXECUTION Flow

### 5.1 Exact Methodology

**Phase 1: Brainstorming (Socratic Design)**
1. Explore project context (files, docs, recent commits)
2. Ask clarifying questions — ONE at a time, multiple choice preferred
3. Propose 2-3 approaches with trade-offs + recommendation
4. Present design in sections — get user approval per section
5. Write design doc to `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`
6. Spec review loop (subagent reviews, fix issues, re-dispatch, max 5 iterations)
7. User reviews written spec → approval required before proceeding
8. Transition → invoke `writing-plans` skill (ONLY permitted next action)

**Phase 2: Writing Plans (Decomposition)**
1. Check for existing tasks from brainstorming (`TaskList`)
2. Map file structure (which files created/modified, responsibilities)
3. Write plan with bite-sized tasks (2-5 min each)
4. Each task has: exact file paths, complete code, verification steps, commit command
5. Create native tasks with `TaskCreate` + set dependencies with `TaskUpdate(blockedBy)`
6. Plan review loop (subagent reviews each chunk, fix, re-dispatch)
7. Write `.tasks.json` persistence file
8. User chooses execution mode: Subagent-Driven vs Parallel Session

**Phase 3: Execution**

*Path A — Subagent-Driven Development:*
1. Extract all tasks from plan (read plan once, parse all tasks)
2. For each task:
   - Dispatch implementer subagent with full task text + curated context
   - Answer any questions
   - Dispatch spec-compliance reviewer (loop until ✅)
   - Dispatch code-quality reviewer (loop until ✅)
   - Mark task completed
3. Final code review (full implementation)
4. Finish branch (verify tests → merge/PR/keep/discard)

*Path B — Executing Plans (parallel session):*
1. Load plan + `.tasks.json`
2. Review plan critically, raise concerns
3. Execute tasks sequentially following plan steps exactly
4. Stop and ask when blocked
5. Finish branch after all tasks complete

### 5.2 Design Principles That Enable the Flow

- **Hard gates at every transition** — can't skip brainstorming, can't skip plan review, can't skip execution reviews
- **Terminal states are explicit** — brainstorming's ONLY terminal state is invoking writing-plans; writing-plans' ONLY terminal action is `AskUserQuestion` about execution mode
- **Plan mode is forbidden** — Superpowers explicitly blocks `EnterPlanMode`/`ExitPlanMode` in all skills because it traps the session and restricts Write/Edit tools
- **YAGNI enforced at every layer** — remove unnecessary features from designs, write minimal code to pass tests
- **Evidence over claims** — every step requires verification, every report requires file paths/screenshots/URLs

### 5.3 Comparison to Jerry's Current Flow

| Stage | Superpowers | Jerry (Teddy/Pink) |
|---|---|---|
| Ideation | Socratic Q&A, one question at a time | Research phase (product-research, bulletproof-research) |
| Design | Design doc with section-by-section approval | Council decisions (7-guru in pink-flow) |
| Review | Spec review subagent (max 5 iterations) | qa-chief validates gates |
| Planning | File-level decomposition, bite-sized tasks, TDD steps | teddy-subagent-packet-template.md |
| Execution | Subagent-driven with two-stage review | Sequential phases with department heads |
| Quality gates | Spec compliance → Code quality → Final review | toto, qa-chief, lander-preflight |
| Completion | Finish branch (merge/PR/keep/discard) | pink-deployer with audit + rollback |

**Key differences:**
1. **Superpowers is more granular** — tasks are 2-5 min; Jerry's phases can be much larger
2. **Superpowers has explicit review loops** — each task gets spec + quality review; Jerry's reviews are phase-level
3. **Superpowers has task persistence** — `.tasks.json` for cross-session resume; Jerry relies on LCM
4. **Jerry has stronger parallelism** — department heads dispatch 4-5 agents simultaneously; Superpowers is mostly sequential
5. **Jerry has model routing built in** — different models for different agents; Superpowers suggests model selection but doesn't enforce it

---

## 6. RECOMMENDED INTEGRATIONS FOR JERRY

### 6.1 High Priority

1. **Add `.tasks.json` persistence**
   - Per-workflow task state file alongside plan files
   - Updated after every agent completes
   - Enables cross-session resume without LCM expansion
   - Structure: `{planPath, tasks: [{id, subject, status, blockedBy}], lastUpdated}`

2. **Add `NEEDS_CONTEXT` and `DONE_WITH_CONCERNS` statuses to contracts**
   - Currently Jerry agents report pass/fail
   - Add explicit "I need more info" and "I completed but have concerns" statuses
   - Parent must handle each appropriately (never ignore escalation)

3. **Implement two-stage review per atomic task**
   - Current: phase-level gates (qa-chief validates after phase completes)
   - Better: after each atomic task, dispatch spec-compliance reviewer THEN code-quality reviewer
   - Catches issues early, before they compound across tasks

### 6.2 Medium Priority

4. **Add plan review loop**
   - Before execution, dispatch a plan-reviewer subagent
   - Fix issues, re-dispatch (max 5 iterations)
   - Prevents bad plans from reaching execution

5. **Formalize scope check**
   - If request describes >N independent subsystems, decompose first
   - Each sub-project gets its own spec → plan → implementation cycle
   - Prevents over-scoped projects from being attempted as one unit

6. **Model selection by task complexity**
   - Cheap model for mechanical tasks (isolated functions, clear specs)
   - Standard model for integration tasks (multi-file coordination)
   - Capable model for architecture/design/review tasks
   - Jerry already routes to different agents — formalize the routing rules

### 6.3 Low Priority (Nice to Have)

7. **Hard gates with explicit terminal states**
   - Each phase's only permitted next action is explicitly named
   - Prevents the agent from skipping ahead or choosing wrong next step

8. **Evidence-based reporting standards**
   - Every child → parent report must include: what was done, success/fail counts, evidence (file paths, URLs, screenshots), next lane status
   - Already partially exists in minimax-agent-comm — enforce more strictly

9. **Spec/design documents as persistent memory**
   - Write design decisions to committed markdown files
   - Use as canonical source of "why" across sessions
   - Partially exists (research directories) — formalize the pattern

---

## 7. KEY TAKEAWAY

Superpowers' core insight is **mandatory workflows with hard gates**. The agent doesn't have a choice about whether to brainstorm, plan, or review — the skills enforce it. This is fundamentally different from "suggestions" or "best practices" that the agent can rationalize its way around.

Jerry already has strong phase gating (pink-flow's 7-guru council, teddy's strict phases, toto's validation). The biggest additions from Superpowers would be:

1. **Task persistence** (`.tasks.json`) for cross-session resume
2. **Two-stage per-task review** (spec compliance → code quality) instead of just phase-level review
3. **Richer subagent status handling** (`NEEDS_CONTEXT`, `DONE_WITH_CONCERNS`)
4. **Scope check with decomposition** before attempting over-scoped work

These four changes would make Jerry's already-strong pipeline more resilient, more granular, and easier to resume across sessions.
