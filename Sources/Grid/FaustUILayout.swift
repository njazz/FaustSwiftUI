// FaustUILayout.swift
// Grid layout, ported from the original Faust JS UI (faust-ui, src/layout).
// All sizes and offsets are in grid units.

import Foundation

public enum FaustUIWidget {
    case hslider, vslider, nentry, knob
    case button, checkbox
    case menu, radio
    case hbargraph, vbargraph, led, numerical
    case hgroup, vgroup, tgroup
}

public struct FaustLayoutNode: Identifiable {
    /// Position in the UI tree ("0.2.1"): stays the same when the JSON is decoded again
    public let id: String
    public let item: FaustUI
    public let widget: FaustUIWidget
    public internal(set) var children: [FaustLayoutNode] = []

    public internal(set) var width: Double
    public internal(set) var height: Double
    /// Offset from the parent's top left corner
    public internal(set) var x: Double = 0
    public internal(set) var y: Double = 0

    var growsHorizontally: Bool
    var growsVertically: Bool
    let isRoot: Bool
}

public enum FaustUILayout {
    static let padding = 0.2
    static let labelHeight = 0.25
    static let spacing = 0.1
    static let tabWidth = 2.0
    static let tabHeight = 1.0
    static let radioRow = 0.4

    /// Lays out a UI. The result is an unlabelled vertical group holding all items.
    public static func layout(_ ui: [FaustUI]) -> FaustLayoutNode {
        let item = FaustUI(type: .vgroup, label: "", items: ui)
        var root = node(for: item, widget: .vgroup, id: "root", isRoot: true)
        adjust(&root)
        expand(&root, dX: 0, dY: 0)
        offset(&root)
        return root
    }

    // MARK: Building

    private static func widget(for item: FaustUI) -> FaustUIWidget? {
        if item.isHidden && !item.isGroup { return nil }
        if let choices = item.choices { return choices.kind == .menu ? .menu : .radio }
        if item.isKnob { return .knob }
        if item.isLed { return .led }
        if item.isNumerical { return .numerical }
        switch item.type {
        case .hslider: return .hslider
        case .vslider: return .vslider
        case .nentry: return .nentry
        case .button: return .button
        case .checkbox: return .checkbox
        case .hbargraph: return .hbargraph
        case .vbargraph: return .vbargraph
        case .hgroup: return .hgroup
        case .vgroup: return .vgroup
        case .tgroup: return .tgroup
        }
    }

    private static func node(for item: FaustUI, widget: FaustUIWidget, id: String, isRoot: Bool = false) -> FaustLayoutNode {
        func leaf(_ width: Double, _ height: Double, h: Bool = false, v: Bool = false) -> FaustLayoutNode {
            FaustLayoutNode(id: id, item: item, widget: widget, width: width, height: height,
                            growsHorizontally: h, growsVertically: v, isRoot: false)
        }

        switch widget {
        case .hslider, .hbargraph: return leaf(5, 1, h: true)
        case .vslider, .vbargraph: return leaf(1, 5, v: true)
        case .knob: return leaf(1, 1.75)
        case .nentry, .led, .numerical: return leaf(1, 1)
        case .menu: return leaf(2, 1, h: true)
        // 2 x 2 as in the JS UI, taller when there are more than four options
        case .radio: return leaf(2, max(2, 0.4 + radioRow * Double(item.choices?.items.count ?? 0)), h: true, v: true)
        case .button, .checkbox: return leaf(2, 1, h: true)
        case .hgroup, .vgroup, .tgroup:
            let children = (item.items ?? []).enumerated().compactMap { index, child in
                self.widget(for: child).map { node(for: child, widget: $0, id: "\(id).\(index)") }
            }
            return FaustLayoutNode(
                id: id, item: item, widget: widget, children: children,
                width: padding * 2,
                height: padding * 2 + (isRoot ? 0 : labelHeight),
                growsHorizontally: children.contains(where: \.growsHorizontally),
                growsVertically: children.contains(where: \.growsVertically),
                isRoot: isRoot
            )
        }
    }

    // MARK: Passes

    /// Sizes groups to fit their children
    private static func adjust(_ node: inout FaustLayoutNode) {
        for i in node.children.indices { adjust(&node.children[i]) }
        let label = node.isRoot ? 0 : labelHeight
        let gaps = spacing * Double(node.children.count - 1)

        switch node.widget {
        case .hgroup:
            for child in node.children {
                node.width += child.width
                node.height = max(node.height, child.height + 2 * padding + label)
            }
            node.width += gaps
        case .vgroup:
            for child in node.children {
                node.width = max(node.width, child.width + 2 * padding)
                node.height += child.height
            }
            node.height += gaps
        case .tgroup:
            for child in node.children {
                node.width = max(node.width, child.width + 2 * padding)
                node.height = max(node.height, child.height + 2 * padding + labelHeight)
            }
            node.width = max(node.width, Double(node.children.count) * tabWidth)
            node.height += tabHeight
        default:
            return
        }
        if node.width < 1 { node.width += 1 }
    }

    /// Lets stretchable children use the free space of their group
    private static func expand(_ node: inout FaustLayoutNode, dX: Double, dY: Double) {
        let label = node.isRoot ? 0 : labelHeight
        let horizontal = Double(node.children.filter(\.growsHorizontally).count)
        let vertical = Double(node.children.filter(\.growsVertically).count)

        for i in node.children.indices {
            let child = node.children[i]
            var childX = 0.0
            var childY = 0.0

            switch node.widget {
            case .hgroup:
                if child.growsHorizontally { childX = dX / horizontal }
                if child.growsVertically { childY = node.height - 2 * padding - label - child.height }
            case .vgroup:
                if child.growsHorizontally { childX = node.width - 2 * padding - child.width }
                if child.growsVertically { childY = dY / vertical }
            case .tgroup:
                if child.growsHorizontally { childX = node.width - 2 * padding - child.width }
                if child.growsVertically { childY = node.height - 2 * padding - label - tabHeight - child.height }
            default:
                return
            }

            // Unlike the JS version, a tab's page grows together with its content
            node.children[i].width += childX
            node.children[i].height += childY
            expand(&node.children[i], dX: childX, dY: childY)
        }
    }

    /// Places children inside their group
    private static func offset(_ node: inout FaustLayoutNode) {
        let label = node.isRoot ? 0 : labelHeight
        var left = padding
        var top = padding + label

        for i in node.children.indices {
            let child = node.children[i]
            switch node.widget {
            case .hgroup:
                node.children[i].x = left
                node.children[i].y = top + (node.height - label - child.height) / 2 - padding
                left += child.width + spacing
            case .vgroup:
                node.children[i].x = left + (node.width - child.width) / 2 - padding
                node.children[i].y = top
                top += child.height + spacing
            case .tgroup:
                node.children[i].x = left
                node.children[i].y = top + tabHeight
            default:
                return
            }
            offset(&node.children[i])
        }
    }
}
