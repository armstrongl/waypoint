# Waypoint

Automatic session checkpoints and progress tracking for multi-session projects. A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) plugin.

## What It Does

Waypoint ensures continuity across coding sessions by:

- **Session checkpoints** -- A Stop hook blocks the agent from ending until it writes a structured checkpoint to `.context/checkpoint.md`
- **Checkpoint resume** -- At session start, the agent reads the previous checkpoint to pick up where it left off
- **Plan tracking** -- Auto-discovers plan files matching the current branch and updates checkboxes on completion
- **Commit anchoring** -- Includes `[unit:N]` in commit messages when completing plan units

Zero configuration. No new infrastructure. Works in any git repo with plan files.

## Install

```bash
claude plugin add armstrongl/waypoint
```

## How It Works

**Session start:** Reads `.context/checkpoint.md` (if it exists) and searches `docs/plans/` for files matching the current branch name.

**During work:** Updates plan checkboxes with completion dates and meta-plan tracking tables as work progresses.

**Session end:** The Stop hook checks if `.context/checkpoint.md` was written in the last 5 minutes. If not, it blocks the stop and instructs the agent to write one with this structure:

```markdown
---
date: 2026-04-15
branch: feat/my-feature
---

## Done
- Completed X (commit abc1234)

## Next
- Start Y, beginning with Z

## Decisions
- Chose approach A over B because ...

## Resume
Check out feat/my-feature, read src/foo.ts, run bun test
```

## Files

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Agent instructions for the waypoint protocol |
| `hooks/stop-checkpoint.sh` | Stop hook that enforces checkpoint writing |
| `.context/checkpoint.md` | Session checkpoint (created in your project, not this repo) |

## License

MIT
