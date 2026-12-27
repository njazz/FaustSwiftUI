// FaustGridView.swift
// Look of the original Faust JS UI (faust-ui): FaustUILayout computes all positions and sizes

import SwiftUI

struct FaustGridView<ViewModelType: FaustUIValueBinding>: View {
    let grid: CGFloat
    @ObservedObject var viewModel: ViewModelType

    private let layout: FaustLayoutNode

    @Environment(\.faustCustomTheme) private var customTheme

    init(ui: [FaustUI], viewModel: ViewModelType, grid: CGFloat) {
        self.viewModel = viewModel
        self.grid = grid
        layout = FaustUILayout.layout(ui)
    }

    var body: some View {
        FaustNodeChildren(node: layout, viewModel: viewModel)
            .frame(width: CGFloat(layout.width) * grid, height: CGFloat(layout.height) * grid, alignment: .topLeading)
            .environment(\.faustActiveTheme, customTheme ?? DefaultTheme())
            .environment(\.faustGrid, grid)
    }
}

// MARK: - Layout nodes

/// Places the children of a group at their computed positions
private struct FaustNodeChildren<ViewModelType: FaustUIValueBinding>: View {
    let node: FaustLayoutNode
    @ObservedObject var viewModel: ViewModelType
    @Environment(\.faustGrid) private var grid

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(node.children) { child in
                FaustNodeView(node: child, viewModel: viewModel)
                    .offset(x: CGFloat(child.x) * grid, y: CGFloat(child.y) * grid)
            }
        }
    }
}

private struct FaustNodeView<ViewModelType: FaustUIValueBinding>: View {
    let node: FaustLayoutNode
    @ObservedObject var viewModel: ViewModelType
    @Environment(\.faustGrid) private var grid

    var body: some View {
        content
            .frame(width: CGFloat(node.width) * grid, height: CGFloat(node.height) * grid)
    }

    @ViewBuilder
    private var content: some View {
        switch node.widget {
        case .hgroup, .vgroup:
            FaustGroupBox(item: node.item) {
                AnyView(FaustNodeChildren(node: node, viewModel: viewModel))
            }
        case .tgroup:
            FaustTabGroup(node: node, viewModel: viewModel)
        default:
            FaustGridWidget(item: node.item, widget: node.widget, value: viewModel.binding(for: node.item))
                .help(node.item.tooltip ?? node.item.label)
        }
    }
}

private struct FaustGridWidget: View {
    let item: FaustUI
    let widget: FaustUIWidget
    @Binding var value: Double

    @ViewBuilder
    var body: some View {
        switch widget {
        case .hslider:
            FaustHSlider(item: item, value: $value)
        case .vslider:
            FaustVSlider(item: item, value: $value)
        case .knob:
            FaustKnob(item: item, value: $value)
        case .nentry:
            FaustNSwitch(item: item, value: $value)
        case .menu, .radio:
            if let choices = item.choices {
                FaustChoiceWidget(item: item, choices: choices, value: $value)
            }
        case .button:
            FaustButton(label: item.label, address: item.address ?? "", value: $value)
        case .checkbox:
            FaustCheckbox(label: item.label, address: item.address ?? "", value: $value)
        case .hbargraph:
            FaustHBargraph(label: item.label, address: item.address ?? "", range: item.range,
                           unit: item.unit, scale: item.scale, value: $value)
        case .vbargraph:
            FaustVBargraph(label: item.label, address: item.address ?? "", range: item.range,
                           unit: item.unit, scale: item.scale, value: $value)
        case .led:
            FaustLed(item: item, value: $value)
        case .numerical:
            FaustNumerical(item: item, value: $value)
        case .hgroup, .vgroup, .tgroup:
            EmptyView()
        }
    }
}

// MARK: - Groups

private struct FaustGroupBox<Content: View>: View {
    let item: FaustUI
    @ViewBuilder let content: Content
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: theme.cornerRadius)
                .fill(theme.groupBackgroundColor)
            RoundedRectangle(cornerRadius: theme.cornerRadius)
                .stroke(theme.groupBorderColor, lineWidth: 1)
            FaustLabel(text: item.label, alignment: .leading)
                .help(item.tooltip ?? item.label)
                .padding(.horizontal, 4)
                .padding(.top, 3)
            content
        }
    }
}

private struct FaustTabGroup<ViewModelType: FaustUIValueBinding>: View {
    let node: FaustLayoutNode
    @ObservedObject var viewModel: ViewModelType
    @State private var selection = 0
    @Environment(\.faustGrid) private var grid
    @Environment(\.faustActiveTheme) private var theme

    private var selected: Int { min(selection, max(node.children.count - 1, 0)) }

    var body: some View {
        FaustGroupBox(item: node.item) {
            HStack(spacing: 0) {
                ForEach(Array(node.children.enumerated()), id: \.element.id) { index, child in
                    tab(index: index, item: child.item)
                }
            }
            .offset(y: CGFloat(FaustUILayout.labelHeight) * grid)

            if node.children.indices.contains(selected) {
                let page = node.children[selected]
                AnyView(FaustNodeView(node: page, viewModel: viewModel))
                    .id(page.id)
                    .offset(x: CGFloat(page.x) * grid, y: CGFloat(page.y) * grid)
            }
        }
    }

    private func tab(index: Int, item: FaustUI) -> some View {
        let isSelected = index == selected
        let shape = RoundedRectangle(cornerRadius: theme.cornerRadius)
        return Text(item.label)
            .font(.system(size: grid * 0.25))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 4)
            .frame(width: CGFloat(FaustUILayout.tabWidth) * grid - 8, height: grid - 16)
            .foregroundColor(isSelected ? .white : .primary)
            .background(shape.fill(isSelected ? theme.accentColor : theme.trackColor))
            .contentShape(shape)
            .onTapGesture { selection = index }
            .help(item.tooltip ?? item.label)
            .padding(.horizontal, 4)
            .padding(.vertical, 8)
            .accessibilityAddTraits(.isButton)
    }
}
