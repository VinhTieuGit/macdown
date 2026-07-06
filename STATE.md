# State

**Last updated:** 2026-07-05 (this session)

## E1 — Terminal font + theme: DONE, build green

All 7 planned files touched + 1 deviation (`MPDocument.m`, Rule-3-flagged, Vinh-accepted implicitly per continue instruction):

| File | Status |
|---|---|
| `Resources/Fonts/` (4 MesloLGS NF ttf + license) | done |
| `MacDown-Info.plist` (ATSApplicationFontsPath) | done |
| `MPPreferences.h/.m` (terminalFontName/terminalThemeName) | done |
| `MPTerminalTheme.swift` (Paper + Dark palettes) | done |
| `MPTerminalPanelController.swift` (applyFont/applyTheme, @objc selectors pinned) | done |
| `MPTerminalPreferencesViewController.xib` (Font/Theme NSPopUpButton rows) | done |
| `MPTerminalPreferencesViewController.h/.m` (outlets, viewDidLoad population, actions) | done |
| `MPDocument.m` (deviation: passes prefs into controller, extends userDefaultsDidChange:) | done |

`xcodebuild -workspace MacDown.xcworkspace -scheme MacDown -configuration Debug build` → `** BUILD SUCCEEDED **`.

Two bugs found+fixed during build (both from bad source claims made earlier in session, not from the plan):
- `SwiftTerm.Color` has no public 8-bit init; used public `init(red:green:blue:)` (UInt16 0-65535), ×257 scale.
- Swift→ObjC selector auto-naming produced `applyFontWithNamed:size:` not `applyFontNamed:size:`; pinned via explicit `@objc(...)`.

## GATE: Vinh must manually verify

1. Fresh launch / `defaults delete` terminal keys → ⌘⌥T → cream Paper bg + MesloLGS glyphs, no setup. **CONFIRMED** (2026-07-05, after fixing stale-process issue below).
2. Prefs → Terminal → Font/Theme dropdowns populated, correct current selection. Not yet run.
3. Switch Theme → Dark → open terminal bg changes live. Not yet run.
4. Switch Font → Menlo → terminal font changes, no crash. Not yet run.
5. `git diff`/`ls --color` still color-correct under Paper. Not yet run.

## Bugs found + fixed post-build (2026-07-05, same session)

- **Stale process bug**: Vinh relaunched MacDown but the running process (PID from 8:41PM) predated the 9:23PM fix build — "rerun" didn't fully quit. Confirmed via `ps aux` timestamp vs binary mtime. Fixed by killing PID, relaunching DerivedData build directly. Note: a second stale copy also exists at `/Applications/MacDown.app` — if this recurs, check which one is launching.
- **Terminal split ratio bug**: terminal pane covered ~2/3 of window instead of intended 1/3. Root cause: `MPDocument.m` `toggleTerminal:` measured `terminalSplitView.bounds.size.height` immediately after installing the outer split's constraints, before any layout pass — `h` could read 0, silently skipping `setPosition:ofDividerAtIndex:`, leaving NSSplitView's own uncontrolled default distribution. Fixed: added `[self.terminalSplitView layoutSubtreeIfNeeded]` before measuring `h`, and changed ratio to exact `h * (2.0/3.0)` (top pane) for a literal 1/3 bottom terminal. Build succeeded, Vinh confirmed fixed.

## Committed

`e452c5c` on `feature/terminal-pane`, 2026-07-05 — 32 files, all Phase 0-3 + E1 work (vendor/bundle excluded via new .gitignore entry, 33MB gem cache not part of feature). `gitnexus_detect_changes()` run pre-commit: 12 files/4 symbols, 0 affected processes, risk low. No push.

## Phase 4 — fence extraction + Cmd+Enter: DONE, Vinh-confirmed (2026-07-06)

New `-(IBAction)runFenceAtCursor:(id)sender` in `MPDocument.m` (after `toggleTerminal:`): finds fence containing cursor, validates language tag against `bash/sh/zsh/shell` (case-insensitive), extracts body, auto-opens terminal if hidden, feeds command via `[self.terminalController feed:command]`. New "Run Code Block" menu item in `MainMenu.xib` (Cmd+Return), View menu, after "Toggle Terminal".

Bug found+fixed during build: `MPTerminalPanelController.swift`'s `feed(command:)` bridged to ObjC as `feedWithCommand:` (Swift param-label bridging), not `feed:` as the plan assumed — same class of bug as E1's `applyFontWithNamed:size:` issue. Fixed by pinning `@objc(feed:)`.

Bug found+fixed post-build (Vinh's first test): "Run Code Block" missing from View menu, Cmd+Return on selected text just deleted selection + inserted newline (default AppKit text-editing behavior — our menu action never fired). Root cause: Vinh was running a stale already-launched process from before this build (confirmed: our fresh binary/nib, checked via `strings` on compiled `MainMenu.nib`, does contain "Run Code Block" / `runFenceAtCursor:`). Fixed: fully quit, relaunched fresh DerivedData `.app` — item appeared, feature worked. Same stale-process class of issue as E1's theme bug.

Vinh confirmed all 5 plan verification steps: bash fence runs + prints, python fence no-ops, plain text no-ops, unterminated fence no-ops (no crash).

## Not started

Phase 5 (tests+commit). No commit made this session yet for Phase 4 — gitnexus_detect_changes() not yet run (required before any commit per macdown/CLAUDE.md).
