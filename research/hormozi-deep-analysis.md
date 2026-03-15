# Hormozi Deep Analysis: AI Agent Methodology

**Source**: Alex Hormozi, "How to Win with AI in 2026" (YouTube ID: 92ReEZwYBQQ)
**Date**: March 15, 2026
**Prepared for**: Jerry Template Implementation

---

## Executive Summary

Alex Hormozi's AI agent methodology is fundamentally a **workflow-decomposition paradigm** built on one core insight: *you have to train AI the way you train a human*. The entire framework reduces to breaking business functions into atomic actions, creating explicit behavioral specifications for each action, and then orchestrating them through a process map that mirrors how a human would execute the work.

The key shift Hormozi identifies is moving from **roles-based growth** (hiring an "editor") to **workflow-based automation** (deploying agents for specific atomic actions within a workflow). This is not just an operational preference—it's a structural requirement because machines don't understand vague language, and neither do humans (we just fake it).

---

## 1. Core Principles (With Exact Quotes)

### Principle 1: Roles → Workflows
> "Shifting away from thinking about roles-based growth and expansion towards workflow-based automation."

Hormozi argues that instead of hiring a person to fill a role ("I want to hire an editor"), you should decompose that role into the 4-5 (or 16) actual activities that person performs, and create an agent for each atomic action. The business is not a collection of roles—it's a collection of workflows.

### Principle 2: The Business Is One Linear Workflow
> "A fun project is thinking like can you actually draw your entire business in one linear workflow because it does happen and if you can't draw it how the f*** do you have a business right?"

Every business, at the most granular level, is a sequence of actions: "this action to this action to this action to this action all the way through." Hormozi estimates this can be 120+ discrete actions from "inbound lead to dirt."

### Principle 3: Train Like a Human
> "You have to train it the way you train a human. So saying like, well, I'm going to bring this human in and tell them nothing and expect them to do a good job is ridiculous. But somehow we like believe that a machine should be able to do that."

This is the most critical principle. The expectation that AI should "just work" without training is as absurd as expecting a new hire to perform without onboarding. Every agent needs explicit instructions, context, and iterative refinement—exactly like training a human employee.

### Principle 4: Black and White Observable Behavior
> "It's all about being black and white with observable behavior... this is where vague language like machines do not understand like vague language. Also, neither do humans. We just nod our heads because we've been reinforced for doing so."

The entire methodology demands **explicit behavioral specifications**. Vague instructions like "be more charismatic" are worthless. Instead: "raise your voice in this way, talk faster, raise your head when speaking, nod when the other person's talking." Every behavior must be observable and measurable.

### Principle 5: Teaching a Toddler Analogy
> "As though you were teaching a toddler, you have to work the same way with the machine, but the machine never forgets."

Instructions must be at the level of granularity you'd use teaching a toddler—breaking every action into its constituent steps. The machine's advantage: once trained, it never forgets the training.

### Principle 6: Decompose Until You Can't Reduce
> "One word turns into six actions and it's just continuing down until there's you can't reduce it anymore and then that's what you automate."

The decomposition process continues until you reach irreducible atomic actions. A single step like "post" becomes: go to the page, look at the schedule, see what was last posted, add three hours to it, etc. Each "word" becomes 6+ actions.

### Principle 7: Updating the Prompt = Updating Training
> "Continuing to update that prompt which is literally just like updating the training for a human being of like actually do this too just like you would with an editor but doing that across every function of the business."

Prompt iteration is equivalent to ongoing employee training. You observe outputs, identify gaps, and update the instructions—the same feedback loop you'd use with a human.

### Principle 8: Break Down What the Human Actually Does
> "What would an editor do? The first thing it would do is clip out the individual portions... Okay, now that we have those 10 conversations, look through this and try to find the highest tension moment."

You must think like the human doing the job. Ask: "What would an editor do first?" Then model that sequence exactly. In Hormozi's example, an AI video editor: segments transcripts by speaker → finds highest tension moment → starts clip there → removes ums/ahs → collapses to key points → exports.

---

## 2. Memory and State Management Patterns

### What Hormozi Describes
Hormozi does not explicitly address "memory systems" in the traditional AI sense, but his methodology implies a specific state management pattern:

1. **Prompt as Persistent Memory**: The updated prompt IS the memory. "Continuing to update that prompt which is literally just like updating the training for a human being." Each iteration of the prompt encodes accumulated learnings.

2. **Machine Never Forgets**: "The machine never forgets" — this is the key advantage. Unlike human training where knowledge degrades, the prompt persists perfectly. The "memory system" is the prompt itself.

3. **Documentation as Institutional Memory**: From the lessons-reference: "Documenting your learning as if you're writing to a future version of yourself turns fleeting insights into reusable assets." After a project, write a debrief: "What did we try? What worked better than expected? What failed and why? What would I do differently next time?"

4. **Checklists and SOPs as Memory Externalization**: "SOPs add more detail: screenshots, scripts, templates, and decision rules. They're especially useful when delegating. Instead of keeping the process in your head, you externalize it so others can follow it reliably."

### Implementation for Jerry
For Jerry, the memory system should be:
- **State File**: JSON state file tracking current phase, owner, status, history (like `qa/teddy-run-state.json` in Teddy)
- **Prompt Accumulation**: Updated prompts that encode learnings from each run
- **Debrief Documents**: Post-run documentation of what worked/failed
- **SOP Library**: Structured documents for each workflow that get refined over time

---

## 3. Process Map Creation Methodology

### Hormozi's Exact Method (from transcript)

**Step 1: Start with Big Ideas First**
> "Start with the big ideas first. So, it's like, okay, I have an idea and then I make a script and then I shoot it and then we export the clip and then we edit it and then we post it. Okay, that's the big picture."

Begin with the highest-level workflow stages. Don't go granular yet—map the macro flow.

**Step 2: Expand Each Stage**
> "Underneath of each of those, there's probably six or seven things that actually happen in order to post it."

For each macro stage, identify the 6-7 sub-actions that actually occur.

**Step 3: Continue Decomposing**
> "One word turns into six actions and it's just continuing down until there's you can't reduce it anymore and then that's what you automate."

Keep decomposing until irreducible atomic actions are reached.

**Step 4: Map the Entire Business**
> "It might be 120 actions that go from inbound lead to dirt, whatever, right? And it's getting granular."

The full process map should trace every action from initial trigger to final outcome.

### Process Map Structure (from Teddy implementation)

The Teddy template implements this methodology with:

1. **Phase-Based Workflow**: 9 sequential phases (research → copy → template-prep → images → build → static-qa → browser-qa → deploy → video-verify)
2. **Single Owner per Phase**: Each phase has one "department head" responsible
3. **Phase Gates**: Completion criteria must pass before advancing
4. **Handoff Schema**: Required fields: phase, owner, status, files_touched, artifacts, findings, blocking, next_action
5. **Escalation Flow**: subagent → department_head → jerry-orchestrator → rex

### Process Map Template for Jerry
```
PHASE 1: [Name]
  Owner: [Agent Name]
  Atomic Actions:
    1.1: [Action]
    1.2: [Action]
    1.3: [Action]
  Deliverable: [Output artifact]
  Pass Criteria: [Measurable success criteria]
  Gate: [Validator/check]

PHASE 2: [Name]
  ...
```

---

## 4. Behavioral Specifications

### Hormozi's Standard
> "Tell me indescribables so that otherwise how am I going to know... it has to be in black and white language."

The behavioral spec must be:
- **Observable**: You can see/hear/measure it
- **Specific**: No room for interpretation
- **Actionable**: A concrete behavior, not an abstract quality
- **Testable**: You can verify if it was done

### Hormozi's Example: "Be More Charismatic"
| Vague (Bad) | Specific (Good) |
|-------------|-----------------|
| "Be more charismatic" | "Raise your voice in this way" |
| | "Talk faster" |
| | "Raise your head when you're speaking" |
| | "Nod when the other person's talking" |

### Behavioral Spec Template for Jerry
Each atomic action in the process map should have:

```json
{
  "action_id": "1.2",
  "description": "Human-readable description",
  "behavioral_spec": {
    "input": "What triggers this action",
    "steps": ["Step 1", "Step 2", "Step 3"],
    "output": "What is produced",
    "quality_criteria": ["Criterion 1", "Criterion 2"],
    "error_handling": "What to do if this fails"
  }
}
```

---

## 5. Workflow Execution Patterns

### Hormozi's Hormones Hotline Example (End-to-End)

This is the most complete example of a workflow execution pattern:

1. **Trigger**: Alex does a hotline call
2. **Step 1**: AI breaks down transcript
3. **Step 2**: Segment by speaker (AB → AC transitions)
4. **Step 3**: Find highest tension moment in each segment
5. **Step 4**: Start clip with highest tension moment
6. **Step 5**: Remove ums and ahs
7. **Step 6**: Extract only essential data points (4 key points)
8. **Step 7**: Collapse the rest
9. **Step 8**: Export final file

Each step is a separate agent/workflow that takes output from the previous step.

### Teddy's Execution Pattern (Implemented Hormozi)

The Teddy template implements Hormozi's methodology with these execution patterns:

1. **Continuous Execution**: "jerry-orchestrator MUST execute ALL phases in sequence without stopping, waiting for parent input, or asking for permission between phases."

2. **Evidence-Based Reporting**: Every report must include: what was done, success/fail counts, evidence (file paths, URLs, screenshots), next lane status.

3. **Spawn Gate Validation**: Before spawning an agent, verify: model=MiniMax, all phases listed, 'do not stop' instruction present, mandatory skills referenced, no forbidden phrases.

4. **Phase Continuity Policy**: Workflow is complete ONLY when live-browser-qa passes. Before that, proceed to next phase immediately.

5. **Retry Contract**: 
   - Subagent → department head: max 2 retries
   - Department head → jerry-orchestrator: max 2 retries  
   - jerry-orchestrator → rex: after 1 failure
   - Every retry must be more specific than previous
   - Every failure must record exact reason

6. **Escalation Flow**: subagent → department_head → jerry-orchestrator → rex → re-scope/switch owner/split/mark blocked

### State Tracking Pattern
```json
{
  "run_id": "teddy-20260315-123456",
  "status": "running",
  "current_phase": "research",
  "owner": "researcher",
  "retry_counts": {"subagent": 0, "department_head": 0},
  "artifacts": [],
  "blocking_reason": "",
  "next_action": "Complete research phase",
  "history": [
    {"timestamp": "...", "event": "run_initialized", "owner": "rex"},
    {"timestamp": "...", "event": "step_started", "phase": "research", "owner": "researcher"},
    {"timestamp": "...", "event": "step_completed", "phase": "research", "owner": "researcher"}
  ]
}
```

---

## 6. Plan Creation Framework

### Hormozi's Framework (Implicit)

Hormozi's plan creation follows this structure:

1. **Define the Outcome**: What is the one thing we want to happen? (e.g., "a click")
2. **Map the Workflow**: What are the big stages from trigger to outcome?
3. **Decompose Each Stage**: What are the atomic actions within each stage?
4. **Assign Agents**: Which agent handles which atomic action?
5. **Define Behavioral Specs**: For each agent, what exactly should they do?
6. **Set Up Feedback Loops**: How do we observe outputs and update training?

### Teddy's Plan Template (Explicit Implementation)

```
## Plan Structure

### 1. Input Collection
- Product name, pricing, images, copy seeds
- Validate required inputs present

### 2. Phase Breakdown
- List all phases in execution order
- Assign owner for each phase
- Define deliverable for each phase
- Set pass criteria for each phase

### 3. Handoff to Orchestrator
- Create run plan document
- Hand to execution orchestrator (jerry-orchestrator)
- Do NOT micromanage after handoff

### 4. Status Reporting
- Receive phase completion reports
- Report high-level status to user
- Intervene only on blocking failures
```

### Plan Document Template for Jerry
```markdown
# Jerry Run Plan

## Product
- Name: [PRODUCT_NAME]
- [Other key parameters]

## Execution Phases
1. [Phase Name] → Owner: [Agent] → Deliverable: [Artifact]
2. [Phase Name] → Owner: [Agent] → Deliverable: [Artifact]
3. ...

## Success Criteria
- [Measurable outcome 1]
- [Measurable outcome 2]

## Escalation Rules
- On phase failure: [specific action]
- On 2+ retries: escalate to [next level]
- On blocking: [user notification]

## Completion Gate
- Workflow complete when: [final phase] passes
```

---

## 7. MiniMax Agent Communication vs. Hormozi's "Train Like a Human"

### Alignment Analysis

The MiniMax Agent Communication Protocol (`minimax-agent-comm`) is essentially **a practical implementation of Hormozi's "train like a human" principle**, adapted for the specific constraints of MiniMax M2.5 models.

| Hormozi Principle | MiniMax Agent Comm Implementation |
|-------------------|-----------------------------------|
| "Train it the way you train a human" | Parent → Child communication requires explicit task description, input files, output format, pass criteria, error handling |
| "Black and white with observable behavior" | Expected output format specified (JSON, markdown, file path, screenshot) |
| "Teaching a toddler" | Concrete examples shown: GOOD format vs. BAD format |
| "Machines don't understand vague language" | Anti-patterns explicitly listed: vague instructions, missing output format, no evidence |
| "Updating the prompt = updating training" | State tracking with progress JSON, phase completion reporting |
| "What would an editor do?" | Process steps explicitly listed with numbered sub-actions |
| "Never forgets" | Every report includes evidence (file paths, URLs, screenshots) for future reference |

### The Five Required Elements (Parent → Child)

The MiniMax protocol requires five elements for every brief, directly mirroring how you'd train a human employee:

1. **Task Description** = "Here's your job"
2. **Input Files** = "Here's what you need to work with"
3. **Output Format** = "Here's what 'done' looks like"
4. **Pass Criteria** = "Here's how I'll know you did a good job"
5. **Error Handling** = "Here's what to do if something goes wrong"

This is exactly how Hormozi describes training a human: break it down to what someone would do, make it observable, and specify what to do when things don't go as planned.

### Key Differences

| Aspect | Hormozi's Framework | MiniMax Agent Comm |
|--------|--------------------|--------------------|
| **Scope** | Business-level workflow decomposition | Single agent task execution |
| **Memory** | Prompt updates, SOPs, debriefs | Progress JSON, completion reports |
| **Granularity** | 120+ atomic actions per business | 1 task per agent spawn |
| **Feedback Loop** | Continuous prompt refinement | Evidence-based reporting |
| **Error Recovery** | Implicit (update training) | Explicit (retry policy, escalation) |

### Where MiniMax Goes Beyond Hormozi

1. **Formalized Escalation**: The escalation flow (subagent → department_head → jerry-orchestrator → rex) is more structured than Hormozi's implicit "update the training."

2. **Schema-Valid Reports**: The `teddy-report-template.json` enforces structured evidence collection, making reports machine-readable and auditable.

3. **Spawn Gate Validation**: The `validate-jerry-orchestrator-brief.sh` script automates the quality check on briefs before execution—something Hormozi describes doing manually.

4. **Phase Continuity Policy**: "Execute ALL phases continuously. Do not stop after any phase." This prevents the common failure mode of agents stopping to ask for permission.

5. **Forbidden Phrase Detection**: Explicitly blocking phrases like "report back when complete" prevents the agent from getting stuck in reporting loops instead of executing.

---

## 8. Specific Recommendations for Jerry Implementation

### 1. Adopt the Process Map First
Before building any agents, map the entire Jerry workflow as Hormozi describes: start with big stages, decompose each into atomic actions, continue until irreducible. This is the foundation everything else depends on.

### 2. Create Behavioral Specs for Every Atomic Action
Each action in the process map needs a black-and-white specification: input, steps, output, quality criteria, error handling. No vague language.

### 3. Implement State Tracking
Use a JSON state file (like `qa/teddy-run-state.json` in Teddy) that tracks:
- Current phase and owner
- Status (running/completed/failed/blocked)
- History of all events
- Retry counts
- Blocking reasons

### 4. Enforce the Five-Element Brief
Every agent spawn must include:
- Task description
- Input files/paths
- Output format
- Pass criteria
- Error handling plan

### 5. Build Evidence-Based Reporting
Every agent must return: what was done, success/fail counts, evidence (file paths, URLs, screenshots), next lane status.

### 6. Implement Escalation Flow
Define the escalation hierarchy (e.g., subagent → lead → orchestrator → human) with explicit retry limits and specificity requirements for each retry.

### 7. Create Continuous Execution Policy
Agents must execute all phases without stopping to ask for permission. The only valid stop conditions: phase fails and requires escalation, user explicitly stops, or workflow completes successfully.

### 8. Document Learning
After each run, create a debrief document: what worked, what failed, what to do differently. This becomes the training material for future runs—the "updated prompt" Hormozi describes.

### 9. Build the Validation Gate
Create a validation script that checks every brief before execution. This automates the quality check and prevents common failure modes (missing phases, forbidden phrases, wrong model).

### 10. Start with Unscalable Work First
> "Learn by doing unscalable work first to understand systems before automating" (Lesson 142)

Before automating, do the work manually. Understand the workflow intimately. Then encode that knowledge into the system. Don't copy generic playbooks—encode lived experience.

---

## 9. Hormozi Quotes Bank

### On Workflow Thinking
- "Every single business if you really think about it can be connected at the most intricate level of like this action to this action to this action to this action all the way through."
- "It might be 120 actions that go from inbound lead to dirt."
- "Most people won't do this, which is why they will lose."

### On Training
- "You have to train it the way you train a human."
- "As though you were teaching a toddler, you have to work the same way with the machine, but the machine never forgets."
- "Continuing to update that prompt which is literally just like updating the training for a human being."

### On Behavioral Specification
- "It's all about being black and white with observable behavior."
- "Machines do not understand like vague language. Also, neither do humans."
- "Tell me indescribables so that otherwise how am I going to know."

### On Process Mapping
- "One word turns into six actions and it's just continuing down until there's you can't reduce it anymore and then that's what you automate."
- "Start with the big ideas first."
- "Can you actually draw your entire business in one linear workflow?"

---

## 10. Integration with Existing Teddy Patterns

The Teddy template already implements most of Hormozi's methodology:

| Hormozi Concept | Teddy Implementation |
|-----------------|---------------------|
| Process map | `teddy-orchestration-contract.json` (9 phases) |
| Behavioral specs | `teddy-subagent-packet-template.md` (reasoning protocol) |
| Workflow execution | `jerry-orchestrator` as orchestrator with phase gates |
| Training like a human | `minimax-agent-comm` skill (5-element briefs) |
| Memory/state | `qa/teddy-run-state.json` (history, status, owner) |
| Plan creation | Rex's responsibility in orchestration contract |
| Evidence-based reporting | `teddy-report-template.json` (structured evidence) |
| Escalation flow | `teddy-manifest.json` (subagent → dept head → jerry-orchestrator → rex) |
| Continuous execution | Phase continuity policy (all phases mandatory) |
| Validation gates | `validate-jerry-orchestrator-brief.sh` (spawn gate checks) |

For Jerry, the recommendation is to **adapt the Teddy patterns** but potentially with different phases, owners, and success criteria appropriate to Jerry's domain. The underlying methodology is sound and aligned with Hormozi's framework.

---

*Analysis complete. This document serves as the foundational methodology reference for Jerry template implementation.*
