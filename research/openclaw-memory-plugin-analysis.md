# OpenClaw Memory Plugin — Configuration & Implementation Analysis

**Date:** 2026-03-15
**Source:** OpenClaw official docs (docs.openclaw.ai) + current config audit
**Note:** YouTube video w1Q93tz83DY was about AI implementation for Main Street businesses — not relevant to OpenClaw memory. Analysis sourced from official documentation instead.

---

## Part 1: What Is the OpenClaw Memory Plugin?

OpenClaw's memory system provides **persistent, agent-scoped context** that survives session compaction and restarts. It is not a single "memory plugin" but a **two-tier system**:

### Layer 1: Memory Files (Markdown, source of truth)
Memory lives as plain Markdown files inside each agent's workspace:

- **`MEMORY.md`** — Curated long-term memory. Manually maintained. Only loaded in main/private sessions (never in groups). If both `MEMORY.md` and `memory.md` exist, only `MEMORY.md` is used.
- **`memory/YYYY-MM-DD.md`** — Daily append-only logs. Today's and yesterday's files are read at session start.

These files are the **source of truth**. The model only "remembers" what's written to disk.

### Layer 2: Memory Plugins (search/recall engine)
Two bundled plugins provide different recall capabilities:

| Plugin | Slot ID | Behavior |
|--------|---------|----------|
| **memory-core** (default) | `memory-core` | Vector semantic search over MEMORY.md + memory/*.md. Watches files for changes (debounced). |
| **memory-lancedb** | `memory-lancedb` | Long-term memory with auto-recall and auto-capture. Persistent vector DB via LanceDB. |

The active plugin is selected via `plugins.slots.memory` in openclaw.json. Default is `memory-core`.

### Agent-Facing Tools
- **`memory_search`** — Semantic recall over indexed snippets. Supports query, agent scoping, max-results, min-score filters.
- **`memory_get`** — Targeted read of a specific Markdown file/line range. Degrades gracefully when file doesn't exist (returns empty text, no ENOENT).

---

## Part 2: Configuration Settings That Matter

### A. Memory Plugin Slot
```json
{
  "plugins": {
    "slots": {
      "memory": "memory-core"  // or "memory-lancedb" or "none"
    }
  }
}
```
- `"memory-core"` — Default. Semantic vector search over markdown files.
- `"memory-lancedb"` — Upgraded. Auto-recall/capture, persistent vector store.
- `"none"` — Disable all memory plugins.

### B. Memory Search Config (under `agents.defaults.memorySearch`)
```json
{
  "agents": {
    "defaults": {
      "memorySearch": {
        "provider": "openai",           // or "local" for on-device embeddings
        "local": {
          "modelPath": "/path/to/model" // required if provider=local
        },
        "extraPaths": []                // additional search paths
      }
    }
  }
}
```
- **Provider auto-selection:** If `provider` not set, OpenClaw tries: (1) `local` if `local.modelPath` exists, (2) `openai` if API key available, (3) falls back.
- **`extraPaths`** — Additional directories to index for memory search.
- **`memory status --deep`** — Probes vector + embedding availability.

### C. Memory Flush (Pre-Compaction)
```json
{
  "agents": {
    "defaults": {
      "compaction": {
        "reserveTokensFloor": 30000,
        "memoryFlush": {
          "enabled": true,
          "softThresholdTokens": 4000,
          "systemPrompt": "Session nearing compaction. Store durable memories now.",
          "prompt": "Write any lasting notes to memory/YYYY-MM-DD.md; reply with NO_REPLY if nothing to store."
        }
      }
    }
  }
}
```
- Triggered when session crosses `contextWindow - reserveTokensFloor - softThresholdTokens`.
- Creates a silent agentic turn to write memories before compaction.
- One flush per compaction cycle.
- Skipped if workspace is read-only.

### D. CLI Commands
```bash
openclaw memory status              # Check memory plugin health
openclaw memory status --deep       # Probe vector + embedding availability
openclaw memory index --force       # Force full reindex
openclaw memory search "query"      # Semantic search
openclaw memory search --agent rex  # Scope to specific agent
```

---

## Part 3: Current Config Audit

**File:** `/Users/nelsonchan/.openclaw/openclaw.json`

### What's Already Configured ✅
| Setting | Status | Value |
|---------|--------|-------|
| `plugins.slots.contextEngine` | ✅ Active | `"lossless-claw"` (LCM) |
| `compaction.memoryFlush.enabled` | ✅ Active | `true` |
| `compaction.memoryFlush.softThresholdTokens` | ✅ Set | `4000` |
| `compaction.reserveTokensFloor` | ✅ Set | `30000` |
| `compaction.mode` | ✅ Set | `"safeguard"` |
| Workspace MEMORY.md | ✅ Exists | `~/.openclaw/workspace/rex/MEMORY.md` |
| Workspace memory/ dir | ✅ Active | 10 daily log files (Mar 6-14) |

### What's Missing or Default ⚠️
| Setting | Status | Recommendation |
|---------|--------|----------------|
| `plugins.slots.memory` | ❌ Not set (defaults to `memory-core`) | Explicit set to `"memory-lancedb"` for auto-recall |
| `agents.defaults.memorySearch` | ❌ Not configured | Set provider, optionally `local.modelPath` |
| `plugins.slots.memory = "memory-lancedb"` | ❌ Not installed | Install and enable for enhanced recall |
| Per-agent memorySearch overrides | ❌ None | Consider if different agents need different embedding models |
| `memorySearch.extraPaths` | ❌ Not set | Add if cross-workspace search needed |

---

## Part 4: Implementation Plan

### Phase 1: Explicit Memory Plugin Selection (Immediate)
1. Add `"memory": "memory-core"` to `plugins.slots` in openclaw.json (currently implicit default — make explicit).
2. Run `openclaw memory status --deep` to verify vector search + embeddings are working.
3. Run `openclaw memory index --force` to build initial index over all existing memory files.

### Phase 2: Upgrade to memory-lancedb (Recommended)
1. Verify `memory-lancedb` is bundled: `openclaw plugins list`.
2. Change `plugins.slots.memory` from `"memory-core"` to `"memory-lancedb"`.
3. Restart gateway: `openclaw gateway restart`.
4. Run `openclaw memory index --force` to migrate index to LanceDB format.
5. Test auto-recall by asking agent about past decisions stored in MEMORY.md.

### Phase 3: Configure Embedding Provider
1. **Option A (Remote):** Set `agents.defaults.memorySearch.provider = "openai"`. Requires valid OpenAI API key in auth config.
2. **Option B (Local):** Download a sentence-transformer model, set `agents.defaults.memorySearch.local.modelPath` to its location, set `provider = "local"`.
3. Verify with `openclaw memory status --deep --verbose`.

### Phase 4: Cross-Agent Memory (Optional)
1. If multiple agents need shared memory, configure `memorySearch.extraPaths` pointing to shared workspace directories.
2. Ensure MEMORY.md convention is documented in each agent's AGENTS.md.

---

## Part 5: Action Items

| # | Action | Owner | Priority | Dependencies |
|---|--------|-------|----------|-------------|
| 1 | Run `openclaw memory status --deep` to diagnose current state | Nelson | 🔴 Critical | None |
| 2 | Add explicit `plugins.slots.memory: "memory-core"` to openclaw.json | Nelson | 🔴 Critical | #1 |
| 3 | Run `openclaw memory index --force` to build vector index | Nelson | 🟡 High | #2 |
| 4 | Test memory_search tool via agent session | Nelson | 🟡 High | #3 |
| 5 | Evaluate memory-lancedb for auto-recall upgrade | Nelson | 🟢 Medium | #3 |
| 6 | Configure embedding provider (local vs remote) | Nelson | 🟢 Medium | #4 |
| 7 | Document memory conventions in AGENTS.md for all agents | Nelson | 🟢 Medium | #4 |
| 8 | Set up memoryFlush monitoring (verify daily logs are being written) | Nelson | 🟢 Low | #4 |

### Recommended Order
1. **Now:** Run memory status check → add explicit config → force reindex
2. **Today:** Test memory_search works in practice
3. **This week:** Evaluate and potentially upgrade to memory-lancedb
4. **Ongoing:** Monitor that daily memory logs are being written during sessions

---

*Analysis complete. ~1,500 words. Config values sourced from openclaw.json v2026.3.13. Documentation sourced from docs.openclaw.ai.*
