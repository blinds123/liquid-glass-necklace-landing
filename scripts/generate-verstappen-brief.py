#!/usr/bin/env python3
"""
generate-jerry-orchestrator-brief.py

Generates a validated jerry-orchestrator task brief from a template.
Usage:
  python3 scripts/generate-jerry-orchestrator-brief.py \
    --product "Product Name" \
    --lander-dir "product-lander" \
    --competition-url "https://..." \
    --seed-image "images/seed-image.jpg" \
    [--tiktok-url "https://..."] \
    [--comments-file "inputs.md"] \
    [--research-done] \
    [--output briefs/jerry-orchestrator-brief.txt]

Auto-runs validator after generation. Exit 0 = brief ready, Exit 1 = validation failed.
"""

import argparse
import os
import subprocess
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).parent
TEMPLATE_PATH = SCRIPT_DIR / "jerry-orchestrator-brief-template.md"
VALIDATOR_PATH = SCRIPT_DIR / "validate-jerry-orchestrator-brief.sh"


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate a validated jerry-orchestrator brief")
    parser.add_argument("--product", required=True, help="Product name (e.g. 'Prada PR B15S Sunglasses')")
    parser.add_argument("--lander-dir", required=True, help="Lander directory name (e.g. 'sunnies-lander')")
    parser.add_argument("--competition-url", required=True, help="Competition product URL")
    parser.add_argument("--seed-image", default="images/seed-image.jpg", help="Seed image path (relative to lander dir)")
    parser.add_argument("--tiktok-url", default="", help="TikTok URL for research")
    parser.add_argument("--comments-file", default="", help="Comments file path (relative to lander dir)")
    parser.add_argument("--research-done", action="store_true", help="Skip research phase (artifacts already exist)")
    parser.add_argument("--image-count", type=int, default=35, help="Total images to generate (default: 35)")
    parser.add_argument("--output", default="", help="Output file path (default: briefs/jerry-orchestrator-brief-{lander}.txt)")
    args = parser.parse_args()

    # Validate inputs
    if not TEMPLATE_PATH.exists():
        print(f"❌ Template not found: {TEMPLATE_PATH}", file=sys.stderr)
        return 1

    # Read template
    template = TEMPLATE_PATH.read_text()

    # Build variable blocks
    tiktok_block = f"- **TikTok URL:** {args.tiktok_url}\n" if args.tiktok_url else ""
    comments_block = f"- **TikTok comments:** see `/Users/nelsonchan/Desktop/{args.lander_dir}/{args.comments_file}`\n" if args.comments_file else ""

    if args.research_done:
        research_skip_block = f"""
## Research already complete
Research phase is DONE and validated. Skip it. Artifacts already exist:
- `research/researcher-research-pack.md`
- `research/researcher-report.json` (passes validator)
- `research/researcher-market-proof-report.json`
- `research/researcher-comment-proof-report.json`

"""
        phase_list = """1. ~~research~~ — DONE, skip
2. **copy-framework** → deployer: generate all sales copy from research pack
3. **template-prep** → copywriter: config and section contract pass
4. **image-pipeline** → image-gen: 35 images using Runware skill (6 product + 25 testimonials with celebrity faces + 4 extras)
5. **build** → copywriter: build index.html
6. **prebuild-lint** → jerry-orchestrator: validate config/images/pricing before QA
7. **static-qa** → builder: script and validator pass
8. **local-browser-qa** → builder: browser QA with screenshots
9. **deploy** → qa-agent: deploy to Netlify + live audit
10. **video-verify** → builder: record live site walkthrough video

"""
        start_phase = "copy-framework"
        phase_count = 9
    else:
        research_skip_block = ""
        phase_list = """1. **research** → researcher: research pack from competition URL, TikTok analysis, buyer avatar
2. **copy-framework** → deployer: generate all sales copy from research pack
3. **template-prep** → copywriter: config and section contract pass
4. **image-pipeline** → image-gen: 35 images using Runware skill (6 product + 25 testimonials with celebrity faces + 4 extras)
5. **build** → copywriter: build index.html
6. **prebuild-lint** → jerry-orchestrator: validate config/images/pricing before QA
7. **static-qa** → builder: script and validator pass
8. **local-browser-qa** → builder: browser QA with screenshots
9. **deploy** → qa-agent: deploy to Netlify + live audit
10. **video-verify** → builder: record live site walkthrough video

"""
        start_phase = "research"
        phase_count = 10

    # Fill template
    brief = template
    brief = brief.replace("{LANDER_DIR}", args.lander_dir)
    brief = brief.replace("{PRODUCT_NAME}", args.product)
    brief = brief.replace("{COMPETITION_URL}", args.competition_url)
    brief = brief.replace("{TIKTOK_BLOCK}", tiktok_block)
    brief = brief.replace("{COMMENTS_BLOCK}", comments_block)
    brief = brief.replace("{RESEARCH_SKIP_BLOCK}", research_skip_block)
    brief = brief.replace("{PHASE_LIST}", phase_list)
    brief = brief.replace("{START_PHASE}", start_phase)
    brief = brief.replace("{PHASE_COUNT}", str(phase_count))
    brief = brief.replace("{IMAGE_COUNT}", str(args.image_count))

    # Write output
    if args.output:
        output_path = Path(args.output)
    else:
        output_path = Path(f"briefs/jerry-orchestrator-brief-{args.lander_dir}.txt")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(brief)
    print(f"📝 Brief written to: {output_path}")

    # Auto-validate
    if not VALIDATOR_PATH.exists():
        print(f"⚠️  Validator not found: {VALIDATOR_PATH} — skipping validation", file=sys.stderr)
        return 0

    print(f"🔍 Running validator...")
    result = subprocess.run(
        ["bash", str(VALIDATOR_PATH), str(output_path)],
        capture_output=True,
        text=True
    )

    # Print validator output
    if result.stdout:
        print(result.stdout)
    if result.stderr:
        print(result.stderr, file=sys.stderr)

    if result.returncode == 0:
        print(f"\n✅ Brief validated and ready: {output_path}")
        print(f"📋 Use with: sessions_spawn(task=read('{output_path}'), model='minimax/MiniMax-M2.5')")
        return 0
    else:
        print(f"\n❌ Validation failed. Fix the template and regenerate.", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemError(main()) if False else sys.exit(main())
