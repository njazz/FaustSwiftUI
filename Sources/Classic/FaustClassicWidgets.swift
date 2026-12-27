// FaustClassicWidgets.swift
// Widgets of the versions before 0.0.7. Sizes come from FaustClassicTheme.

import SwiftUI

// MARK: - Shared parts

private struct FaustClassicNumberBox: View {
    let value: Double
    let unit: String?
    /// In label sizes
    var maxWidth: CGFloat = 3
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        Text(FaustUIValue.text(String(format: "%.1f", value), unit: unit))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(height: theme.labelSize)
            .frame(minWidth: theme.labelSize * 2, maxWidth: theme.labelSize * maxWidth)
            .background(theme.numboxBackgroundColor)
            .foregroundColor(theme.numboxTextColor)
            .cornerRadius(theme.cornerRadius)
    }
}

/// Track with a handle. Dragging the handle sets the value, a double click resets it.
private struct FaustClassicTrack: View {
    let item: FaustUI
    let isVertical: Bool
    @Binding var value: Double

    @State private var isDragging = false
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        GeometryReader { geo in
            let length = isVertical ? geo.size.height : geo.size.width
            let across = isVertical ? geo.size.width : geo.size.height
            let trackWidth = across * 0.25
            let handleWidth = across * 0.75
            let handleLength = trackWidth * 1.5
            let travel = max(length - handleLength, 1)
            let position = CGFloat(FaustUIValue.normalized(value, in: item.range, scale: item.scale))
            let center = (isVertical ? 1 - position : position) * travel + handleLength / 2
            let shape = RoundedRectangle(cornerRadius: theme.cornerRadius)

            ZStack {
                shape
                    .fill(theme.trackColor)
                    .frame(width: isVertical ? trackWidth : length, height: isVertical ? length : trackWidth)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)

                shape
                    .fill(isDragging ? theme.accentColor : Color.primary.opacity(0.2))
                    .overlay(shape.stroke(theme.accentColor, lineWidth: isVertical ? 2 : 1.5))
                    .frame(width: isVertical ? handleWidth : handleLength, height: isVertical ? handleLength : handleWidth)
                    .position(x: isVertical ? geo.size.width / 2 : center, y: isVertical ? center : geo.size.height / 2)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                isDragging = true
                                let location = isVertical ? gesture.location.y : gesture.location.x
                                let along = min(max((location - handleLength / 2) / travel, 0), 1)
                                value = FaustUIValue.value(at: Double(isVertical ? 1 - along : along), in: item.range,
                                                           step: item.step ?? 0, scale: item.scale)
                            }
                            .onEnded { _ in isDragging = false }
                    )
            }
            .contentShape(Rectangle())
            .simultaneousGesture(TapGesture(count: 2).onEnded { value = item.defaultValue })
        }
    }
}

// MARK: - Inputs

struct FaustClassicCheckbox: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        Toggle(isOn: Binding(
            get: { value > 0.5 },
            set: { value = $0 ? 1.0 : 0.0 }
        )) {
            Text(item.label)
        }
        .padding(.horizontal, theme.padding)
        .frame(height: theme.labelSize)
    }
}

/// Sends a short pulse. The button of the grid look holds its value while pressed.
struct FaustClassicButton: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        Button(action: {
            value = 1.0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                value = 0.0
            }
        }) {
            Text(item.label)
                .padding()
                .cornerRadius(theme.cornerRadius)
                .frame(height: theme.labelSize - 2)
        }
        .frame(height: theme.labelSize)
        .padding(theme.padding)
    }
}

struct FaustClassicNumberEntry: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(FaustUIValue.text(item.label, unit: item.unit))
                .multilineTextAlignment(.center)
                .frame(height: theme.labelSize)

            FaustNumberField(range: item.range, step: item.step ?? 0, value: $value)
                .frame(height: theme.labelSize)
                .frame(minWidth: theme.labelSize * 2, maxWidth: theme.labelSize * 3)

            Spacer()
                .frame(height: theme.labelSize)
        }
        .frame(height: theme.labelSize * 3)
        .frame(minWidth: theme.labelSize * 2, maxWidth: theme.labelSize * 3)
        .padding(.horizontal, theme.padding)
    }
}

struct FaustClassicHSlider: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text(item.label)
                    .frame(height: theme.labelSize)
                FaustClassicNumberBox(value: value, unit: item.unit)
                Spacer()
                    .frame(height: theme.labelSize)
            }

            FaustClassicTrack(item: item, isVertical: false, value: $value)
                .frame(width: theme.sliderSize, height: theme.labelSize * 2)
        }
        .frame(width: theme.labelSize * 2 + theme.sliderSize, height: theme.labelSize * 3)
        .padding(.horizontal, theme.padding)
    }
}

struct FaustClassicVSlider: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        VStack(alignment: .center) {
            Text(item.label)
                .multilineTextAlignment(.center)

            FaustClassicTrack(item: item, isVertical: true, value: $value)
                .frame(width: theme.labelSize * 2, height: theme.sliderSize)

            FaustClassicNumberBox(value: value, unit: item.unit, maxWidth: 4)
                .padding(.horizontal, theme.padding)
        }
        .padding(theme.padding)
        .frame(width: theme.labelSize * 3)
    }
}

struct FaustClassicKnob: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    private let thickness: CGFloat = 12
    /// 300° sweep, leaves a 60° gap at the bottom
    private let sweep = 300.0
    private let start = 120.0

    var body: some View {
        VStack(alignment: .center) {
            Text(item.label)
                .multilineTextAlignment(.center)

            dial
                .aspectRatio(1, contentMode: .fit)

            FaustClassicNumberBox(value: value, unit: item.unit, maxWidth: 4)
                .padding(.horizontal, theme.padding)
        }
        .padding(theme.padding)
        .frame(width: theme.labelSize * 3)
    }

    private var dial: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let radius = max((size - thickness) / 2, 1)
            let height = max(geo.size.height, 1)
            let position = FaustUIValue.normalized(value, in: item.range, scale: item.scale)
            // at least 1°, so the minimum is still visible
            let end = start + max(sweep * position, 1)

            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.2))

                Path { path in
                    path.addArc(center: CGPoint(x: size / 2, y: size / 2), radius: radius,
                                startAngle: .degrees(start), endAngle: .degrees(end), clockwise: false)
                }
                .stroke(theme.accentColor, style: StrokeStyle(lineWidth: thickness, lineCap: .round))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        let along = min(max(gesture.location.y / height, 0), 1)
                        value = FaustUIValue.value(at: Double(1 - along), in: item.range,
                                                   step: item.step ?? 0, scale: item.scale)
                    }
            )
            .simultaneousGesture(TapGesture(count: 2).onEnded { value = item.defaultValue })
        }
    }
}

struct FaustClassicChoice: View {
    let item: FaustUI
    let choices: FaustUIChoices
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(item.label)
                .frame(height: theme.labelSize)
            if choices.kind == .menu {
                FaustChoiceMenu(choices: choices, value: $value)
            } else {
                FaustChoiceRadio(choices: choices, rowHeight: theme.labelSize * 0.8, value: $value)
            }
        }
        .frame(width: theme.labelSize * 5)
        .padding(theme.padding)
    }
}

// MARK: - Outputs

/// `[style:led]` and `[style:numerical]`
struct FaustClassicOutput: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        FaustMeterValue(value: $value) { level in
            VStack(alignment: .center) {
                Text(item.label)
                if item.isLed {
                    FaustLedLight(value: level, range: item.range, scale: item.scale, unit: item.unit)
                        .frame(width: theme.labelSize, height: theme.labelSize)
                } else {
                    FaustClassicNumberBox(value: level, unit: item.unit)
                }
            }
            .padding(theme.padding)
        }
    }
}

struct FaustClassicVBargraph: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        FaustMeterValue(value: $value) { level in
            VStack(alignment: .center) {
                Text(item.label)

                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        Rectangle().fill(Color.gray.opacity(0.2))
                        Rectangle().fill(theme.meterColor)
                            .frame(height: geo.size.height * CGFloat(FaustUIValue.normalized(level, in: item.range, scale: item.scale)))
                    }
                    .cornerRadius(theme.cornerRadius)
                }
                .frame(width: 12.5, height: theme.sliderSize)

                FaustClassicNumberBox(value: level, unit: item.unit)
                    .padding(.horizontal, theme.padding)
            }
            .frame(width: theme.labelSize * 2.5)
            .padding(theme.padding)
        }
    }
}

struct FaustClassicHBargraph: View {
    let item: FaustUI
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        FaustMeterValue(value: $value) { level in
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(item.label)
                        .frame(height: theme.labelSize)
                    FaustClassicNumberBox(value: level, unit: item.unit)
                    Spacer()
                        .frame(height: theme.labelSize)
                }

                VStack(alignment: .center, spacing: 0) {
                    Spacer()
                        .frame(height: theme.labelSize)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.gray.opacity(0.2))
                            Rectangle().fill(theme.meterColor)
                                .frame(width: geo.size.width * CGFloat(FaustUIValue.normalized(level, in: item.range, scale: item.scale)))
                        }
                        .cornerRadius(theme.cornerRadius)
                    }
                    .frame(height: theme.labelSize * 0.5)
                }
                .frame(width: theme.sliderSize, height: theme.labelSize * 2)
            }
            .frame(width: theme.labelSize * 2 + theme.sliderSize, height: theme.labelSize * 3)
            .padding(.horizontal, theme.padding)
        }
    }
}
