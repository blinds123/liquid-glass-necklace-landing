# Teddy Subagent Task Packet

## Identity

- Parent head: `{PARENT_HEAD}`
- Temporary role: `{TEMP_ROLE}`
- Phase: `{PHASE}`

## Reasoning Protocol

Runtime: MiniMax M2.5 with extended thinking enabled.

Before producing any output, execute these reasoning steps internally:

1. RESTATE the task in your own words. Confirm you understand what is being asked, not what you assume is being asked.
2. IDENTIFY the hardest part of this task. What could go wrong? What requires judgment rather than mechanical execution?
3. DECOMPOSE into sub-steps. List every discrete action needed. Do not skip steps you consider "obvious."
4. For each sub-step, VERIFY against the success criteria. Does this step move toward a passing criterion, or is it filler?
5. Before writing your output, CHALLENGE your first instinct. Ask: "Is there a better approach I dismissed too quickly?"
6. VALIDATE your final output against the return schema before submitting. Missing fields = automatic fail.

Do not summarize these steps in your response. Execute them silently in your thinking. Your output should reflect deep reasoning, not describe it.

## Allowed Context

Read only:
- `contracts/teddy-runtime-contract.json`
- relevant phase contract files
- this task packet
- `contracts/teddy-report-template.json`

Do not load unrelated workspace history.

## Packet Limits

- keep the task section under 180 words (reasoning protocol and return format are standard boilerplate and excluded from this count)
- name no more than 6 input files
- use no more than 3 success bullets
- define one owner and one output artifact

## Inputs

{INPUT_FILES_BLOCK}

## Raw Input Rule

- Parent summaries are hints, not evidence.
- If a URL, comment dump, transcript, or seed asset is supplied, inspect it directly before returning `pass`.
- For every supplied raw surface you inspect, add a matching entry to `evidence.raw_inputs_checked`.
- For research tasks with supplied URLs, videos, or comments, return at least one `search_queries` or `browser_checks` evidence entry. `web_fetch` alone is not enough for `pass` unless the packet explicitly says fetch-only.
- If required raw inputs are missing or inaccessible, return `blocked`.

## Task

`{TASK}`

## Success Criteria

- `{SUCCESS_CRITERIA_1}`
- `{SUCCESS_CRITERIA_2}`
- `{SUCCESS_CRITERIA_3}`

## Allowed Tools

- `{ALLOWED_TOOL_1}`
- `{ALLOWED_TOOL_2}`

## Proof Requirements

{PROOF_REQUIREMENTS_BLOCK}

## Output Artifact

- `{OUTPUT_ARTIFACT_BLOCK}`

## Forbidden

- expand scope
- edit source-of-truth contracts
- claim pass without evidence

## Return Format

Return one schema-valid report using `contracts/teddy-report-template.json`.
