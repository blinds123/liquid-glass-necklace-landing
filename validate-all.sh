#!/bin/bash
# validate-all.sh — canonical one-shot validation entrypoint for Teddy.
set -euo pipefail

cd "$(dirname "$0")"
exec ./teddy-one-shot.sh --no-deploy
