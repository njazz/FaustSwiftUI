// FaustClassicTests.swift
// Source compatibility with the versions before 0.0.7. These only need to compile and not crash.

import SwiftUI
import XCTest

@testable import FaustSwiftUI

/// A theme written for the old protocol
private struct OldTheme: FaustWidgetTheme {
    var accentColor: Color = .red
    var numboxTextColor: Color = .white
    var numboxBackgroundColor: Color = .gray
    var cornerRadius: CGFloat = 5
    var font: Font = .title
    var labelSize: CGFloat = 30
    var sliderSize: CGFloat = 150
    var padding: CGFloat = 5
    var groupSpacing: CGFloat = 3
}

final class FaustClassicTests: XCTestCase {
    private let ui = [FaustUI(type: .vslider, label: "Volume", address: "/volume", items: nil, initValue: 0.5, min: 0.0, max: 1.0, step: 0.01)]

    func testLookDependsOnTheGrid() {
        XCTAssertNil(FaustUIView(ui: ui, viewModel: FaustUIViewModel()).grid)
        XCTAssertEqual(FaustUIView(ui: ui, viewModel: FaustUIViewModel(), grid: 48).grid, 48)
    }

    func testOldThemeStillCompiles() {
        let theme: FaustWidgetTheme = OldTheme()
        XCTAssertEqual(theme.labelSize, 30)
        XCTAssertEqual(DefaultTheme().labelSize, 25)
        _ = FaustUIView(ui: ui, viewModel: FaustUIViewModel()).faustTheme(theme)
    }

    func testOldTypeSwitchIsExhaustive() {
        func name(_ type: FaustUIType) -> String {
            switch type {
            case .hslider, .vslider, .nentry: return "input"
            case .checkbox, .button: return "switch"
            case .vgroup, .hgroup, .tgroup: return "group"
            case .hbargraph, .vbargraph: return "output"
            }
        }
        XCTAssertEqual(name(.nentry), "input")
    }

    func testReadsTheOldInitKey() throws {
        let json = #"{"type":"hslider","label":"f","address":"/f","initValue":3,"min":0,"max":10,"step":1}"#
        XCTAssertEqual(try JSONDecoder().decode(FaustUI.self, from: Data(json.utf8)).initValue, 3)
    }
}
