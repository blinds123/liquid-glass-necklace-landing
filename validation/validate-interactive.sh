#!/bin/bash
# Wrapper to keep the validation/ copy aligned with the canonical top-level validator.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

exec "${PROJECT_ROOT}/validate-interactive.sh"
