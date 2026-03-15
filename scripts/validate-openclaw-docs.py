#!/usr/bin/env python3
from __future__ import annotations

import json
import re
import sys
from pathlib import Path


ROOT = Path("/Users/nelsonchan/Desktop/teddy-template")
CONFIG_PATH = ROOT / "contracts" / "teddy-manifest.json"
LEGACY_CONFIG_PATH = ROOT / "contracts" / "teddy-doc-budgets.json"
WORD_RE = re.compile(r"[A-Za-z0-9]+(?:[/-][A-Za-z0-9]+)?")


def count_words(text: str) -> int:
    return len(WORD_RE.findall(text))


def count_lines(text: str) -> int:
    if not text:
        return 0
    return len(text.rstrip("\n").splitlines())


def contains(text: str, needle: str, case_insensitive: bool) -> bool:
    if case_insensitive:
        return needle.lower() in text.lower()
    return needle in text


def expand_paths(rule: dict, agents: list[str]) -> list[Path]:
    if "path" in rule:
        return [Path(rule["path"]).expanduser()]
    if "path_template" in rule:
        scoped_agents = rule.get("agents", agents)
        return [Path(rule["path_template"].format(agent=agent)).expanduser() for agent in scoped_agents]
    raise ValueError(f"Unsupported doc budget rule: {rule['name']}")


def validate_rule(rule: dict, agents: list[str]) -> tuple[list[str], list[str]]:
    findings: list[str] = []
    checked: list[str] = []
    case_insensitive = rule.get("case_insensitive", False)

    for path in expand_paths(rule, agents):
        checked.append(str(path))
        if not path.exists():
            findings.append(f"{rule['name']}: missing file {path}")
            continue

        text = path.read_text(encoding="utf-8")
        words = count_words(text)
        lines = count_lines(text)

        min_words = rule.get("min_words")
        max_words = rule.get("max_words")
        max_lines = rule.get("max_lines")

        if min_words is not None and words < min_words:
            findings.append(f"{rule['name']}: {path} has {words} words; minimum is {min_words}")
        if max_words is not None and words > max_words:
            findings.append(f"{rule['name']}: {path} has {words} words; maximum is {max_words}")
        if max_lines is not None and lines > max_lines:
            findings.append(f"{rule['name']}: {path} has {lines} lines; maximum is {max_lines}")

        for needle in rule.get("must_include", []):
            if not contains(text, needle, case_insensitive):
                findings.append(f"{rule['name']}: {path} is missing required text: {needle}")

        for needle in rule.get("must_not_include", []):
            if contains(text, needle, case_insensitive):
                findings.append(f"{rule['name']}: {path} contains forbidden text: {needle}")

    return findings, checked


def main() -> int:
    # Try manifest first, fall back to legacy doc-budgets
    if CONFIG_PATH.exists():
        data = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
        config = data.get("doc_budgets")
        if not config:
            print("SKIP: No doc_budgets section in teddy-manifest.json (consolidated)")
            return 0
    elif LEGACY_CONFIG_PATH.exists():
        config = json.loads(LEGACY_CONFIG_PATH.read_text(encoding="utf-8"))
    else:
        print("SKIP: No doc budget config found (archived)")
        return 0

    agents = config["agents"]
    findings: list[str] = []
    checked_files: list[str] = []

    for rule in config["checks"]:
        rule_findings, rule_checked = validate_rule(rule, agents)
        findings.extend(rule_findings)
        checked_files.extend(rule_checked)

    if findings:
        print("FAIL: OpenClaw/Teddy doc budget check failed")
        for finding in findings:
            print(f"- {finding}")
        return 1

    print(f"PASS: OpenClaw/Teddy doc budgets valid across {len(checked_files)} files")
    return 0


if __name__ == "__main__":
    sys.exit(main())
