#!/usr/bin/env python3
import argparse
import json
from datetime import datetime, timezone
from pathlib import Path


WORKSPACE_ROOT = Path("/Users/nelsonchan/.openclaw/workspace")
SCOPES = {
    "rex": ["jerry-orchestrator", "researcher", "deployer", "copywriter", "image-gen", "council", "builder", "qa-agent"],
    "jerry-orchestrator": ["researcher", "deployer", "copywriter", "image-gen", "council", "builder", "qa-agent"],
}


def iso_age_minutes(path: Path) -> int:
    modified = datetime.fromtimestamp(path.stat().st_mtime, tz=timezone.utc)
    return int((datetime.now(timezone.utc) - modified).total_seconds() // 60)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--scope", choices=sorted(SCOPES.keys()), required=True)
    parser.add_argument("--stale-minutes", type=int, default=45)
    args = parser.parse_args()

    findings = []
    for agent in SCOPES[args.scope]:
        workspace = WORKSPACE_ROOT / agent
        stuck = workspace / "STUCK.md"
        current_task = workspace / "current-task.md"

        if stuck.exists():
            findings.append(
                {
                    "agent": agent,
                    "status": "stuck",
                    "age_minutes": iso_age_minutes(stuck),
                    "path": str(stuck),
                }
            )

        if current_task.exists():
            age_minutes = iso_age_minutes(current_task)
            if age_minutes >= args.stale_minutes:
                findings.append(
                    {
                        "agent": agent,
                        "status": "stale-current-task",
                        "age_minutes": age_minutes,
                        "path": str(current_task),
                    }
                )

    print(json.dumps({"scope": args.scope, "findings": findings}, indent=2))
    return 1 if findings else 0


if __name__ == "__main__":
    raise SystemExit(main())
