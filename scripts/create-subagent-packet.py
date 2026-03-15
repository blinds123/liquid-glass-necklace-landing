#!/usr/bin/env python3
import argparse
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("output")
    parser.add_argument("--parent-head", required=True)
    parser.add_argument("--temp-role", required=True)
    parser.add_argument("--phase", required=True)
    parser.add_argument("--task", required=True)
    parser.add_argument("--input-file", action="append", default=[])
    parser.add_argument("--proof-rule", action="append", default=[])
    parser.add_argument("--output-artifact", default="")
    parser.add_argument("--success-1", default="Return a schema-valid report")
    parser.add_argument("--success-2", default="Stay inside scoped task boundaries")
    parser.add_argument("--success-3", default="Provide direct evidence for claims")
    parser.add_argument("--tool-1", default="read relevant files")
    parser.add_argument("--tool-2", default="write scoped artifacts only")
    args = parser.parse_args()

    template_path = Path(__file__).resolve().parent.parent / "contracts" / "teddy-subagent-packet-template.md"
    content = template_path.read_text(encoding="utf-8")
    replacements = {
        "{PARENT_HEAD}": args.parent_head,
        "{TEMP_ROLE}": args.temp_role,
        "{PHASE}": args.phase,
        "{TASK}": args.task,
        "{INPUT_FILES_BLOCK}": "\n".join(f"- `{item}`" for item in args.input_file) or "- none supplied",
        "{PROOF_REQUIREMENTS_BLOCK}": "\n".join(f"- {item}" for item in args.proof_rule) or "\n".join(
            [
                "- treat parent summaries as hints, not evidence",
                "- inspect supplied raw inputs directly before returning pass",
                "- record each inspected raw surface in evidence.raw_inputs_checked",
                "- for research on supplied URLs, videos, or comments, record at least one search query or browser check; fetch-only evidence is insufficient unless the task explicitly says fetch-only",
                "- if raw inputs are missing or inaccessible, return blocked",
            ]
        ),
        "{OUTPUT_ARTIFACT_BLOCK}": args.output_artifact or "one scoped artifact named in the task",
        "{SUCCESS_CRITERIA_1}": args.success_1,
        "{SUCCESS_CRITERIA_2}": args.success_2,
        "{SUCCESS_CRITERIA_3}": args.success_3,
        "{ALLOWED_TOOL_1}": args.tool_1,
        "{ALLOWED_TOOL_2}": args.tool_2,
    }
    for src, value in replacements.items():
        content = content.replace(src, value)

    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(content, encoding="utf-8")
    print(output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
