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

## 2026-07-06 — Phase 4 (fence extraction + Cmd+Enter) implemented

- Vinh: "do phase 4". PLAN.md only had one-line label — clarified via AskUserQuestion: cursor-in-fence trigger, shell-like-only language filter (bash/sh/zsh/shell), auto-open terminal if closed. Plan drafted + approved (`~/.claude/plans/mellow-beaming-conway.md`, overwrote completed E1 plan at same path).
- Implemented `runFenceAtCursor:` in `MPDocument.m` (upward/downward fence-boundary scan from cursor line, language-tag validation, join interior lines, auto-open + feed to terminal) + "Run Code Block" menu item in `MainMenu.xib` (Cmd+Return).
- Build failed once: `MPTerminalPanelController.feed(command:)` bridged to ObjC as `feedWithCommand:`, not `feed:` (Swift param-label bridging — same bug class as E1's `applyFontWithNamed:size:`). Fixed via explicit `@objc(feed:)`. `** BUILD SUCCEEDED **`.
- Vinh's first test: menu item missing from View menu, Cmd+Return on selected text deleted it and inserted a newline instead (default AppKit editing behavior, not our code). Diagnosed: stale already-running process predated this build. Confirmed fresh binary was correct via `strings` on the compiled `MainMenu.nib` (found "Run Code Block" + `runFenceAtCursor:` present). Fully quit + relaunched fresh `.app` — item appeared, feature worked.
- Vinh confirmed all 5 plan verification steps pass (bash fence runs+prints; python/plain-text/unterminated-fence all no-op, no crash).
- No commit made yet this session for Phase 4 — gitnexus_detect_changes() not yet run.

## 2026-07-06 — Phase 4.5: refactor onto pre-existing MPFencedCodeBlock utility

- "do phase 5" led to discovering `MacDown/Code/Utility/MPFencedCodeBlock.{h,m}` + `MacDownTests/MPFencedCodeBlockTests.m`, committed in `32fefe0` (predates this branch's other 4 commits), never wired into Xcode build targets, and unknown to me when Phase 4 was implemented with a duplicate hand-rolled scanner. Also corrected a prior-session factual error: the branch has 5 commits, not 2 as I'd previously claimed.
- Vinh (AskUserQuestion): refactor to use it; keep "no-op on unterminated fence" (overriding the utility's own "runs to EOF" semantics).
- Wired the 3 files into `MacDown`/`MacDownTests` targets via the `xcodeproj` Ruby gem. Bug: gem's `find_subpath` created a redundant `Code > Utility` group double-prefixing the path (`MacDown/MacDown/Code/Utility/...` not found) — fixed by reusing the real pre-existing `Utility` group instead. Also fixed a cosmetic-only comment-mangling side effect on unrelated SwiftTerm SPM entries (same gem `project.save` behavior).
- Rewrote `runFenceAtCursor:` to call `MPFencedCodeBlock blockInString:atLocation:`; added `MPFencedCodeBlockIsProperlyClosed()` to reject unclosed fences.
- `** BUILD SUCCEEDED **`; `MPFencedCodeBlockTests` 23/23 passed.
- Regression found+fixed on Vinh's first retest: bash fence stopped working (beep only, no terminal). Root cause: closing fence line's range includes its trailing `\n` when not the doc's last line, leaving an empty trailing element after `componentsSeparatedByString:@"\n"`, which broke the closed-fence check. Fixed by trimming newlines off the block text before splitting.
- Vinh confirmed bash fence works again; explicitly skipped re-testing python/plain-text/unterminated/tilde cases ("skip the rest of the test, proceed") — not independently re-verified this session.
- No commit yet — gitnexus_detect_changes() pending before commit ask.
