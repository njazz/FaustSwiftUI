// FaustUIWidgets.swift
// Every widget fills the frame given by FaustUILayout. Inner sizes follow the grid unit.

import SwiftUI

// MARK: - Shared parts

struct FaustLabel: View {
    let text: String
    var alignment: Alignment = .center
    @Environment(\.faustGrid) private var grid

    var body: some View {
        Text(text)
            .font(.system(size: grid * 0.25, weight: .medium))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: alignment)
            .frame(height: grid * 0.3)
    }
}

struct FaustNumberBox: View {
    let value: Double
    var unit: String? = nil
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        Text(FaustUIValue.text(FaustUIValue.text(value), unit: unit))
            .font(.system(size: grid * 0.25).monospacedDigit())
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity)
            .frame(height: grid * 0.4)
            .foregroundColor(theme.numboxTextColor)
            .background(theme.numboxBackgroundColor)
            .cornerRadius(theme.cornerRadius)
    }
}

/// Slider track with a handle. Clicking or dragging anywhere on it sets the value, a double click resets it.
private struct FaustSliderTrack: View {
    let isVertical: Bool
    let range: ClosedRange<Double>
    let step: Double
    let defaultValue: Double
    let scale: FaustUIScale
    @Binding var value: Double

    @State private var isDragging = false
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        GeometryReader { geo in
            let length = isVertical ? geo.size.height : geo.size.width
            let across = isVertical ? geo.size.width : geo.size.height
            let trackWidth = grid * 0.2
            let handleLength = grid * 0.3
            let handleWidth = min(across, grid * 0.5)
            let travel = max(length - handleLength, 1)
            let position = CGFloat(FaustUIValue.normalized(value, in: range, scale: scale))
            let center = (isVertical ? 1 - position : position) * travel + handleLength / 2
            let shape = RoundedRectangle(cornerRadius: theme.cornerRadius)

            ZStack {
                shape
                    .fill(theme.trackColor)
                    .frame(width: isVertical ? trackWidth : length, height: isVertical ? length : trackWidth)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)

                shape
                    .fill(isDragging ? theme.accentColor : Color.primary.opacity(0.2))
                    .overlay(shape.stroke(theme.accentColor, lineWidth: 1.5))
                    .frame(width: isVertical ? handleWidth : handleLength, height: isVertical ? handleLength : handleWidth)
                    .position(x: isVertical ? geo.size.width / 2 : center, y: isVertical ? center : geo.size.height / 2)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        isDragging = true
                        let location = isVertical ? gesture.location.y : gesture.location.x
                        let along = min(max((location - handleLength / 2) / travel, 0), 1)
                        value = FaustUIValue.value(at: Double(isVertical ? 1 - along : along), in: range, step: step, scale: scale)
                    }
                    .onEnded { _ in isDragging = false }
            )
            .simultaneousGesture(TapGesture(count: 2).onEnded { value = defaultValue })
        }
    }
}

// MARK: -

public struct FaustCheckbox: View {
    public let label: String
    public let address: String
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid

    public init(label: String, address: String, value: Binding<Double>) {
        self.label = label
        self.address = address
        _value = value
    }

    public var body: some View {
        Toggle(isOn: Binding(
            get: { value > 0.5 },
            set: { value = $0 ? 1.0 : 0.0 }
        )) {
            Text(label)
                .font(.system(size: grid * 0.28))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: -

/// Holds 1 while pressed and 0 otherwise, so gates and envelopes sustain
public struct FaustButton: View {
    public let label: String
    public let address: String
    @Binding var value: Double

    @State private var isPressed = false
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    public init(label: String, address: String, value: Binding<Double>) {
        self.label = label
        self.address = address
        _value = value
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: theme.cornerRadius)

        Text(label)
            .font(.system(size: grid * 0.28))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundColor(isPressed ? .white : .primary)
            .background(shape.fill(isPressed ? theme.accentColor : theme.trackColor))
            .overlay(shape.stroke(theme.groupBorderColor, lineWidth: 1))
            .contentShape(shape)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in set(pressed: true) }
                    .onEnded { _ in set(pressed: false) }
            )
            .onDisappear { set(pressed: false) }
            .padding(2)
            .accessibilityAddTraits(.isButton)
    }

    private func set(pressed: Bool) {
        guard pressed != isPressed else { return }
        isPressed = pressed
        value = pressed ? 1.0 : 0.0
    }
}

// MARK: -

public struct FaustVBargraph: View {
    public let label: String
    public let address: String
    public let range: ClosedRange<Double>
    public let unit: String?
    public let scale: FaustUIScale
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    public var min: Double { range.lowerBound }
    public var max: Double { range.upperBound }

    public init(label: String, address: String, range: ClosedRange<Double>,
                unit: String? = nil, scale: FaustUIScale = .linear, value: Binding<Double>) {
        self.label = label
        self.address = address
        self.range = range
        self.unit = unit
        self.scale = scale
        _value = value
    }

    /// Same as the initializer with `range`. The limits may be in any order.
    public init(label: String, address: String, min: Double, max: Double,
                unit: String? = nil, scale: FaustUIScale = .linear, value: Binding<Double>) {
        self.init(label: label, address: address, range: FaustUIValue.range(min, max),
                  unit: unit, scale: scale, value: value)
    }

    public var body: some View {
        FaustMeterValue(value: $value) { level in
            VStack(spacing: 4) {
                FaustLabel(text: label)
                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        Rectangle().fill(theme.trackColor)
                        Rectangle().fill(theme.meterColor)
                            .frame(height: geo.size.height * CGFloat(FaustUIValue.normalized(level, in: range, scale: scale)))
                    }
                    .cornerRadius(theme.cornerRadius)
                }
                .frame(width: grid * 0.3)
                FaustNumberBox(value: level, unit: unit)
            }
            .padding(2)
        }
    }
}

// MARK: -

public struct FaustHBargraph: View {
    public let label: String
    public let address: String
    public let range: ClosedRange<Double>
    public let unit: String?
    public let scale: FaustUIScale
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    public var min: Double { range.lowerBound }
    public var max: Double { range.upperBound }

    public init(label: String, address: String, range: ClosedRange<Double>,
                unit: String? = nil, scale: FaustUIScale = .linear, value: Binding<Double>) {
        self.label = label
        self.address = address
        self.range = range
        self.unit = unit
        self.scale = scale
        _value = value
    }

    /// Same as the initializer with `range`. The limits may be in any order.
    public init(label: String, address: String, min: Double, max: Double,
                unit: String? = nil, scale: FaustUIScale = .linear, value: Binding<Double>) {
        self.init(label: label, address: address, range: FaustUIValue.range(min, max),
                  unit: unit, scale: scale, value: value)
    }

    public var body: some View {
        FaustMeterValue(value: $value) { level in
            VStack(spacing: 2) {
                FaustLabel(text: label)
                HStack(spacing: 5) {
                    FaustNumberBox(value: level, unit: unit)
                        .frame(width: grid)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(theme.trackColor)
                            Rectangle().fill(theme.meterColor)
                                .frame(width: geo.size.width * CGFloat(FaustUIValue.normalized(level, in: range, scale: scale)))
                        }
                        .cornerRadius(theme.cornerRadius)
                    }
                    .frame(height: grid * 0.3)
                }
                .frame(maxHeight: .infinity)
            }
            .padding(2)
        }
    }
}

// MARK: -

struct FaustNSwitch: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid

    var body: some View {
        VStack(spacing: 2) {
            FaustLabel(text: FaustUIValue.text(item.label, unit: item.unit))
            FaustNumberField(range: item.range, step: item.step ?? 0, value: $value)
                .font(.system(size: grid * 0.25).monospacedDigit())
                .multilineTextAlignment(.center)
                .frame(maxHeight: .infinity)
        }
        .padding(1)
    }
}

// MARK: -

struct FaustHSlider: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid

    var body: some View {
        VStack(spacing: 2) {
            FaustLabel(text: item.label)
            HStack(spacing: 5) {
                FaustNumberBox(value: value, unit: item.unit)
                    .frame(width: grid)
                FaustSliderTrack(isVertical: false, range: item.range, step: item.step ?? 0,
                                 defaultValue: item.defaultValue, scale: item.scale, value: $value)
            }
        }
        .padding(2)
    }
}

// MARK: -

struct FaustVSlider: View {
    let item: FaustUI
    @Binding var value: Double

    var body: some View {
        VStack(spacing: 4) {
            FaustLabel(text: item.label)
            FaustSliderTrack(isVertical: true, range: item.range, step: item.step ?? 0,
                             defaultValue: item.defaultValue, scale: item.scale, value: $value)
            FaustNumberBox(value: value, unit: item.unit)
        }
        .padding(2)
    }
}

// MARK: -

struct FaustChoiceWidget: View {
    let item: FaustUI
    let choices: FaustUIChoices
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid

    var body: some View {
        VStack(spacing: 0) {
            FaustLabel(text: item.label)
            if choices.kind == .menu {
                FaustChoiceMenu(choices: choices, value: $value)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                FaustChoiceRadio(choices: choices, rowHeight: grid * CGFloat(FaustUILayout.radioRow), value: $value)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .padding(2)
    }
}

// MARK: -

struct FaustLed: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustGrid) private var grid

    var body: some View {
        FaustMeterValue(value: $value) { level in
            VStack(spacing: 2) {
                FaustLabel(text: item.label)
                FaustLedLight(value: level, range: item.range, scale: item.scale, unit: item.unit)
                    .frame(maxWidth: .infinity, maxHeight: grid * 0.5)
            }
            .padding(2)
        }
    }
}

struct FaustNumerical: View {
    let item: FaustUI
    @Binding var value: Double

    var body: some View {
        FaustMeterValue(value: $value) { level in
            VStack(spacing: 2) {
                FaustLabel(text: item.label)
                FaustNumberBox(value: level, unit: item.unit)
            }
            .padding(2)
        }
    }
}

// MARK: -

struct FaustKnob: View {
    let item: FaustUI
    @Binding var value: Double

    /// Vertical drag for the full range, as in the JS UI
    private let dragRange: CGFloat = 100
    /// 300° sweep, leaves a 60° gap at the bottom
    private let sweep = 300.0
    private let start = 120.0

    @State private var dragStart: Double? = nil
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        VStack(spacing: 2) {
            FaustLabel(text: item.label)
            dial
            FaustNumberBox(value: value, unit: item.unit)
        }
        .padding(2)
    }

    private var dial: some View {
        GeometryReader { geo in
            let thickness = grid * 0.12
            let size = min(geo.size.width, geo.size.height)
            let radius = max((size - thickness) / 2, 1)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let position = FaustUIValue.normalized(value, in: item.range, scale: item.scale)
            let style = StrokeStyle(lineWidth: thickness, lineCap: .round)

            ZStack {
                arc(center: center, radius: radius, sweep: sweep)
                    .stroke(theme.trackColor, style: style)
                // at least 1°, so the minimum is still visible
                arc(center: center, radius: radius, sweep: max(sweep * position, 1))
                    .stroke(theme.accentColor, style: style)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 1)
                    .onChanged { gesture in
                        let from = dragStart ?? position
                        if dragStart == nil { dragStart = from }
                        let to = from - Double(gesture.translation.height / dragRange)
                        value = FaustUIValue.value(at: min(max(to, 0), 1), in: item.range, step: item.step ?? 0, scale: item.scale)
                    }
                    .onEnded { _ in dragStart = nil }
            )
            .simultaneousGesture(TapGesture(count: 2).onEnded { value = item.defaultValue })
        }
    }

    private func arc(center: CGPoint, radius: CGFloat, sweep: Double) -> Path {
        Path { path in
            path.addArc(center: center, radius: radius,
                        startAngle: .degrees(start), endAngle: .degrees(start + sweep), clockwise: false)
        }
    }
}
