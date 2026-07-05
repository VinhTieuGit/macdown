# MacDown Terminal Pane — Design Spec

Date: 2026-07-05 · Approved by Vinh (brainstorming session, Fable). Implementation plan: `../../../../PLAN.md` (project root, outside this repo).

## What

A living terminal pane inside MacDown: real PTY shell docked at the bottom of each document window, plus a one-keystroke bridge that runs the fenced code block under the editor cursor.

## Requirements

1. Real terminal: user's `$SHELL` as a login shell on a PTY, full VT100/ANSI rendering (vim/ssh must work), cwd = the document's folder (`~` for unsaved docs).
2. Per document window; hidden by default; toggled with Cmd+` ("Toggle Terminal" in View menu). Shell terminates on window close — no orphan processes.
3. Cmd+Enter with cursor inside a fenced code block runs it in that terminal:
   - `sh`/`bash`/`zsh` fences: body pasted raw + newline.
   - `python` → `python3 -u`, `js`/`javascript` → `node`: body written to a temp file, `interpreter '<path>'` fed to the PTY.
   - No fence at cursor or unmapped language: beep, nothing sent.
   - Terminal auto-shows if hidden.
4. Manual typing in the pane always works — the bridge is additive, not modal.

## Architecture

- **Engine:** SwiftTerm (SPM) — first Swift in this ObjC project; exposed to ObjC through an `@objc` wrapper.
- **`MPTerminalPanelController`** (new, Swift): owns `LocalProcessTerminalView`; API `start(inDirectory:)`, `feed(command:)`, `terminate()`, `view`. Handles process-exit banner + relaunch-on-next-show.
- **`MPFencedCodeBlock`** (new, ObjC, pure function): text + cursor location → `{language, body, found}`. Handles ``` and ~~~ fences. Unit-tested in MacDownTests.
- **`MPDocument`** (edit): lazy terminal controller, `toggleTerminal:`, `runCodeBlock:`, teardown on close. Editor|preview split wrapped in an outer vertical NSSplitView (programmatic wrap preferred over XIB surgery).

## Error handling

Shell exit → "[process exited]" banner, relaunch on next toggle. Missing interpreter → shell's own `command not found` output (terminal is the error surface). Key-equivalent collisions (Cmd+Enter, Cmd+`) → fallbacks Cmd+Shift+Enter / Cmd+Opt+T.

## Acceptance test (manual)

Build → open .md containing a ```python fence with `print(1+1)` → Cmd+` shows prompt in the file's directory → Cmd+Enter inside the block prints `2` → `vim` renders and exits cleanly → closing the window leaves no shell in `ps`.

## Out of scope

Run-buttons in preview · capturing output back into markdown · Jupyter/kernels · language-map prefs UI · app sandboxing · upstream PR.

## Known risks

Deployment-target bump required for SwiftTerm (verify exact floor); pbxproj SPM edit may be done via Xcode GUI; legacy WebView deprecation noise is pre-existing and out of scope.
