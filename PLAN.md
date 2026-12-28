# RedReel v0.1 Plan

Selected by 3-way consensus (Claude Opus 5.6 + Codex Astra 6.3 + Gemini Neon) on 2026-12-28.

## Core Positioning

RedReel fuses two complementary workflows into one native macOS GPU app written in Blood `v0.0.25`:

1. **Prompt-Level Timeline Scrubbing (RedReel core)**
   - Opens local Claude Code session logs (`promptId`, `timestamp`, `filePath`, `originalFile`, `structuredPatch`) read-only.
   - Reconstructs file states per prompt turn so the reviewer can scrub a slider/timeline to see what each prompt changed and in what order.
   - Explicitly flags out-of-band shell edits (`sed`, formatter, external scripts) as "unrecorded changes" rather than hiding them.
2. **Checkpoint Regression Review (Hunkback core)**
   - Lets the reviewer mark any prompt turn or working-tree state as a **Reviewed checkpoint**.
   - Performs 3-point comparison (**`HEAD` · `Reviewed` · `Current`**) so if an agent silently reverts a previously reviewed uncommitted fix back to `HEAD` (making it vanish from `git diff HEAD`), RedReel highlights it as **Reverted since review** and distinguishes line moves from true deletions.
3. **Send Back to Agent (`Copy for agent`)**
   - Add inline review notes to lines/hunks (including reverted lines).
   - Export a clean, structured agent prompt containing file path, line range, current/removed code snippet, and review instructions with one click.

## Architecture & Blood v0.0.25 Packages

- **UI**: `pkg/ui` (`ui.v.list`, timeline slider, split/unified diff pane, headless PNG render for verification)
- **Diff & Syntax**: `pkg/diff` (`diff.Differ`), `pkg/syntax` (13 built-in languages + plain fallback)
- **Git**: `pkg/git` (read-only `HEAD` and working-tree comparison)
- **Network / TLS**: **None** (100% local, read-only; avoids Blood pre-alpha unaudited TLS)

## Mandatory First Gate (Before Full UI)

1. **Toolchain & 50k-line Scroll Gate**
   - Pin Blood `v0.0.25` via `package.blood` / toolchain config.
   - Build a minimal native macOS window rendering **50,000 syntax-highlighted lines** inside `ui.v.list`, measure frame/scroll behavior (watch out for Blood UI text re-layout overhead), and verify headless PNG capture works.
   - If `ui.v.list` stutters at 50k lines, adjust chunking/caching strategy before implementing full panes.

## v0.1 Milestones

- **M0 — Project bootstrap & 50k-line scroll benchmark**: `package.blood`, working `blood check` / `blood test` / `blood build`, scroll benchmark report.
- **M1 — Session log parser + synthetic fixture suite**: Parse Claude Code JSONL session records (`promptId`, `timestamp`, `filePath`, `originalFile`, `structuredPatch`) into prompt-indexed file timelines + unit/property tests (never commit real user logs; include a realistic synthetic fixture session for demos & tests).
- **M2 — 3-point Checkpoint Diff Engine**: Compute `HEAD` vs `Reviewed checkpoint` vs `Current` diffs using `pkg/diff` and `pkg/git`, surfacing `Reverted since review` hunks with full unit tests (including `verify` model/property check on checkpoint/reversion state transitions if feasible).
- **M3 — Native macOS GPU UI + `Copy for agent`**: Timeline scrubber slider, prompt list, syntax-highlighted virtualized diff viewer, keyboard navigation (`j`/`k`, next/prev hunk, next/prev prompt), inline comment editor, and `Copy for agent` clipboard export.

## Non-Goals (v0.1)

- Codex / OpenCode log parsers (defer to v0.2 after Claude Code format is rock-solid)
- Live file-watcher daemon, Git staging/commit actions, GitHub PR integration
- Video/MP4 export, Linux/Windows support
- Unverified performance claims (do not claim "120fps" without measured numbers)
- Any network calls or writing to user session logs

v0.2 added Codex logs and live updates while a session is open. The other non-goals still hold.

## Privacy Rules

- Strictly read-only on user session logs and Git repos (checkpoint state lives only in RedReel's own local state directory or memory).
- Never include real personal session logs or secrets in fixtures, tests, screenshots, or demo GIFs.
