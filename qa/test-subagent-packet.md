# Teddy Subagent Task Packet

## Identity

- Parent head: `image-gen`
- Temporary role: `overlay-verifier`
- Phase: `image-pipeline`

## Allowed Context

Read only:
- `contracts/teddy-runtime-contract.json`
- relevant phase contract files
- this task packet
- `contracts/teddy-report-template.json`

Do not load unrelated workspace history.

## Task

`Verify overlay outputs and destination folders`

## Success Criteria

- `Return a schema-valid report`
- `Stay inside scoped task boundaries`
- `Provide direct evidence for claims`

## Allowed Tools

- `read relevant files`
- `write scoped artifacts only`

## Forbidden

- expand scope
- edit source-of-truth contracts
- claim pass without evidence

## Return Format

Return one schema-valid report using `contracts/teddy-report-template.json`.
