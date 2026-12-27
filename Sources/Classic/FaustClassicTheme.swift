// FaustClassicTheme.swift

import SwiftUI

/// Sizes of the classic look. The grid look doesn't use them.
public protocol FaustClassicTheme {
    /// Kept for existing themes. The widgets never used it.
    var font: Font { get }

    /// label & numbox size. widget size is usually 1..2 x labelSize
    var labelSize: CGFloat { get }

    /// size of the slider component in hslider/vslider
    var sliderSize: CGFloat { get }

    var padding: CGFloat { get }
    var groupSpacing: CGFloat { get }
}

public extension FaustClassicTheme {
    var font: Font { Font.title }
    var labelSize: CGFloat { 25 }
    var sliderSize: CGFloat { 200 }
    var padding: CGFloat { 5 }
    var groupSpacing: CGFloat { 3 }
}

/// Default colors of the versions before 0.0.7
struct FaustClassicDefaultTheme: FaustWidgetTheme {
    let numboxTextColor: Color = .white
    let numboxBackgroundColor: Color = .gray
    let cornerRadius: CGFloat = 5
}

@available(*, deprecated, message: "Use isKnob, isLed, isNumerical and choices of FaustUI")
public enum FaustUIDerivedType {
    case hdbbargraph, vdbbargraph, knob, menu, radio, led, numerical
}
