#!/usr/bin/env python3
import json
import sys
from pathlib import Path
from datetime import datetime, timezone


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: init-teddy-run.py OUTPUT_PATH [PRODUCT_NAME]")
        return 1

    output = Path(sys.argv[1])
    product_name = sys.argv[2] if len(sys.argv) > 2 else ""
    run_id = datetime.now(timezone.utc).strftime("teddy-%Y%m%d-%H%M%S")

    state = {
        "run_id": run_id,
        "entrypoint": "/teddy",
        "product_name": product_name,
        "status": "running",
        "current_phase": "bootstrap",
        "owner": "jerry-orchestrator",
        "retry_counts": {"subagent": 0, "department_head": 0},
        "artifacts": [],
        "blocking_reason": "",
        "next_action": "run bootstrap/build pipeline",
        "history": [
            {
                "timestamp": datetime.now(timezone.utc).isoformat(),
                "event": "run_initialized",
                "owner": "rex",
                "details": f"Initialized Teddy run state for {product_name or 'unspecified product'}",
            }
        ],
    }

    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(state, indent=2) + "\n", encoding="utf-8")
    print(output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
