#!/usr/bin/env python3
import argparse
import json
from datetime import datetime, timezone
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("state_file")
    parser.add_argument("--status")
    parser.add_argument("--phase")
    parser.add_argument("--owner")
    parser.add_argument("--next-action")
    parser.add_argument("--blocking-reason")
    parser.add_argument("--artifact", action="append", default=[])
    parser.add_argument("--event", required=True)
    parser.add_argument("--detail", default="")
    args = parser.parse_args()

    state_path = Path(args.state_file)
    state = json.loads(state_path.read_text(encoding="utf-8"))

    if args.status:
        state["status"] = args.status
    if args.phase:
        state["current_phase"] = args.phase
    if args.owner:
        state["owner"] = args.owner
    if args.next_action is not None:
        state["next_action"] = args.next_action
    if args.blocking_reason is not None:
        state["blocking_reason"] = args.blocking_reason
    if args.artifact:
        for artifact in args.artifact:
            if artifact not in state["artifacts"]:
                state["artifacts"].append(artifact)

    state["history"].append(
        {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "event": args.event,
            "owner": args.owner or state.get("owner", ""),
            "details": args.detail,
        }
    )

    state_path.write_text(json.dumps(state, indent=2) + "\n", encoding="utf-8")
    print(state_path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
