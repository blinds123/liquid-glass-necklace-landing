#!/usr/bin/env python3
import html
import json
import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
CONFIG_PATH = ROOT / "product.config"
BUDGET_PATH = ROOT / "contracts" / "teddy-copy-budgets.json"


def parse_config(path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    pattern = re.compile(r'^([A-Z0-9_]+)=(["\'])(.*)\2$')
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        match = pattern.match(line)
        if not match:
          continue
        key = match.group(1)
        value = match.group(3)
        values[key] = bytes(value, "utf-8").decode("unicode_escape")
    return values


def normalize_text(value: str) -> str:
    text = html.unescape(value or "")
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"\{\{[^}]+\}\}", " ", text)
    return text


def count_words(value: str) -> int:
    text = normalize_text(value)
    return len(re.findall(r"[A-Za-z0-9]+(?:['’-][A-Za-z0-9]+)?", text))


def is_enabled(section: dict, config: dict[str, str]) -> bool:
    conditions = section.get("enabled_when")
    if not conditions:
        return True
    for key, expected in conditions.items():
        if config.get(key, "") != expected:
            return False
    return True


def expand_fields(section: dict) -> list[tuple[str, dict]]:
    repeat = section.get("repeat")
    fields = section["fields"]
    expanded: list[tuple[str, dict]] = []
    if not repeat:
        for field in fields:
            expanded.append((field["key"], field))
        return expanded

    for index in range(repeat["from"], repeat["to"] + 1):
        for field in fields:
            expanded.append((field["key"].replace("{n}", str(index)), field))
    return expanded


def main() -> int:
    if not CONFIG_PATH.exists():
        print("❌ Copy budget validation failed: product.config missing")
        return 1
    if not BUDGET_PATH.exists():
        print("❌ Copy budget validation failed: teddy-copy-budgets.json missing")
        return 1

    config = parse_config(CONFIG_PATH)
    contract = json.loads(BUDGET_PATH.read_text(encoding="utf-8"))

    errors: list[str] = []
    print("=== COPY BUDGET VALIDATION ===")

    for section in contract["sections"]:
        if not is_enabled(section, config):
            print(f"⏭️  {section['id']}: skipped by contract")
            continue

        section_total = 0
        section_fields_checked = 0
        section_errors = 0
        for key, field in expand_fields(section):
            value = config.get(key, "")
            words = count_words(value)
            if field.get("optional") and words == 0:
                continue

            section_total += words
            section_fields_checked += 1
            min_words = field["min"]
            max_words = field["max"]
            if words < min_words or words > max_words:
                errors.append(
                    f"{section['id']}:{key} has {words} words (expected {min_words}-{max_words})"
                )
                section_errors += 1

        total_budget = section.get("total")
        if total_budget and section_fields_checked > 0:
            if section_total < total_budget["min"] or section_total > total_budget["max"]:
                errors.append(
                    f"{section['id']}:section-total has {section_total} words (expected {total_budget['min']}-{total_budget['max']})"
                )
                section_errors += 1

        if section_errors == 0:
            print(f"✅ {section['id']}: pass")
        else:
            print(f"❌ {section['id']}: {section_errors} issue(s)")

    if errors:
        print("")
        for error in errors:
            print(f" - {error}")
        return 1

    print("")
    print("✅ Copy budgets validated")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
