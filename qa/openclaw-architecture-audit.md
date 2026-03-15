# OpenClaw Architecture Audit

- Generated: 2026-03-13T04:49:49.351602+00:00
- Config: `/Users/nelsonchan/.openclaw/openclaw.json`
- Status: **WARN**

## Runtime

- Default agent: `rex`
- Default model: `minimax/MiniMax-M2.5`
- Image model: `minimax/MiniMax-VL-01`
- Subagent model: `minimax/MiniMax-M2.5`

## Managed Issues

- None

## Warnings

- `unmanaged_active_directories`: 37
  - apex
  - arc
  - blaze
  - build-chief
  - cipher
  - codex
  - delta
  - dex
- `historical_managed_runs_non_minimax`: 8
  - council: anthropic/claude-opus-4-6 (council-static-qa-toilet-paper-bag)
  - copywriter: anthropic/claude-opus-4-6 (copywriter-build-toilet-paper-bag)
  - copywriter: anthropic/claude-opus-4-6 (copywriter-template-prep-retry1)
  - image-gen: anthropic/claude-opus-4-6 (image-gen-image-pipeline-toilet-paper-bag)
  - copywriter: anthropic/claude-opus-4-6 (copywriter-template-prep-toilet-paper-bag)
  - deployer: anthropic/claude-opus-4-6 (deployer-copy-retry1)
  - deployer: anthropic/claude-opus-4-6 (deployer-copy-toilet-paper-bag)
  - researcher: anthropic/claude-opus-4-6 (researcher-research-toilet-paper-bag)

## Inventory

- Managed agents: 10
- Registered agents: 10
- Active agent directories: 47
- Unmanaged active directories: 37

## Recent Runs

- Sample size: 19
- Models: `anthropic/claude-opus-4-6=8, minimax/MiniMax-M2.5=11`
