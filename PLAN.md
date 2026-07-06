# MacDown Terminal Pane — Plan

## Phases

- Phase 0-3: PTY terminal pane (SwiftTerm-backed). DONE, Vinh-confirmed working.
- **E1 — Terminal font + theme.** DONE this session, build green. Verification pending Vinh (see STATE.md).
  Approved plan: `~/.claude/plans/mellow-beaming-conway.md`.
- **Phase 4 — fence extraction + Cmd+Enter.** DONE, Vinh-confirmed working (2026-07-06).
  Approved plan: `~/.claude/plans/mellow-beaming-conway.md` (overwrote completed E1 plan at same path).
- **Phase 4.5 — refactor `runFenceAtCursor:` onto pre-existing `MPFencedCodeBlock` utility.** DONE, Vinh-confirmed (2026-07-06). See STATE.md.
- Phase 5 — tests + verification + local commit. Partial: MPFencedCodeBlockTests wired into targets and passing (23/23) as part of Phase 4.5. Remaining scope not yet re-clarified with Vinh.

## Scope note

No "PaperColor" reuse — no canonical "paper" 16-color terminal scheme exists anywhere (verified: btop's own paper.theme has no ANSI table, papercolor-theme is Vim-only/role-mismatched). Paper palette in `MPTerminalTheme.swift` is original design, ANSI-role-safe (red=red, green=green etc under normal CLI use).

## Standing constraints

- No push to remote without explicit ask.
- gitnexus_impact before editing symbols; gitnexus_detect_changes() before commit.
- Never commit secrets/.env.
