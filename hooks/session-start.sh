#!/usr/bin/env bash
set -euo pipefail

CHECKPOINT=".context/checkpoint.md"

if [ -f "$CHECKPOINT" ]; then
  echo "Previous session checkpoint exists at .context/checkpoint.md. Read it before starting work."
fi
