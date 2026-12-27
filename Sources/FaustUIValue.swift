// FaustUIValue.swift
// Value helpers shared by the widgets

import Foundation

enum FaustUIValue {
    /// A range from two limits in any order
    static func range(_ a: Double, _ b: Double) -> ClosedRange<Double> {
        Swift.min(a, b) ... Swift.max(a, b)
    }

    /// 0...1 position of a value in its range
    static func normalized(_ value: Double, in range: ClosedRange<Double>, scale: FaustUIScale = .linear) -> Double {
        let low = range.lowerBound
        let high = range.upperBound
        guard high > low, value.isFinite else { return 0 }
        let clamped = Swift.min(Swift.max(value, low), high)

        let position: Double
        switch usable(scale, in: range) {
        case .linear:
            position = (clamped - low) / (high - low)
        case .log:
            position = Foundation.log(clamped / low) / Foundation.log(high / low)
        case .exp:
            // (e^v - e^low) / (e^high - e^low), divided by e^high so it can't overflow
            let bottom = Foundation.exp(low - high)
            position = (Foundation.exp(clamped - high) - bottom) / (1 - bottom)
        }
        return Swift.min(Swift.max(position, 0), 1)
    }

    /// Clamps to the range and snaps to steps counted from the minimum
    static func quantized(_ value: Double, in range: ClosedRange<Double>, step: Double) -> Double {
        let clamped = Swift.min(Swift.max(value, range.lowerBound), range.upperBound)
        guard step > 0 else { return clamped }
        let snapped = range.lowerBound + ((clamped - range.lowerBound) / step).rounded() * step
        return Swift.min(snapped, range.upperBound)
    }

    /// Value at a 0...1 position, the inverse of `normalized`
    static func value(at position: Double, in range: ClosedRange<Double>, step: Double, scale: FaustUIScale = .linear) -> Double {
        let low = range.lowerBound
        let high = range.upperBound
        guard high > low, position > 0 else { return low }
        guard position < 1 else { return high }

        let value: Double
        switch usable(scale, in: range) {
        case .linear:
            value = low + position * (high - low)
        case .log:
            value = low * Foundation.pow(high / low, position)
        case .exp:
            let bottom = Foundation.exp(low - high)
            value = high + Foundation.log(bottom + position * (1 - bottom))
        }
        return quantized(value, in: range, step: step)
    }

    /// A logarithm needs a range above zero, and very small exponential ranges are linear anyway
    private static func usable(_ scale: FaustUIScale, in range: ClosedRange<Double>) -> FaustUIScale {
        switch scale {
        case .linear: return .linear
        case .log: return range.lowerBound > 0 ? .log : .linear
        case .exp: return range.upperBound - range.lowerBound > 1e-6 ? .exp : .linear
        }
    }

    /// Up to three decimals without trailing zeros, as in the JS UI
    static func text(_ value: Double) -> String {
        guard value.isFinite else { return "–" }
        var text = String(format: "%.3f", value)
        while text.hasSuffix("0") { text.removeLast() }
        if text.hasSuffix(".") { text.removeLast() }
        return text == "-0" ? "0" : text
    }

    /// Adds a unit to a formatted value or a label
    static func text(_ text: String, unit: String?) -> String {
        guard let unit = unit, !unit.isEmpty else { return text }
        return text + " " + unit
    }

    /// Accepts "-1.5" and "-1,5"
    static func parse(_ text: String) -> Double? {
        let value = Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
        return value?.isFinite == true ? value : nil
    }
}
