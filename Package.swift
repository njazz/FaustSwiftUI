// swift-tools-version:5.5

// Package.swift
// Swift Package Manager manifest for FaustUIWrapper

import PackageDescription

let package = Package(
    name: "FaustSwiftUI",
    platforms: [
        .iOS(.v15),
        .macOS(.v11)
    ],
    products: [
        .library(
            name: "FaustSwiftUI",
            targets: ["FaustSwiftUI"]
        )
    ],
    targets: [
        .target(
            name: "FaustSwiftUI",
            dependencies: [],
            path: "Sources/",
            exclude: ["Classic/README.md"],
            resources: []
        ),
        .testTarget(
            name: "FaustUIWrapperTests",
            dependencies: ["FaustSwiftUI"],
            path: "Tests/",
            exclude: ["uitester.dsp", "uitester.dsp.json"]
        )
    ]
)
