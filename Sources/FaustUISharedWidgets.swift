// FaustUISharedWidgets.swift
// Parts used by both looks

import SwiftUI

/// Follows a value the DSP writes on its own, such as a bargraph level
struct FaustMeterValue<Content: View>: View {
    @Binding var value: Double
    @ViewBuilder let content: (Double) -> Content

    @State private var shown: Double? = nil
    @State private var clock = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common).autoconnect()

    var body: some View {
        content(shown ?? value)
            .onReceive(clock) { _ in
                let current = value
                if shown != current { shown = current }
            }
    }
}

/// Text field that keeps the typed text until editing ends
struct FaustNumberField: View {
    let range: ClosedRange<Double>
    let step: Double
    @Binding var value: Double

    @State private var text = ""
    @State private var isEditing = false

    var body: some View {
        TextField(
            "",
            text: Binding(
                get: { isEditing ? text : FaustUIValue.text(value) },
                set: { text = $0 }
            ),
            onEditingChanged: { editing in
                if editing { text = FaustUIValue.text(value) } else { commit() }
                isEditing = editing
            },
            onCommit: commit
        )
        .textFieldStyle(RoundedBorderTextFieldStyle())
    }

    private func commit() {
        guard isEditing, let number = FaustUIValue.parse(text) else { return }
        value = FaustUIValue.quantized(number, in: range, step: step)
    }
}

/// `[style:menu{...}]`
struct FaustChoiceMenu: View {
    let choices: FaustUIChoices
    @Binding var value: Double

    var body: some View {
        Picker("", selection: Binding<Int>(
            get: { choices.index(for: value) },
            set: { value = choices.items[$0].value }
        )) {
            ForEach(choices.items.indices, id: \.self) { index in
                Text(choices.items[index].label).tag(index)
            }
        }
        .pickerStyle(MenuPickerStyle())
        .labelsHidden()
    }
}

/// `[style:radio{...}]`
struct FaustChoiceRadio: View {
    let choices: FaustUIChoices
    let rowHeight: CGFloat
    @Binding var value: Double
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(choices.items.indices, id: \.self) { index in
                row(index)
            }
        }
    }

    private func row(_ index: Int) -> some View {
        let isSelected = choices.index(for: value) == index
        let size = rowHeight * 0.55
        return HStack(spacing: rowHeight * 0.3) {
            ZStack {
                Circle().stroke(theme.accentColor, lineWidth: 1.5)
                if isSelected {
                    Circle().fill(theme.accentColor).padding(size * 0.25)
                }
            }
            .frame(width: size, height: size)
            Text(choices.items[index].label)
                .font(.system(size: rowHeight * 0.65))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: rowHeight)
        .contentShape(Rectangle())
        .onTapGesture { value = choices.items[index].value }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

/// `[style:led]`: brighter with the level. With the unit dB the color also shows how hot the signal is, as in the JS UI.
struct FaustLedLight: View {
    let value: Double
    let range: ClosedRange<Double>
    let scale: FaustUIScale
    let unit: String?
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        ZStack {
            Circle().fill(theme.trackColor)
            Circle().fill(color).opacity(FaustUIValue.normalized(value, in: range, scale: scale))
            Circle().stroke(theme.groupBorderColor, lineWidth: 1)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var color: Color {
        guard unit?.lowercased() == "db" else { return theme.meterColor }
        if value >= 0 { return .red }
        if value >= -3 { return .orange }
        if value >= -6 { return .yellow }
        return theme.meterColor
    }
}
