#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path


ROOT = Path("/Users/nelsonchan/Desktop/teddy-template")
VALIDATE_REPORT = ROOT / "scripts" / "validate-agent-report.sh"

def load_sessions(agent: str) -> dict:
    path = Path(f"/Users/nelsonchan/.openclaw/agents/{agent}/sessions/sessions.json")
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    return data if isinstance(data, dict) else {}


def run_cmd(args: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        args,
        text=True,
        capture_output=True,
        check=False,
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--agent", default="researcher")
    parser.add_argument(
        "--session-id",
        default=f"architecture-smoke-{int(time.time())}",
        help="Explicit OpenClaw session id for the smoke turn.",
    )
    parser.add_argument(
        "--json-out",
        default=str(ROOT / "qa" / "openclaw-minimax-routing-smoke.json"),
        help="Path for the parsed Teddy report.",
    )
    args = parser.parse_args()

    message = (
        "Architecture smoke test only. Do not touch project files. "
        "Ignore any earlier smoke tests in this session. This is a fresh run and you must not reuse or restate an older report. "
        "Research these two raw URLs directly: https://www.iana.org/domains/reserved and https://example.com. "
        "Because this spans multiple external surfaces, spawn exactly two focused helpers. "
        f"Return one JSON report matching contracts/teddy-report-template.json with phase research and owner {args.agent}. "
        "For a pass, evidence.search_queries or evidence.browser_checks must contain at least one entry, evidence.raw_inputs_checked must name the inspected URLs, and evidence.subagent_reports must contain two completed helpers. "
        "A parent summary or web_fetch-only evidence is not enough. If you cannot meet that, return blocked."
    )
    result = run_cmd(
        [
            "openclaw",
            "agent",
            "--agent",
            args.agent,
            "--session-id",
            args.session_id,
            "--message",
            message,
            "--thinking",
            "high",
            "--timeout",
            "300",
            "--json",
        ]
    )
    if result.returncode != 0:
        sys.stderr.write(result.stderr or result.stdout)
        return result.returncode

    outer = json.loads(result.stdout)
    payloads = outer.get("result", {}).get("payloads", [])
    if not payloads or not isinstance(payloads[0], dict) or "text" not in payloads[0]:
        raise SystemExit("Smoke test did not return a JSON payload.")

    report = json.loads(payloads[0]["text"])
    if report.get("status") != "pass":
        raise SystemExit(f"Smoke test report did not pass: {report.get('status')}")
    json_out = Path(args.json_out)
    json_out.parent.mkdir(parents=True, exist_ok=True)
    json_out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    validate = run_cmd(["bash", str(VALIDATE_REPORT), str(json_out)])
    if validate.returncode != 0:
        sys.stderr.write(validate.stdout)
        sys.stderr.write(validate.stderr)
        return validate.returncode

    subagent_reports = report.get("evidence", {}).get("subagent_reports", [])
    if len(subagent_reports) < 2:
        raise SystemExit("Expected at least 2 subagent reports in smoke test evidence.")

    sessions = load_sessions(args.agent)
    verified_sessions = []
    for item in subagent_reports:
        if not isinstance(item, dict):
            continue
        session_key = item.get("session")
        session_meta = sessions.get(session_key)
        if not isinstance(session_meta, dict):
            continue
        if session_meta.get("model") == "MiniMax-M2.5":
            verified_sessions.append(session_key)

    if len(verified_sessions) < 2:
        raise SystemExit(
            f"Expected at least 2 MiniMax subagent sessions from report evidence, found {len(verified_sessions)}."
        )

    summary = {
        "status": "pass",
        "agent": args.agent,
        "sessionId": args.session_id,
        "reportPath": str(json_out),
        "subagentSessions": verified_sessions,
        "minimaxSubagentCount": len(verified_sessions),
    }
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
