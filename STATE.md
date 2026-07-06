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

## Phase 4.5 — refactor onto MPFencedCodeBlock: DONE, Vinh-confirmed (2026-07-06)

Discovered mid-Phase-5: a pre-existing, already-tested CommonMark fence parser `MacDown/Code/Utility/MPFencedCodeBlock.{h,m}` + `MacDownTests/MPFencedCodeBlockTests.m` (committed `32fefe0`, predates this branch's other commits) existed but was never wired into the Xcode build targets, and Phase 4 had duplicated its logic via a hand-rolled scanner without knowing it existed. Vinh chose (AskUserQuestion): refactor `runFenceAtCursor:` to use it, and keep the already-confirmed "no-op on unterminated fence" behavior (overriding the utility's own "unclosed fence runs to EOF" semantics).

Work done:
- Wired `MPFencedCodeBlock.h/.m` into the `MacDown` target (Sources + new Headers build phase) and `MPFencedCodeBlockTests.m` into `MacDownTests`, via the `xcodeproj` Ruby gem (vendored under `vendor/bundle`).
- Bug found+fixed in that wiring: the gem's `find_subpath('MacDown/Code/Utility', true)` created a *redundant* virtual `Code > Utility` group nested under the real `MacDown` group (which already has `path=MacDown`), and gave the new file refs `path = MacDown/Code/Utility/...` — doubling the `MacDown` path segment (`.../MacDown/MacDown/Code/Utility/MPFencedCodeBlock.m` not found). Fixed by moving the two file refs into the real pre-existing `Utility` group (bare filename, matching sibling `MPUtilities.h/.m` convention) and deleting the bogus duplicate group (kept the redundant `Code` group's other child, `View`, since it holds genuine already-working `MPTerminalPanelController.swift`/`MPTerminalTheme.swift` from earlier sessions — do not delete that).
- Also fixed a cosmetic-only side effect of the same gem `project.save`: it mangled 3 pre-existing SwiftTerm SPM dependency comments (`/* SwiftTerm */` etc. → generic type-name placeholders). Restored via `sed`, non-functional.
- Rewrote `-(IBAction)runFenceAtCursor:(id)sender` in `MPDocument.m`: now calls `[MPFencedCodeBlock blockInString:text atLocation:cursor]` instead of the old hand-rolled line-scanning regex. Added `MPFencedCodeBlockIsProperlyClosed()` static helper to detect and reject an unclosed fence (the utility's own semantics let it run to EOF; overridden here per Vinh's choice) by checking the last line of the block's range is genuinely all fence characters (`` ` `` or `~`, length ≥ 3, ≥ opening length).
- `MPFencedCodeBlockTests.m` (23 pre-existing tests, none written this session) passes: `xcodebuild ... -only-testing:MacDownTests/MPFencedCodeBlockTests test` → `** TEST SUCCEEDED **`.
- Bug found+fixed post-build (Vinh's first manual test after this refactor): bash fence stopped opening the terminal, beeped instead — regression from the trailing-newline case. `block.range` for a closing fence line includes its trailing `"\n"` whenever that line isn't the document's last line, so `componentsSeparatedByString:@"\n"` on the block's raw text left an **empty string** as the last element, which `MPFencedCodeBlockIsProperlyClosed` read as "no real closing fence" → always no-op. Fixed by trimming `NSCharacterSet newlineCharacterSet` off both ends of the extracted block text before splitting into lines.
- Vinh confirmed bash-fence-runs case works after that fix; skipped re-testing the other 4 cases (python no-op / plain-text no-op / unterminated no-op / tilde-fence bonus) at his explicit instruction ("skip the rest of the test, proceed") — **not independently re-verified this session**, flagged here as a known gap.

## Not started

Phase 5 remainder (any test coverage for `runFenceAtCursor:` itself, if feasible given NSDocument/AppKit coupling) — scope not yet re-clarified with Vinh since the refactor interrupted the original Phase 5 flow. gitnexus_detect_changes() not yet run this turn (pending, before next commit).
