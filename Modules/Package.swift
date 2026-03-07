// swift-tools-version: 5.10
// Package central de WhoDroppedIt iOS.

import PackageDescription

let package = Package(
    name: "WhoDroppedItKit",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        // Briques transverses
        .library(name: "Core", targets: ["Core"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Networking", targets: ["Networking"]),
    ],
    targets: [
        // MARK: - Core

        .target(
            name: "Core",
            dependencies: [],
            path: "Sources/Core"
        ),
        .testTarget(
            name: "CoreTests",
            dependencies: ["Core"],
            path: "Tests/CoreTests"
        ),

        // MARK: - DesignSystem

        .target(
            name: "DesignSystem",
            dependencies: ["Core"],
            path: "Sources/DesignSystem"
        ),

        // MARK: - Networking

        .target(
            name: "Networking",
            dependencies: [
                "Core",
            ],
            path: "Sources/Networking"
        ),
    ]
)
