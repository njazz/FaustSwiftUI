// FaustClassicView.swift
// Look of the versions before 0.0.7: SwiftUI stacks, GroupBox and TabView. See README.md in this folder.

import SwiftUI

struct FaustClassicView<ViewModelType: FaustUIValueBinding>: View {
    let ui: [FaustUI]
    @ObservedObject var viewModel: ViewModelType
    @Environment(\.faustCustomTheme) private var customTheme

    var body: some View {
        VStack(alignment: .leading) {
            ForEach(ui) { item in
                FaustClassicNode(item: item, viewModel: viewModel)
            }
        }
        .environment(\.faustActiveTheme, customTheme ?? FaustClassicDefaultTheme())
    }
}

private struct FaustClassicNode<ViewModelType: FaustUIValueBinding>: View {
    let item: FaustUI
    @ObservedObject var viewModel: ViewModelType
    @Environment(\.faustActiveTheme) private var theme

    @ViewBuilder
    var body: some View {
        if item.isGroup {
            GroupBox(label: Text(item.label).help(item.tooltip ?? item.label)) {
                group
            }
        } else if !item.isHidden {
            FaustClassicWidget(item: item, value: viewModel.binding(for: item))
                .help(item.tooltip ?? item.label)
        }
    }

    @ViewBuilder
    private var group: some View {
        let items = item.items ?? []

        switch item.type {
        case .hgroup:
            HStack(alignment: .center, spacing: theme.groupSpacing) {
                ForEach(items) { child in node(child) }
            }
        case .tgroup:
            TabView {
                ForEach(items) { child in
                    VStack {
                        Text(child.label)
                            .font(.headline)
                        node(child)
                    }
                    .tabItem { Text(child.label) }
                }
            }
        default:
            VStack(alignment: .leading, spacing: theme.groupSpacing) {
                ForEach(items) { child in node(child) }
            }
        }
    }

    /// Type-erased, because a view can't contain its own type
    private func node(_ child: FaustUI) -> AnyView {
        AnyView(FaustClassicNode(item: child, viewModel: viewModel))
    }
}

private struct FaustClassicWidget: View {
    let item: FaustUI
    @Binding var value: Double

    @ViewBuilder
    var body: some View {
        if let choices = item.choices {
            FaustClassicChoice(item: item, choices: choices, value: $value)
        } else if item.isKnob {
            FaustClassicKnob(item: item, value: $value)
        } else if item.isLed || item.isNumerical {
            FaustClassicOutput(item: item, value: $value)
        } else {
            standard
        }
    }

    @ViewBuilder
    private var standard: some View {
        switch item.type {
        case .hslider:
            FaustClassicHSlider(item: item, value: $value)
        case .vslider:
            FaustClassicVSlider(item: item, value: $value)
        case .nentry:
            FaustClassicNumberEntry(item: item, value: $value)
        case .checkbox:
            FaustClassicCheckbox(item: item, value: $value)
        case .button:
            FaustClassicButton(item: item, value: $value)
        case .hbargraph:
            FaustClassicHBargraph(item: item, value: $value)
                .frame(idealHeight: 45, maxHeight: 45)
        case .vbargraph:
            FaustClassicVBargraph(item: item, value: $value)
                .frame(idealWidth: 45, maxWidth: 45)
        case .hgroup, .vgroup, .tgroup:
            EmptyView()
        }
    }
}
