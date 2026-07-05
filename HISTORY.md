# History (append-only)

## 2026-07-05 — E1 terminal font+theme implemented

- Vinh: bundle MesloLGS NF default + font picker + "paper" default theme + theme picker (AskUserQuestion: "Paper default + picker").
- Plan approved via ExitPlanMode: `~/.claude/plans/mellow-beaming-conway.md`.
- Researched: MesloLGS NF = Apache 2.0 (redistributable). No canonical "paper" 16-color ANSI scheme exists anywhere — designed one from scratch, ANSI-role-safe, using btop's verified `#F2EEDE` cream bg.
- Implemented all 7 plan files + 1 deviation (`MPDocument.m`, Rule-3-flagged: no Swift/ObjC bridging header exists in project, so prefs must be pushed in from ObjC rather than read directly by Swift; reused existing `userDefaultsDidChange:` for live updates instead of new notification).
- Build failed twice, both from my own earlier bad source claims, both fixed:
  1. `SwiftTerm.Color(red8:green8:blue8:)` doesn't exist as UInt8/public — real init is internal UInt16. Fixed via public `init(red:green:blue:)`.
  2. Swift→ObjC selector bridging renamed methods (`applyFontWithNamed:size:`); pinned explicit `@objc(applyFontNamed:size:)` / `@objc(applyThemeNamed:)`.
- `** BUILD SUCCEEDED **` confirmed via `xcodebuild -workspace MacDown.xcworkspace -scheme MacDown -configuration Debug build`.
- STATE.md/HISTORY.md/PLAN.md did not exist at repo root before this entry — created fresh (Rule 5 gap: should have existed since Phase 0-3, were never made).
- No commit made. No push. gitnexus_detect_changes() not yet run.

## 2026-07-05 — post-build bugs found + fixed (same session, after Vinh reran app)

- Vinh reported terminal still showing old (non-Paper) theme after "rerun". Diagnosed via `ps aux` vs binary mtime: running process was launched 8:41PM, fix build finished 9:23PM — stale process, not a code bug. Killed PID, relaunched DerivedData `.app` directly. Vinh confirmed theme now correct.
- Vinh then reported terminal pane covering ~2/3 of window, should be 1/3. Root cause: `MPDocument.m` `toggleTerminal:` read `terminalSplitView.bounds.size.height` before any Auto Layout pass ran (constraints had just been installed same call) — `h` could be 0, `if (h > 0)` guard skipped `setPosition:ofDividerAtIndex:`, leaving NSSplitView's own default (uncontrolled) distribution. Fixed: force `layoutSubtreeIfNeeded` before measuring `h`; changed ratio from `h * 0.7` to `h * (2.0/3.0)` for exact 1/3 bottom terminal. Rebuilt (`** BUILD SUCCEEDED **`), Vinh confirmed fixed.
- No commit made yet this session covering either fix.
