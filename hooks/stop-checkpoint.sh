#!/usr/bin/env bash
# Waypoint Stop hook: block session end only when meaningful work occurred
# without a checkpoint update. Silent stop for trivial sessions.

set -euo pipefail

CHECKPOINT=".context/checkpoint.md"

# Not a git repo: allow stop silently
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo '{}'
  exit 0
fi

has_dirty_tree=false
needs_checkpoint=false

# Check for uncommitted changes
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
  has_dirty_tree=true
fi

# Check for commits newer than checkpoint
if [ -f "$CHECKPOINT" ]; then
  if [[ "$(uname)" == "Darwin" ]]; then
    checkpoint_mtime=$(stat -f %m "$CHECKPOINT")
  else
    checkpoint_mtime=$(stat -c %Y "$CHECKPOINT")
  fi

  head_time=$(git log -1 --format=%ct 2>/dev/null || echo "0")

  if [ "$head_time" -gt "$checkpoint_mtime" ]; then
    needs_checkpoint=true
  fi
fi

# No checkpoint file but dirty tree means first checkpoint needed
if [ ! -f "$CHECKPOINT" ] && [ "$has_dirty_tree" = true ]; then
  needs_checkpoint=true
fi

# No meaningful work: allow stop
if [ "$has_dirty_tree" = false ] && [ "$needs_checkpoint" = false ]; then
  echo '{}'
  exit 0
fi

# Meaningful work detected: block and request checkpoint
cat <<'HOOK_OUTPUT'
{
  "decision": "block",
  "reason": "Session checkpoint not written yet.",
  "hookSpecificOutput": {
    "additionalContext": "Write a checkpoint to .context/checkpoint.md before ending. Use this structure:\n\n---\ndate: <today>\nbranch: <current git branch>\n---\n\n## Done\n- <completed work>\n\n## Next\n- <specific next steps>\n\n## Decisions\n- <decisions or context that would be lost>\n\n## Resume\n<exact instruction to resume>\n\nKeep it under 40 lines. Use /waypoint write for full format guidance."
  }
}
HOOK_OUTPUT
