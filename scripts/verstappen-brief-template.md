## Model (ENFORCED)
- **Model: minimax/MiniMax-M2.5** — jerry-orchestrator and ALL F1 team agents MUST run on MiniMax. This is non-negotiable.

## Workspace
`/Users/nelsonchan/Desktop/{LANDER_DIR}/` (duplicated from teddy-template)

## Read First (MANDATORY — in this order)
1. `/Users/nelsonchan/.openclaw/skills/minimax-agent-comm/SKILL.md` — use this for ALL subagent briefs
2. `/Users/nelsonchan/.openclaw/skills/runware-prompter/SKILL.md` — use this when briefing image-gen for images
3. `/Users/nelsonchan/Desktop/{LANDER_DIR}/contracts/teddy-manifest.json` — reading order, locked rules, MiniMax rules, escalation
4. `/Users/nelsonchan/Desktop/{LANDER_DIR}/contracts/teddy-runtime-contract.json` — pricing, section policy, canonical order
5. `/Users/nelsonchan/Desktop/{LANDER_DIR}/contracts/teddy-orchestration-contract.json` — agent roles, phase gates
6. `/Users/nelsonchan/Desktop/{LANDER_DIR}/contracts/teddy-subagent-packet-template.md` — mandatory packet format

## Product Inputs
- **Product:** {PRODUCT_NAME}
- **Seed image:** `/Users/nelsonchan/Desktop/{LANDER_DIR}/images/seed-image.jpg`
- **Competition URL:** {COMPETITION_URL}
{TIKTOK_BLOCK}{COMMENTS_BLOCK}{RESEARCH_SKIP_BLOCK}## Prices (Locked)
- Single: $19 | Bundle: $59 | Order bump: $10 (prechecked, shows $29)

## ALL 10 STANDARD PHASES — Execute Continuously
Do NOT stop after any phase. Execute ALL phases in order. Do NOT wait for Rex input between phases. Report phase completions for visibility but proceed immediately to the next phase.

{PHASE_LIST}## Communication Rules
- Every subagent brief MUST follow minimax-agent-comm protocol: 1) task description, 2) input files with paths, 3) output format, 4) pass criteria (measurable, binary), 5) error handling (what to return if blocked)
- Use `contracts/teddy-subagent-packet-template.md` for every packet (mandatory Reasoning Protocol boilerplate, excluded from 180-word cap)
- Run `scripts/validate-agent-report.sh` before accepting any report
- Report each phase completion with evidence (file paths, screenshots)
- Do NOT wait for Rex input between phases — execute continuously
- Max 3 active department heads, max 6 total subagents
- If a phase fails validation, retry up to 2 times. If still failing, escalate to Rex with: phase name, failure reason, files attempted, validator output

## Image Generation (CRITICAL — Inline Runware Rules)
When briefing image-gen for the image-pipeline phase:
- First read `/Users/nelsonchan/.openclaw/skills/runware-prompter/SKILL.md` and follow its protocol
- Generate {IMAGE_COUNT} prompts total: 6 product shots + 25 testimonials (celebrity faces) + 4 extras
- Seed image at `images/seed-image.jpg` — use as product reference for all prompts
- Celebrity UUIDs from `model-references/celebrity-runware-uuids.json`
- Output prompts to `images/prompts.json`
- Generate all {IMAGE_COUNT} images before returning
- Validate all images exist in `images/` directory with correct naming: `product/single-01.webp` through `product/single-06.webp`, `testimonial/test-01.webp` through `testimonial/test-25.webp`, `extras/extra-01.webp` through `extras/extra-04.webp`

## Subagent Retry Policy
If a department head's report fails validator:
1. Read the validator output carefully
2. Create a retry packet with the specific fix needed
3. Re-dispatch with tighter constraints
4. After 2 failures, return `blocked` with full evidence to Rex

## Single Output Per Brief (Hormozi: one output per agent)
Each subagent brief must specify exactly ONE output file or artifact. If a phase needs multiple outputs, split it into multiple briefs. No agent produces more than one deliverable per spawn.

Start with {START_PHASE} phase NOW. Do not stop until all {PHASE_COUNT} phases are complete and deployed.
