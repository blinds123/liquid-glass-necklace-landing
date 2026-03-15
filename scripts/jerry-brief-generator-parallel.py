#!/usr/bin/env python3
"""
Jerry Brief Generator - Parallel Manifest Version
Generates atomic briefs from jerry-manifest-parallel.json.
Output: JSON brief files for the bash orchestrator to consume.
"""
import json
import sys
from pathlib import Path

PARALLEL_MANIFEST = Path(__file__).parent.parent / "contracts" / "jerry-manifest-parallel.json"
SUBAGENT_PACKET = Path(__file__).parent.parent / "contracts" / "teddy-subagent-packet-template.md"

def load_parallel_manifest():
    with open(PARALLEL_MANIFEST) as f:
        return json.load(f)

def resolve_input_paths(lander_dir, input_deps):
    """Map abstract dep names to real file paths."""
    paths = []
    for dep in input_deps:
        if dep in ("competition_url", "product_keywords", "product_info"):
            # These are passed as context, not file paths
            paths.append({"type": "context", "name": dep})
        elif dep == "IMAGE-MAP.md":
            p = Path(lander_dir) / dep
            paths.append({"type": "file", "name": dep, "path": str(p)})
        elif dep == "sections/*.html":
            # Glob for section files
            section_dir = Path(lander_dir) / "sections"
            if section_dir.exists():
                for f in sorted(section_dir.glob("*.html")):
                    paths.append({"type": "file", "name": f.name, "path": str(f)})
            else:
                paths.append({"type": "file", "name": dep, "path": str(section_dir / "*.html"), "missing": True})
        elif dep == "images/":
            img_dir = Path(lander_dir) / "images"
            paths.append({"type": "directory", "name": dep, "path": str(img_dir)})
        elif dep == "netlify.toml":
            p = Path(lander_dir) / dep
            paths.append({"type": "file", "name": dep, "path": str(p)})
        elif dep == "deployed_url":
            # Read from .tasks.json or environment
            paths.append({"type": "context", "name": dep})
        else:
            # Regular file dep - check standard locations
            for subdir in ["", "research", "copy", "qa", "images"]:
                candidate = Path(lander_dir) / subdir / dep if subdir else Path(lander_dir) / dep
                if candidate.exists():
                    paths.append({"type": "file", "name": dep, "path": str(candidate)})
                    break
            else:
                paths.append({"type": "file", "name": dep, "path": str(Path(lander_dir) / dep), "missing": True})
    return paths

def resolve_output_path(lander_dir, output):
    """Map abstract output name to real file path."""
    output_dir_map = {
        "competitor-analysis.json": "research",
        "social-proof-raw.json": "research",
        "buyer-avatar.md": "research",
        "market-proof-report.json": "research",
    }
    
    subdir = output_dir_map.get(output, "")
    if output.startswith("copy-"):
        subdir = "copy"
    elif output.startswith("qa/") or "lint" in output or "validation" in output:
        subdir = ""
    elif output.startswith("images/"):
        subdir = ""
    
    if subdir:
        return str(Path(lander_dir) / subdir / output)
    return str(Path(lander_dir) / output)

def generate_brief(action, level_id, lander_dir, product_name, competition_url, product_keywords):
    """Generate a JSON brief for a single action."""
    
    input_paths = resolve_input_paths(lander_dir, action["input_deps"])
    output_path = resolve_output_path(lander_dir, action["output"])
    
    # Build context values
    context = {}
    for dep in action["input_deps"]:
        if dep == "competition_url":
            context["competition_url"] = competition_url or "NOT_PROVIDED"
        elif dep == "product_keywords":
            context["product_keywords"] = product_keywords or "NOT_PROVIDED"
        elif dep == "product_info":
            context["product_name"] = product_name or "NOT_PROVIDED"
        elif dep == "deployed_url":
            context["deployed_url"] = "{{DEPLOYED_URL}}"  # filled at runtime
    
    brief = {
        "action_id": action["id"],
        "action_name": action["name"],
        "level": level_id,
        "owner": action["owner"],
        "subagent_model": action.get("subagent_model", "minimax"),
        "behavioral_spec": action["behavioral_spec"],
        "input_deps": action["input_deps"],
        "input_paths": input_paths,
        "output": action["output"],
        "output_path": output_path,
        "gate_criteria": action.get("gate_criteria", ""),
        "context": context,
        "instructions": (
            f"You are executing action '{action['id']}' in Jerry's parallel workflow.\n"
            f"Product: {product_name}\n\n"
            f"BEHAVIORAL SPEC:\n{action['behavioral_spec']}\n\n"
            f"1. Read the input files listed in input_paths.\n"
            f"2. Execute the behavioral spec EXACTLY as written.\n"
            f"3. Write your output to: {output_path}\n"
            f"4. Do NOT produce additional files. Do NOT paraphrase.\n"
            f"5. Report completion with evidence (file paths, content samples).\n\n"
            f"Return a JSON report: {{\"action_id\": \"{action['id']}\", \"status\": \"pass|fail\", "
            f"\"output_path\": \"{output_path}\", \"evidence\": {{}}, \"errors\": []}}"
        ),
    }
    return brief

def generate_level_briefs(level, lander_dir, product_name, competition_url, product_keywords):
    """Generate briefs for all actions in a dependency level."""
    briefs = []
    for action in level["actions"]:
        brief = generate_brief(action, level["id"], lander_dir, product_name, competition_url, product_keywords)
        briefs.append(brief)
    return briefs

def check_action_deps(lander_dir, action):
    """Check if all input_deps for an action are satisfied (files exist)."""
    unresolved = []
    for dep in action["input_deps"]:
        if dep in ("competition_url", "product_keywords", "product_info", "deployed_url"):
            continue  # These are context values, always available
        
        found = False
        if dep == "IMAGE-MAP.md":
            if (Path(lander_dir) / dep).exists():
                found = True
        elif dep == "sections/*.html":
            section_dir = Path(lander_dir) / "sections"
            if section_dir.exists() and list(section_dir.glob("*.html")):
                found = True
        elif dep == "images/":
            if (Path(lander_dir) / "images").exists():
                found = True
        elif dep == "netlify.toml":
            if (Path(lander_dir) / dep).exists():
                found = True
        else:
            for subdir in ["", "research", "copy", "qa", "images"]:
                candidate = Path(lander_dir) / subdir / dep if subdir else Path(lander_dir) / dep
                if candidate.exists():
                    found = True
                    break
        
        if not found:
            unresolved.append(dep)
    
    return unresolved

def check_gate(lander_dir, action):
    """Check if an action's gate criteria are satisfied (output exists and validates)."""
    output = action["output"]
    gate = action.get("gate_criteria", "")
    
    # Check output file existence
    if output.startswith("images/"):
        # Glob pattern
        pattern = output.replace("images/", "")
        img_dir = Path(lander_dir) / "images"
        if not img_dir.exists():
            return False, "images/ directory missing"
        matches = list(img_dir.glob(pattern))
        if not matches:
            return False, f"No files matching {output}"
        
        # Check count from gate criteria
        import re
        count_match = re.search(r'≥(\d+)', gate)
        if count_match:
            required = int(count_match.group(1))
            if len(matches) < required:
                return False, f"Found {len(matches)} files, need ≥{required}"
        return True, f"{len(matches)} files found"
    
    elif output == "deployed_url":
        # Check if deploy URL was captured
        tasks_file = Path(lander_dir) / ".tasks.json"
        if tasks_file.exists():
            tasks = json.loads(tasks_file.read_text())
            url = tasks.get("deployed_url", "")
            if url and url != "":
                return True, f"Deployed: {url}"
        return False, "No deployed URL captured"
    
    else:
        # Regular file
        output_path = resolve_output_path(lander_dir, output)
        if not Path(output_path).exists():
            return False, f"Output file missing: {output_path}"
        
        # Validate JSON files
        if output.endswith(".json"):
            try:
                data = json.loads(Path(output_path).read_text())
                
                # Check specific gate criteria
                if "sections[]" in gate and "≥10" in gate:
                    sections = data.get("sections", [])
                    if len(sections) < 10:
                        return False, f"sections[] has {len(sections)} items, need ≥10"
                
                if "≥30 comments" in gate:
                    comments = data.get("comments", [])
                    if len(comments) < 30:
                        return False, f"Found {len(comments)} comments, need ≥30"
                
                if "score ≥7" in gate:
                    score = data.get("score", 0)
                    if score < 7:
                        return False, f"Market proof score {score}, need ≥7"
                
                if "pass rate = 100%" in gate or "100%" in gate:
                    pass_rate = data.get("pass_rate", data.get("passRate", 0))
                    if pass_rate != 100 and pass_rate != 1.0:
                        return False, f"Pass rate {pass_rate}%, need 100%"
                
            except json.JSONDecodeError as e:
                return False, f"Invalid JSON: {e}"
        
        # Validate markdown files
        if output.endswith(".md"):
            content = Path(output_path).read_text()
            if "pain points" in gate.lower() and "pain" not in content.lower():
                return False, "Missing pain points section"
        
        return True, "Output validated"


if __name__ == "__main__":
    import argparse
    
    parser = argparse.ArgumentParser(description="Jerry Parallel Brief Generator")
    parser.add_argument("lander", nargs="?", default=".", help="Lander directory")
    parser.add_argument("--action", help="Generate brief for single action ID")
    parser.add_argument("--level", help="Generate briefs for all actions in a level")
    parser.add_argument("--check-deps", action="store_true", help="Check dependency satisfaction")
    parser.add_argument("--check-gate", help="Check gate for specific action ID")
    parser.add_argument("--product-name", default="", help="Product name")
    parser.add_argument("--competition-url", default="", help="Competition URL")
    parser.add_argument("--product-keywords", default="", help="Product keywords")
    
    args = parser.parse_args()
    manifest = load_parallel_manifest()
    
    if args.check_deps:
        # Print dependency status for all actions across all levels
        for level in manifest["dependency_levels"]:
            for action in level["actions"]:
                unresolved = check_action_deps(args.lander, action)
                status = "READY" if not unresolved else f"WAITING: {','.join(unresolved)}"
                print(f"{level['id']}|{action['id']}|{status}")
        sys.exit(0)
    
    if args.check_gate:
        for level in manifest["dependency_levels"]:
            for action in level["actions"]:
                if action["id"] == args.check_gate:
                    passed, detail = check_gate(args.lander, action)
                    print(json.dumps({"action_id": action["id"], "passed": passed, "detail": detail}))
                    sys.exit(0 if passed else 1)
        print(json.dumps({"error": f"Action not found: {args.check_gate}"}))
        sys.exit(2)
    
    if args.action:
        for level in manifest["dependency_levels"]:
            for action in level["actions"]:
                if action["id"] == args.action:
                    brief = generate_brief(action, level["id"], args.lander,
                                          args.product_name, args.competition_url, args.product_keywords)
                    print(json.dumps(brief, indent=2))
                    sys.exit(0)
        print(f"Action not found: {args.action}", file=sys.stderr)
        sys.exit(1)
    
    if args.level:
        for level in manifest["dependency_levels"]:
            if level["id"] == args.level:
                briefs = generate_level_briefs(level, args.lander,
                                              args.product_name, args.competition_url, args.product_keywords)
                print(json.dumps(briefs, indent=2))
                sys.exit(0)
        print(f"Level not found: {args.level}", file=sys.stderr)
        sys.exit(1)
    
    # Default: generate all briefs
    for level in manifest["dependency_levels"]:
        briefs = generate_level_briefs(level, args.lander,
                                      args.product_name, args.competition_url, args.product_keywords)
        for brief in briefs:
            print(json.dumps(brief))
