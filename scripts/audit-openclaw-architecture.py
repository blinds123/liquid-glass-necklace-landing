#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path


ROOT = Path("/Users/nelsonchan/Desktop/teddy-template")
OPENCLAW_ROOT = Path("/Users/nelsonchan/.openclaw")
CONFIG_PATH = OPENCLAW_ROOT / "openclaw.json"
RUNTIME_CONTRACT_PATH = ROOT / "contracts" / "openclaw-f1-runtime.json"
RUNS_PATH = OPENCLAW_ROOT / "subagents" / "runs.json"

BOOTSTRAP_FILES = [
    "BOOTSTRAP.md",
    "HEARTBEAT.md",
    "TOOLS.md",
    "USER.md",
]


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def get_primary(selection) -> str | None:
    if selection is None:
        return None
    if isinstance(selection, str):
        value = selection.strip()
        return value or None
    if isinstance(selection, dict):
        for key in ("primary", "model", "id", "value"):
            value = selection.get(key)
            if isinstance(value, str) and value.strip():
                return value.strip()
    return None


def get_fallbacks(selection) -> list[str]:
    if not isinstance(selection, dict):
        return []
    fallbacks = selection.get("fallbacks")
    if not isinstance(fallbacks, list):
        return []
    return [item.strip() for item in fallbacks if isinstance(item, str) and item.strip()]


def get_active_agent_dirs() -> dict:
    active = []
    archived = []
    agents_root = OPENCLAW_ROOT / "agents"
    for agent_dir in sorted(agents_root.iterdir()):
        if not agent_dir.is_dir():
            continue
        if agent_dir.name.startswith("_"):
            archived.append(agent_dir.name)
            continue
        if (agent_dir / "agent" / "models.json").exists():
            active.append(agent_dir.name)
    return {"active": active, "archived": archived}


def load_recent_runs(limit: int) -> list[dict]:
    if not RUNS_PATH.exists():
        return []
    runs = load_json(RUNS_PATH).get("runs", {})
    ordered = sorted(
        runs.values(),
        key=lambda item: item.get("createdAt", 0),
        reverse=True,
    )
    return ordered[:limit]


def derive_owner(run: dict) -> str | None:
    task = run.get("task")
    if isinstance(task, str):
        for line in task.splitlines():
            if line.startswith("## OWNER:"):
                owner = line.split(":", 1)[1].strip().lower()
                if owner:
                    return owner
    label = run.get("label")
    if isinstance(label, str):
        owner = label.split("-", 1)[0].strip().lower()
        if owner:
            return owner
    return None


def build_markdown(report: dict) -> str:
    lines = [
        "# OpenClaw Architecture Audit",
        "",
        f"- Generated: {report['generatedAt']}",
        f"- Config: `{report['configPath']}`",
        f"- Status: **{report['status'].upper()}**",
        "",
        "## Runtime",
        "",
        f"- Default agent: `{report['runtime']['defaultAgent']}`",
        f"- Default model: `{report['runtime']['defaultModel']}`",
        f"- Image model: `{report['runtime']['imageModel']}`",
        f"- Subagent model: `{report['runtime']['subagentModel']}`",
        "",
        "## Managed Issues",
        "",
    ]

    issues = report["issues"]
    if not any(issues.values()):
        lines.append("- None")
    else:
        for key, values in issues.items():
            if not values:
                continue
            lines.append(f"- `{key}`: {len(values)}")
            for value in values[:8]:
                lines.append(f"  - {value}")

    warnings = report["warnings"]
    lines.extend(
        [
            "",
            "## Warnings",
            "",
        ]
    )
    if not any(warnings.values()):
        lines.append("- None")
    else:
        for key, values in warnings.items():
            if not values:
                continue
            lines.append(f"- `{key}`: {len(values)}")
            for value in values[:8]:
                lines.append(f"  - {value}")

    lines.extend(
        [
            "",
            "## Inventory",
            "",
            f"- Managed agents: {len(report['managedAgents'])}",
            f"- Registered agents: {len(report['registeredAgents'])}",
            f"- Active agent directories: {len(report['agentDirectories']['active'])}",
            f"- Unmanaged active directories: {len(report['agentDirectories']['unmanagedActive'])}",
            "",
            "## Recent Runs",
            "",
            f"- Sample size: {report['recentRuns']['sampleSize']}",
            f"- Models: `{', '.join(f'{k}={v}' for k, v in report['recentRuns']['models'].items()) or '-'}`",
        ]
    )
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--json-out",
        default=str(ROOT / "qa" / "openclaw-architecture-audit.json"),
        help="Path for JSON report output.",
    )
    parser.add_argument(
        "--md-out",
        default=str(ROOT / "qa" / "openclaw-architecture-audit.md"),
        help="Path for markdown report output.",
    )
    parser.add_argument(
        "--recent-runs",
        type=int,
        default=50,
        help="How many recent subagent runs to sample.",
    )
    args = parser.parse_args()

    config = load_json(CONFIG_PATH)
    contract = load_json(RUNTIME_CONTRACT_PATH)

    managed_entries = contract["managed_agents"]
    managed_by_id = {entry["id"]: entry for entry in managed_entries}
    managed_ids = set(managed_by_id)

    config_agents = config.get("agents", {})
    defaults = config_agents.get("defaults", {})
    registered = config_agents.get("list", [])
    registered_by_id = {
        entry["id"]: entry for entry in registered
        if isinstance(entry, dict) and isinstance(entry.get("id"), str)
    }

    directories = get_active_agent_dirs()

    issues = {
        "missing_managed_registrations": [],
        "missing_agent_directories": [],
        "missing_workspace_bootstraps": [],
        "agent_model_mismatches": [],
        "agent_subagent_model_mismatches": [],
        "default_agent_mismatch": [],
        "default_model_mismatch": [],
        "image_model_mismatch": [],
    }
    warnings = {
        "unmanaged_active_directories": [],
        "historical_managed_runs_non_minimax": [],
    }

    expected_default_agent = next(
        (entry["id"] for entry in managed_entries if entry.get("default")),
        None,
    )
    actual_default_agent = next(
        (
            entry["id"] for entry in registered
            if isinstance(entry, dict) and entry.get("default") is True
        ),
        None,
    )
    if actual_default_agent != expected_default_agent:
        issues["default_agent_mismatch"].append(
            f"expected {expected_default_agent}, found {actual_default_agent}"
        )

    expected_default_model = get_primary(contract["global_defaults"]["model"])
    actual_default_model = get_primary(defaults.get("model"))
    if actual_default_model != expected_default_model:
        issues["default_model_mismatch"].append(
            f"expected {expected_default_model}, found {actual_default_model}"
        )

    expected_image_model = get_primary(contract["global_defaults"]["image_model"])
    actual_image_model = get_primary(defaults.get("imageModel"))
    if actual_image_model != expected_image_model:
        issues["image_model_mismatch"].append(
            f"expected {expected_image_model}, found {actual_image_model}"
        )

    for agent_id, expected in managed_by_id.items():
        registered_entry = registered_by_id.get(agent_id)
        if registered_entry is None:
            issues["missing_managed_registrations"].append(agent_id)
            continue

        agent_dir = Path(expected["agentDir"])
        if not agent_dir.exists():
            issues["missing_agent_directories"].append(str(agent_dir))

        workspace_dir = Path(expected["workspace"])
        missing_bootstraps = [
            name for name in BOOTSTRAP_FILES
            if not (workspace_dir / name).exists()
        ]
        if missing_bootstraps:
            issues["missing_workspace_bootstraps"].append(
                f"{agent_id}: {', '.join(missing_bootstraps)}"
            )

        expected_primary = get_primary(expected.get("model"))
        actual_primary = get_primary(registered_entry.get("model"))
        if actual_primary != expected_primary:
            issues["agent_model_mismatches"].append(
                f"{agent_id}: expected {expected_primary}, found {actual_primary}"
            )

        expected_subagent_primary = get_primary(expected.get("subagents", {}).get("model"))
        actual_subagent_primary = get_primary(registered_entry.get("subagents", {}).get("model"))
        if actual_subagent_primary != expected_subagent_primary:
            issues["agent_subagent_model_mismatches"].append(
                f"{agent_id}: expected {expected_subagent_primary}, found {actual_subagent_primary}"
            )

    unmanaged_active = [name for name in directories["active"] if name not in managed_ids]
    warnings["unmanaged_active_directories"].extend(unmanaged_active)

    recent_runs = load_recent_runs(args.recent_runs)
    model_counter = Counter()
    owner_counter = Counter()
    sampled_runs = []
    for run in recent_runs:
        model = run.get("model") or "unknown"
        model_counter[model] += 1
        owner = derive_owner(run) or "unknown"
        owner_counter[owner] += 1
        if owner in managed_ids:
            if model != "minimax/MiniMax-M2.5":
                warnings["historical_managed_runs_non_minimax"].append(
                    f"{owner}: {model} ({run.get('label')})"
                )
            sampled_runs.append(
                {
                    "owner": owner,
                    "model": model,
                    "label": run.get("label"),
                    "createdAt": run.get("createdAt"),
                }
            )

    status = "pass"
    if any(values for values in issues.values()):
        status = "fail"
    elif any(values for values in warnings.values()):
        status = "warn"

    report = {
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "configPath": str(CONFIG_PATH),
        "status": status,
        "runtime": {
            "defaultAgent": actual_default_agent,
            "defaultModel": actual_default_model,
            "imageModel": actual_image_model,
            "subagentModel": get_primary(defaults.get("subagents", {}).get("model")),
        },
        "managedAgents": sorted(managed_ids),
        "registeredAgents": sorted(registered_by_id),
        "agentDirectories": {
            "active": directories["active"],
            "archived": directories["archived"],
            "unmanagedActive": unmanaged_active,
        },
        "issues": issues,
        "warnings": warnings,
        "recentRuns": {
            "sampleSize": len(recent_runs),
            "models": dict(sorted(model_counter.items())),
            "owners": dict(sorted(owner_counter.items())),
            "managedSample": sampled_runs[:20],
        },
    }

    json_out = Path(args.json_out)
    md_out = Path(args.md_out)
    json_out.parent.mkdir(parents=True, exist_ok=True)
    md_out.parent.mkdir(parents=True, exist_ok=True)
    json_out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    md_out.write_text(build_markdown(report), encoding="utf-8")

    print(f"{status.upper()}: {json_out}")
    print(f"Markdown: {md_out}")
    return 0 if status in {"pass", "warn"} else 1


if __name__ == "__main__":
    raise SystemExit(main())
