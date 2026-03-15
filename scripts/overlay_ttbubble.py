#!/usr/bin/env python3
"""
TikTok Bubble Overlay Tool - Wrapper for Kimi's bubble-overlay generator
Integrates with bulletproof-research workflow

Usage:
    python overlay_ttbubble.py --in ./images --research ./research.json
    python overlay_ttbubble.py --in ./images --config ./bubbles.json
"""

import argparse
import subprocess
import sys
from pathlib import Path

def main():
    parser = argparse.ArgumentParser(description='TikTok Bubble Overlay Tool')
    parser.add_argument('--in', dest='input_dir', required=True, help='Input folder with product/ and testimonials/ subfolders')
    parser.add_argument('--research', dest='research_file', help='Research JSON file with V-I-E objections (optional)')
    parser.add_argument('--config', help='Config JSON file (optional, used if no research)')
    parser.add_argument('--quality', type=int, default=82, help='WebP quality (default: 82)')
    
    args = parser.parse_args()
    
    # Path to the bubble-overlay tool
    tool_dir = Path("/Users/nelsonchan/Downloads/tokcomment/bubble-overlay")
    bubble_overlay = tool_dir / ".venv/bin/bubble-overlay"
    
    if not bubble_overlay.exists():
        print(f"Error: bubble-overlay CLI not found at {bubble_overlay}")
        print("Please ensure the tool is installed: cd ~/Downloads/tokcomment/bubble-overlay && uv pip install -e .")
        sys.exit(1)
    
    # Build the command
    cmd = [
        str(bubble_overlay),
        "generate", args.input_dir,
        "--suffix", "_ttbubble",
        "--no-gen-avatars"  # Use existing curated avatars
    ]
    
    # Add research or config
    if args.research_file and Path(args.research_file).exists():
        cmd.extend(["--research", args.research_file])
        print(f"🧠 Using research data: {args.research_file}")
    elif args.config:
        cmd.extend(["--config", args.config])
    
    print(f"🎨 Processing images in: {args.input_dir}")
    print(f"📁 Output will be saved to: {args.input_dir}/overlayed/ subfolders")
    print()
    
    # Run the tool
    result = subprocess.run(cmd, capture_output=False, text=True)
    
    if result.returncode == 0:
        print(f"\n✅ Bubble overlays complete!")
        print(f"📂 Check: {args.input_dir}/product/overlayed/")
        print(f"📂 Check: {args.input_dir}/testimonials/overlayed/")
    else:
        print(f"\n❌ Error occurred")
        sys.exit(1)

if __name__ == "__main__":
    main()
