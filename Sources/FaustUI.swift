// FaustUI.swift
// Data model representing JSON UI nodes from Faust

import Foundation

public enum FaustUIStyle: String, Codable {
    case knob, led, numerical
}

public enum FaustUIScale: String, Codable {
    case linear, log, exp
}

public enum FaustUIType: String, Codable {
    case vslider, hslider, nentry
    case checkbox, button
    case vgroup, hgroup, tgroup
    case hbargraph, vbargraph
}

/// One `{ "key": "value" }` entry of an item's metadata.
///
/// `[style:menu{...}]` and `[style:radio{...}]` are read into `choices`. Values this package doesn't know decode as nil,
/// so the item falls back to its standard widget instead of failing the whole UI.
public struct FaustUIMeta: Codable {
    public let style: FaustUIStyle?
    public let unit: String?
    public let scale: FaustUIScale?
    public let tooltip: String?
    public let hidden: String?  /// NB "0" or "1" in json
    public let choices: FaustUIChoices?

    public init(
        style: FaustUIStyle? = nil,
        unit: String? = nil,
        scale: FaustUIScale? = nil,
        tooltip: String? = nil,
        hidden: String? = nil,
        choices: FaustUIChoices? = nil
    ) {
        self.style = style
        self.unit = unit
        self.scale = scale
        self.tooltip = tooltip
        self.hidden = hidden
        self.choices = choices
    }

    enum CodingKeys: String, CodingKey {
        case style, unit, scale, tooltip, hidden
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func string(_ key: CodingKeys) -> String? {
            (try? c.decodeIfPresent(String.self, forKey: key)) ?? nil
        }

        style = string(.style).flatMap { FaustUIStyle(rawValue: $0.trimmingCharacters(in: .whitespaces)) }
        unit = string(.unit)
        scale = string(.scale).flatMap { FaustUIScale(rawValue: $0.trimmingCharacters(in: .whitespaces)) }
        tooltip = string(.tooltip)
        hidden = string(.hidden)
        choices = string(.style).flatMap { FaustUIChoices(style: $0) }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(style?.rawValue ?? choices?.styleText, forKey: .style)
        try c.encodeIfPresent(unit, forKey: .unit)
        try c.encodeIfPresent(scale, forKey: .scale)
        try c.encodeIfPresent(tooltip, forKey: .tooltip)
        try c.encodeIfPresent(hidden, forKey: .hidden)
    }
}

public struct FaustUIJSON: Codable {
    public let ui: [FaustUI]?

    public init(ui: [FaustUI]?) { self.ui = ui }

    enum CodingKeys: String, CodingKey { case ui }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        ui = try c.decodeIfPresent([FaustUILossy].self, forKey: .ui)?.compactMap(\.item)
    }
}

/// Decodes to nil instead of throwing, so one unsupported item is skipped rather than losing its siblings.
private struct FaustUILossy: Decodable {
    let item: FaustUI?
    init(from decoder: Decoder) throws { item = try? FaustUI(from: decoder) }
}

public struct FaustUI: Codable, Identifiable {
    public let id: UUID = UUID()

    public let type: FaustUIType
    public let label: String
    public let varname: String?
    public let shortname: String?
    public let address: String?
    public let meta: [FaustUIMeta]?
    public let items: [FaustUI]?

    public let initValue: Double?
    public let min: Double?
    public let max: Double?
    public let step: Double?

    public init(
        type: FaustUIType,
        label: String,
        varname: String? = nil,
        shortname: String? = nil,
        address: String? = nil,
        meta: [FaustUIMeta]? = nil,
        items: [FaustUI]? = nil,
        initValue: Double? = nil,
        min: Double? = nil,
        max: Double? = nil,
        step: Double? = nil
    ) {
        self.type = type
        self.label = label
        self.varname = varname
        self.shortname = shortname
        self.address = address
        self.meta = meta
        self.items = items
        self.initValue = initValue
        self.min = min
        self.max = max
        self.step = step
    }

    /// Same as the initializer with `min` and `max`
    public init(
        type: FaustUIType,
        label: String,
        varname: String? = nil,
        shortname: String? = nil,
        address: String? = nil,
        meta: [FaustUIMeta]? = nil,
        items: [FaustUI]? = nil,
        initValue: Double? = nil,
        range: ClosedRange<Double>,
        step: Double? = nil
    ) {
        self.init(
            type: type, label: label, varname: varname, shortname: shortname, address: address,
            meta: meta, items: items, initValue: initValue,
            min: range.lowerBound, max: range.upperBound, step: step
        )
    }

    enum CodingKeys: String, CodingKey {
        case type, label, varname, shortname, address, meta, items, min, max, step
        case initValue = "init"
    }

    /// Written by versions before 0.0.7
    private enum OldCodingKeys: String, CodingKey {
        case initValue
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        // Older Faust versions write numbers as strings
        func number(_ key: CodingKeys) -> Double? {
            if let value = try? c.decodeIfPresent(Double.self, forKey: key) { return value }
            if let text = try? c.decodeIfPresent(String.self, forKey: key) { return Double(text) }
            return nil
        }

        type = try c.decode(FaustUIType.self, forKey: .type)
        label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
        varname = try c.decodeIfPresent(String.self, forKey: .varname)
        shortname = try c.decodeIfPresent(String.self, forKey: .shortname)
        address = try c.decodeIfPresent(String.self, forKey: .address)
        meta = try c.decodeIfPresent([FaustUIMeta].self, forKey: .meta)
        items = try c.decodeIfPresent([FaustUILossy].self, forKey: .items)?.compactMap(\.item)
        initValue = number(.initValue)
            ?? (try? decoder.container(keyedBy: OldCodingKeys.self).decode(Double.self, forKey: .initValue))
        min = number(.min)
        max = number(.max)
        step = number(.step)
    }
}

// MARK: - Derived values

public extension FaustUI {
    var isGroup: Bool { type == .vgroup || type == .hgroup || type == .tgroup }

    var isHidden: Bool { meta?.contains { $0.hidden == "1" } ?? false }

    /// `[style:knob]` applies to any numeric input: hslider, vslider and nentry
    var isKnob: Bool {
        guard isNumericInput else { return false }
        return meta?.contains { $0.style == .knob } ?? false
    }

    private var isNumericInput: Bool { type == .hslider || type == .vslider || type == .nentry }
    private var isBargraph: Bool { type == .hbargraph || type == .vbargraph }

    /// `[style:menu{...}]` or `[style:radio{...}]` of a numeric input
    var choices: FaustUIChoices? {
        guard isNumericInput else { return nil }
        return meta?.compactMap(\.choices).first
    }

    /// `[style:led]` of a bargraph
    var isLed: Bool { isBargraph && (meta?.contains { $0.style == .led } ?? false) }

    /// `[style:numerical]` of a bargraph
    var isNumerical: Bool { isBargraph && (meta?.contains { $0.style == .numerical } ?? false) }

    var unit: String? { meta?.compactMap(\.unit).first { !$0.isEmpty } }

    var tooltip: String? { meta?.compactMap(\.tooltip).first { !$0.isEmpty } }

    var scale: FaustUIScale { meta?.compactMap(\.scale).first ?? .linear }

    /// Always a valid range, whatever the DSP declares
    var range: ClosedRange<Double> {
        let low = min ?? 0
        let high = max ?? 1
        return Swift.min(low, high) ... Swift.max(low, high)
    }

    var defaultValue: Double {
        Swift.min(Swift.max(initValue ?? range.lowerBound, range.lowerBound), range.upperBound)
    }
}
