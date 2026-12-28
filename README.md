# RedReel

> **Your agent worked for 2 hours. Watch it in 10 seconds.**

A native macOS (Apple Silicon) GPU workbench written in [Blood](https://blood-lang.org/) for scrubbing through AI coding agent sessions **prompt by prompt**, spotting silent reversions since your last review checkpoint, and exporting inline review notes straight back to your agent.

- **Local-only & read-only**: Reads local session logs and Git state with zero network calls and zero TLS dependency.
- **Prompt-level timeline scrubbing**: Jump across every prompt turn to see *why* and *in what order* code changed—including edits written and later undone.
- **3-point review checkpoints (`HEAD` · `Reviewed` · `Current`)**: Catch regressions where an agent silently reverts an already-reviewed change back to `HEAD` (invisible in `git diff HEAD`).
- **One-click `Copy for agent`**: Attach inline notes to any line/hunk and copy structured file, line, code, and restoration context back into your coding agent.

## Status

Early v0.1 prototype targeting Blood `v0.0.25` on macOS 15+ (Apple Silicon).
See [PLAN.md](./PLAN.md) for the v0.1 architecture, performance gate, and milestones.
