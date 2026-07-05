//
//  MPTerminalTheme.swift
//  MacDown
//
//  Created for the terminal-pane feature on 2026-07-05.
//

import AppKit
import SwiftTerm

private extension NSColor {
    convenience init(hex: UInt32) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }
}

private extension SwiftTerm.Color {
    // SwiftTerm.Color's public initializer takes 16-bit components
    // (0...65535); scale up from 8-bit hex by 257 (255 * 257 == 65535).
    convenience init(hex: UInt32) {
        let r = UInt16((hex >> 16) & 0xFF) * 257
        let g = UInt16((hex >> 8) & 0xFF) * 257
        let b = UInt16(hex & 0xFF) * 257
        self.init(red: r, green: g, blue: b)
    }
}

/// A named terminal color scheme: background/foreground/cursor plus the
/// 16-color ANSI palette (indices 0-7 normal, 8-15 bright).
@objc(MPTerminalTheme)
public class MPTerminalTheme: NSObject {

    @objc public let name: String
    @objc public let background: NSColor
    @objc public let foreground: NSColor
    @objc public let cursor: NSColor
    public let ansiColors: [SwiftTerm.Color]

    private init(name: String, background: UInt32, foreground: UInt32,
                 cursor: UInt32, ansi: [UInt32]) {
        precondition(ansi.count == 16, "ANSI palette must have exactly 16 colors")
        self.name = name
        self.background = NSColor(hex: background)
        self.foreground = NSColor(hex: foreground)
        self.cursor = NSColor(hex: cursor)
        self.ansiColors = ansi.map { SwiftTerm.Color(hex: $0) }
    }

    /// Cream/light theme matching btop's "paper" theme background, with an
    /// ANSI-role-correct palette (unlike vim-oriented "papercolor" ports).
    @objc public static let paper = MPTerminalTheme(
        name: "Paper",
        background: 0xF2EEDE,
        foreground: 0x3A3A3A,
        cursor: 0xCC3E28,
        ansi: [
            0x4B4540, 0xC1392B, 0x4B7A3D, 0xB08800,
            0x2B6CA3, 0x8E4A8E, 0x2E8B8B, 0xC9C4B4,
            0x8A8477, 0xD9483A, 0x5F9950, 0xC9A227,
            0x3A85C4, 0xA85FA8, 0x3FA6A6, 0xEDE9DA,
        ])

    /// Standard dark theme (Tango Desktop Project palette).
    @objc public static let dark = MPTerminalTheme(
        name: "Dark",
        background: 0x2E3436,
        foreground: 0xD3D7CF,
        cursor: 0xEEEEEC,
        ansi: [
            0x2E3436, 0xCC0000, 0x4E9A06, 0xC4A000,
            0x3465A4, 0x75507B, 0x06989A, 0xD3D7CF,
            0x555753, 0xEF2929, 0x8AE234, 0xFCE94F,
            0x729FCF, 0xAD7FA8, 0x34E2E2, 0xEEEEEC,
        ])

    @objc public static let allThemes: [MPTerminalTheme] = [.paper, .dark]

    @objc public static func theme(named name: String) -> MPTerminalTheme {
        return allThemes.first { $0.name == name } ?? .paper
    }
}
