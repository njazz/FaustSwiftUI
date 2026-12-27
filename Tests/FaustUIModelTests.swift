// FaustUIModelTests.swift
// JSON decoding, value helpers and layout

import Foundation
import SwiftUI
import XCTest

@testable import FaustSwiftUI

final class FaustUIModelTests: XCTestCase {
    private func decode(_ items: String) throws -> [FaustUI] {
        try JSONDecoder().decode(FaustUIJSON.self, from: Data("{\"ui\":[\(items)]}".utf8)).ui ?? []
    }

    // MARK: Decoding

    func testReadsInitValue() throws {
        let ui = try decode(#"{"type":"hslider","label":"f","address":"/f","init":440,"min":20,"max":20000,"step":0.01}"#)
        XCTAssertEqual(ui[0].initValue, 440)
        XCTAssertEqual(ui[0].defaultValue, 440)
    }

    func testReadsNumbersWrittenAsStrings() throws {
        let ui = try decode(#"{"type":"hslider","label":"f","address":"/f","init":"0.5","min":"0","max":"1","step":"0.1"}"#)
        XCTAssertEqual(ui[0].initValue, 0.5)
        XCTAssertEqual(ui[0].range, 0 ... 1)
    }

    func testUnknownStyleKeepsTheUI() throws {
        let ui = try decode(#"""
        {"type":"nentry","label":"w","address":"/w","meta":[{"style":"new{1}"},{"midi":"ctrl 1"}],"init":0,"min":0,"max":1,"step":1},
        {"type":"button","label":"b","address":"/b"}
        """#)
        XCTAssertEqual(ui.count, 2)
        XCTAssertFalse(ui[0].isKnob)
    }

    func testUnknownItemIsSkipped() throws {
        let ui = try decode(#"{"type":"vgroup","label":"g","items":[{"type":"new","label":"x"},{"type":"button","label":"b","address":"/b"}]}"#)
        XCTAssertEqual(ui[0].items?.map(\.label), ["b"])
    }

    func testKnobAppliesToNumericEntry() throws {
        let ui = try decode(#"{"type":"nentry","label":"k","address":"/k","meta":[{"style":"knob"}],"init":0,"min":0,"max":1,"step":0.1}"#)
        XCTAssertEqual(FaustUILayout.layout(ui).children[0].widget, .knob)
    }

    // MARK: Values

    func testQuantize() {
        XCTAssertEqual(FaustUIValue.quantized(0.26, in: 0 ... 1, step: 0.1), 0.3, accuracy: 1e-9)
        XCTAssertEqual(FaustUIValue.quantized(0.4, in: 0.25 ... 1, step: 0.5), 0.25)
        XCTAssertEqual(FaustUIValue.quantized(9, in: -10 ... 5, step: 0), 5)
        XCTAssertEqual(FaustUIValue.normalized(3, in: 3 ... 3), 0)
    }

    func testText() {
        XCTAssertEqual(FaustUIValue.text(0.55), "0.55")
        XCTAssertEqual(FaustUIValue.text(440), "440")
        XCTAssertEqual(FaustUIValue.text(-0.0001), "0")
        XCTAssertEqual(FaustUIValue.parse("-1,5"), -1.5)
        XCTAssertNil(FaustUIValue.parse("nan"))
    }

    // MARK: Layout

    func testSizesMatchTheJSUI() {
        let slider = FaustUI(type: .hslider, label: "h", address: "/h", min: 0, max: 1, step: 0.1)
        let group = FaustUI(type: .hgroup, label: "g", items: [
            slider,
            FaustUI(type: .vslider, label: "v", address: "/v", min: 0, max: 1, step: 0.1),
        ])
        let layout = FaustUILayout.layout([group])
        XCTAssertEqual(layout.children[0].width, 6.5, accuracy: 1e-9)
        XCTAssertEqual(layout.children[0].height, 5.65, accuracy: 1e-9)
        XCTAssertEqual(layout.width, 6.9, accuracy: 1e-9)
        XCTAssertEqual(layout.height, 6.05, accuracy: 1e-9)
    }

    func testHiddenItemsTakeNoSpace() {
        let hidden = FaustUI(type: .hslider, label: "s", address: "/s", meta: [FaustUIMeta(hidden: "1")])
        let button = FaustUI(type: .button, label: "b", address: "/b")
        let layout = FaustUILayout.layout([hidden, button])
        XCTAssertEqual(layout.children.map(\.item.label), ["b"])
        XCTAssertEqual(layout.height, 1.4, accuracy: 1e-9)
    }

    func testIdentifiersSurviveDecodingAgain() throws {
        let json = #"{"type":"vgroup","label":"g","items":[{"type":"button","label":"b","address":"/b"}]}"#
        XCTAssertEqual(FaustUILayout.layout(try decode(json)).children[0].children[0].id,
                       FaustUILayout.layout(try decode(json)).children[0].children[0].id)
    }

    // MARK: Styles and metadata

    func testMenuAndRadio() throws {
        let ui = try decode(#"""
        {"type":"vslider","label":"m","address":"/m","meta":[{"style":"menu{'Noise':0;'Saw: 1;2':1.5}"}],"init":0,"min":0,"max":2,"step":0.5},
        {"type":"nentry","label":"r","address":"/r","meta":[{"style":"radio{'a':-1 ; 'b':2;}"}],"init":0,"min":-1,"max":2,"step":1},
        {"type":"nentry","label":"x","address":"/x","meta":[{"style":"menu{'a':}"}],"init":0,"min":0,"max":1,"step":1}
        """#)
        XCTAssertEqual(ui[0].choices, FaustUIChoices(kind: .menu, items: [
            FaustUIChoice(label: "Noise", value: 0), FaustUIChoice(label: "Saw: 1;2", value: 1.5),
        ]))
        XCTAssertEqual(ui[1].choices?.kind, .radio)
        XCTAssertEqual(ui[1].choices?.items.map(\.value), [-1, 2])
        XCTAssertEqual(FaustUILayout.layout(ui).children.map(\.widget), [.menu, .radio, .nentry])
    }

    func testChoicesSurviveEncoding() throws {
        let choices = FaustUIChoices(kind: .radio, items: [FaustUIChoice(label: "a", value: 0), FaustUIChoice(label: "b", value: 1)])
        let data = try JSONEncoder().encode(FaustUIMeta(choices: choices))
        XCTAssertEqual(try JSONDecoder().decode(FaustUIMeta.self, from: data).choices, choices)
    }

    func testClosestChoice() {
        let choices = FaustUIChoices(kind: .menu, items: [FaustUIChoice(label: "a", value: 0), FaustUIChoice(label: "b", value: 5)])
        XCTAssertEqual(choices.index(for: 1), 0)
        XCTAssertEqual(choices.index(for: 4), 1)
    }

    func testOutputStylesAndMetadata() throws {
        let ui = try decode(#"""
        {"type":"hbargraph","label":"l","address":"/l","meta":[{"style":"led"},{"unit":"dB"},{"tooltip":"Level"}],"min":-60,"max":0},
        {"type":"vbargraph","label":"n","address":"/n","meta":[{"style":"numerical"}],"min":0,"max":1},
        {"type":"hslider","label":"f","address":"/f","meta":[{"scale":"log"}],"init":440,"min":20,"max":20000,"step":1}
        """#)
        XCTAssertEqual(FaustUILayout.layout(ui).children.map(\.widget), [.led, .numerical, .hslider])
        XCTAssertEqual(ui[0].unit, "dB")
        XCTAssertEqual(ui[0].tooltip, "Level")
        XCTAssertEqual(ui[2].scale, .log)
    }

    // MARK: Scales

    func testScales() {
        XCTAssertEqual(FaustUIValue.value(at: 0.5, in: 1 ... 100, step: 0, scale: .log), 10, accuracy: 1e-9)
        XCTAssertEqual(FaustUIValue.normalized(10, in: 1 ... 100, scale: .log), 0.5, accuracy: 1e-9)
        // No logarithm of zero: linear
        XCTAssertEqual(FaustUIValue.normalized(50, in: 0 ... 100, scale: .log), 0.5, accuracy: 1e-9)

        let ranges: [ClosedRange<Double>] = [0 ... 1, 20 ... 20000, -60 ... 0]
        for scale in [FaustUIScale.linear, .log, .exp] {
            for range in ranges {
                XCTAssertEqual(FaustUIValue.value(at: 0, in: range, step: 0, scale: scale), range.lowerBound)
                XCTAssertEqual(FaustUIValue.value(at: 1, in: range, step: 0, scale: scale), range.upperBound)
                let value = FaustUIValue.value(at: 0.3, in: range, step: 0, scale: scale)
                XCTAssertEqual(FaustUIValue.normalized(value, in: range, scale: scale), 0.3, accuracy: 1e-6)
            }
        }
    }

    // MARK: range and min/max

    func testRangeAndLimitsAreInterchangeable() {
        let a = FaustUI(type: .hslider, label: "a", address: "/a", range: -1 ... 3, step: 0.1)
        let b = FaustUI(type: .hslider, label: "b", address: "/b", min: -1, max: 3, step: 0.1)
        XCTAssertEqual(a.range, b.range)
        XCTAssertEqual(a.min, b.min)
        XCTAssertEqual(a.max, b.max)

        let bar = FaustHBargraph(label: "c", address: "/c", min: 3, max: -1, value: .constant(0))
        XCTAssertEqual(bar.range, -1 ... 3)
        XCTAssertEqual(FaustVBargraph(label: "d", address: "/d", range: -1 ... 3, value: .constant(0)).max, 3)
    }
}
