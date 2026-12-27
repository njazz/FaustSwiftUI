//
//  FaustUITheme.swift
//  FaustSwiftUI
//
//  Created by alex on 28/03/2025.
//

import SwiftUI

/// Every property has a default, so a theme only needs to define what it changes.
/// CLASSIC: `FaustClassicTheme` adds the sizes of the classic look.
public protocol FaustWidgetTheme: FaustClassicTheme {
    var accentColor: Color { get }
    var trackColor: Color { get }
    var meterColor: Color { get }
    var numboxTextColor: Color { get }
    var numboxBackgroundColor: Color { get }
    var groupBackgroundColor: Color { get }
    var groupBorderColor: Color { get }

    var cornerRadius: CGFloat { get }
}

public extension FaustWidgetTheme {
    var accentColor: Color { Color.accentColor }
    var trackColor: Color { Color.gray.opacity(0.3) }
    var meterColor: Color { Color.green }
    var numboxTextColor: Color { Color.primary }
    var numboxBackgroundColor: Color { Color.gray.opacity(0.25) }
    var groupBackgroundColor: Color { Color.gray.opacity(0.1) }
    var groupBorderColor: Color { Color.gray.opacity(0.35) }

    var cornerRadius: CGFloat { 4 }
}

public class DefaultTheme: FaustWidgetTheme {
    public init() {}

    public var accentColor: Color = .accentColor
    public var trackColor: Color = .gray.opacity(0.3)
    public var meterColor: Color = .green
    public var numboxTextColor: Color = .primary
    public var numboxBackgroundColor: Color = .gray.opacity(0.25)
    public var groupBackgroundColor: Color = .gray.opacity(0.1)
    public var groupBorderColor: Color = .gray.opacity(0.35)

    public var cornerRadius: CGFloat = 4
}

public extension View {
    /// Theme of all `FaustUIView`s inside this view
    func faustTheme(_ theme: FaustWidgetTheme) -> some View {
        environment(\.faustCustomTheme, theme)
    }
}

// MARK: - Environment

private struct FaustCustomThemeKey: EnvironmentKey {
    static let defaultValue: FaustWidgetTheme? = nil
}

private struct FaustActiveThemeKey: EnvironmentKey {
    static let defaultValue: FaustWidgetTheme = DefaultTheme()
}

extension EnvironmentValues {
    /// Set by the app; nil means the default theme of the look
    var faustCustomTheme: FaustWidgetTheme? {
        get { self[FaustCustomThemeKey.self] }
        set { self[FaustCustomThemeKey.self] = newValue }
    }

    /// Read by the widgets
    var faustActiveTheme: FaustWidgetTheme {
        get { self[FaustActiveThemeKey.self] }
        set { self[FaustActiveThemeKey.self] = newValue }
    }
}
