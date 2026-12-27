// FaustUIChoices.swift
// Options of [style:menu{'Noise':0;'Sawtooth':1}] and [style:radio{...}]

import Foundation

public struct FaustUIChoice: Equatable {
    public let label: String
    public let value: Double

    public init(label: String, value: Double) {
        self.label = label
        self.value = value
    }
}

public struct FaustUIChoices: Equatable {
    public enum Kind: String {
        case menu, radio
    }

    public let kind: Kind
    public let items: [FaustUIChoice]

    public init(kind: Kind, items: [FaustUIChoice]) {
        self.kind = kind
        self.items = items
    }

    /// Reads the value of a `style` entry. Returns nil for other styles and for malformed lists,
    /// so the item falls back to its standard widget.
    public init?(style: String) {
        let text = style.trimmingCharacters(in: .whitespaces)
        guard let open = text.firstIndex(of: "{"), text.hasSuffix("}") else { return nil }

        let name = text[..<open].trimmingCharacters(in: .whitespaces)
        guard let kind = Kind(rawValue: name) else { return nil }

        let list = text[text.index(after: open)...].dropLast()
        guard let items = FaustUIChoices.parse(list) else { return nil }
        self.init(kind: kind, items: items)
    }

    /// The `style` entry these choices were read from
    var styleText: String {
        let list = items.map { "'\($0.label)':\($0.value)" }.joined(separator: ";")
        return "\(kind.rawValue){\(list)}"
    }

    /// Index of the option closest to a value
    func index(for value: Double) -> Int {
        var best = 0
        for i in items.indices where abs(items[i].value - value) < abs(items[best].value - value) {
            best = i
        }
        return best
    }

    /// Labels are quoted, so they may contain ':' and ';'
    private static func parse(_ list: Substring) -> [FaustUIChoice]? {
        var items: [FaustUIChoice] = []
        var rest = trimStart(list)

        while !rest.isEmpty {
            guard rest.first == "'" else { return nil }
            rest = rest.dropFirst()
            guard let quote = rest.firstIndex(of: "'") else { return nil }
            let label = String(rest[..<quote])

            rest = trimStart(rest[rest.index(after: quote)...])
            guard rest.first == ":" else { return nil }
            rest = rest.dropFirst()

            let end = rest.firstIndex(of: ";") ?? rest.endIndex
            let number = rest[..<end].trimmingCharacters(in: .whitespaces)
            guard let value = Double(number), value.isFinite else { return nil }
            items.append(FaustUIChoice(label: label, value: value))

            rest = trimStart(rest[end...].dropFirst())
        }
        return items.isEmpty ? nil : items
    }

    private static func trimStart(_ text: Substring) -> Substring {
        text.drop(while: { $0.isWhitespace })
    }
}
