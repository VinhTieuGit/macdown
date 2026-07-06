//
//  MPTerminalPanelController.swift
//  MacDown
//
//  Created for the terminal-pane feature on 2026-07-05.
//
//  First Swift file in the project. ObjC callers import "MacDown-Swift.h".
//  Every SwiftTerm symbol used here was checked against v1.13.0 source
//  (Mac/MacLocalTerminalView.swift, Apple/AppleTerminalView.swift,
//  LocalProcess.swift) — see docs/superpowers/specs/ for the feature spec.
//

import AppKit
import SwiftTerm

/// Owns one shell running in a SwiftTerm PTY view, for embedding at the
/// bottom of a document window. The shell is started lazily and relaunched
/// on demand after it exits.
@objc(MPTerminalPanelController)
public class MPTerminalPanelController: NSObject {

    private let terminalView: LocalProcessTerminalView
    private var isRunning = false

    /// Directory the next launched shell starts in.
    @objc public var workingDirectory: String

    /// The view to embed. Sized by its superview/split constraints.
    @objc public var view: NSView { return terminalView }

    @objc public init(workingDirectory: String) {
        self.workingDirectory = workingDirectory
        self.terminalView = LocalProcessTerminalView(
            frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        super.init()
        terminalView.processDelegate = self
        terminalView.translatesAutoresizingMaskIntoConstraints = false
    }

    /// Sets the terminal's font. A Nerd Font is preferred so Powerline /
    /// prompt-theme glyphs (p10k, oh-my-zsh) render instead of missing-glyph
    /// boxes. Unknown font names are ignored, leaving SwiftTerm's default.
    @objc(applyFontNamed:size:) public func applyFont(named name: String, size: CGFloat = 12) {
        if let font = NSFont(name: name, size: size) {
            terminalView.font = font
        }
    }

    /// Applies a named color theme (background/foreground/cursor/ANSI-16).
    /// Unknown names fall back to the "Paper" default (see MPTerminalTheme).
    @objc(applyThemeNamed:) public func applyTheme(named name: String) {
        let theme = MPTerminalTheme.theme(named: name)
        terminalView.nativeBackgroundColor = theme.background
        terminalView.nativeForegroundColor = theme.foreground
        terminalView.caretColor = theme.cursor
        terminalView.installColors(theme.ansiColors)
    }

    /// Launches the user's login shell in the PTY if none is running.
    @objc public func startIfNeeded() {
        guard !isRunning else { return }

        let shell = ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"
        var environment = ProcessInfo.processInfo.environment
        environment["TERM"] = "xterm-256color"
        environment["COLORTERM"] = "truecolor"
        environment["LANG"] = environment["LANG"] ?? "en_US.UTF-8"
        let environmentList = environment.map { "\($0.key)=\($0.value)" }

        // argv[0] of "-zsh" marks the shell as a login shell.
        let loginName = "-" + (shell as NSString).lastPathComponent
        terminalView.startProcess(executable: shell,
                                  args: [],
                                  environment: environmentList,
                                  execName: loginName,
                                  currentDirectory: workingDirectory)
        isRunning = true
    }

    /// Types `command` into the shell followed by a newline, launching the
    /// shell first if needed.
    @objc(feed:) public func feed(command: String) {
        startIfNeeded()
        terminalView.send(txt: command + "\n")
    }

    @objc public func terminate() {
        guard isRunning else { return }
        terminalView.terminate()
        isRunning = false
    }

    @objc public func makeFirstResponder(in window: NSWindow) {
        window.makeFirstResponder(terminalView)
    }
}


extension MPTerminalPanelController: LocalProcessTerminalViewDelegate {

    public func sizeChanged(source: LocalProcessTerminalView,
                            newCols: Int, newRows: Int) {
        // Layout is constraint-driven; nothing to do.
    }

    public func setTerminalTitle(source: LocalProcessTerminalView,
                                 title: String) {
        // Document windows keep their document title.
    }

    public func hostCurrentDirectoryUpdate(source: TerminalView,
                                           directory: String?) {
        if let directory = directory {
            workingDirectory = directory
        }
    }

    public func processTerminated(source: TerminalView, exitCode: Int32?) {
        isRunning = false
        let status = exitCode.map(String.init) ?? "?"
        terminalView.feed(
            text: "\r\n[process exited (\(status)) — run a command to relaunch]\r\n")
    }
}
