// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "WhoDroppedItKit",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .library(name: "Core", targets: ["Core"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Networking", targets: ["Networking"]),
        .library(name: "DI", targets: ["DI"]),

        .library(name: "FeatureHome", targets: ["FeatureHome"]),
        .library(name: "FeatureRoom", targets: ["FeatureRoom"]),
        .library(name: "FeatureGame", targets: ["FeatureGame"]),

        .library(name: "Previews", targets: ["FeatureHomePreviews", "FeatureRoomPreviews", "FeatureGamePreviews"]),
    ],
    dependencies: [
        .package(url: "https://github.com/hmlongco/Factory.git", from: "2.4.0"),
        .package(url: "https://github.com/socketio/socket.io-client-swift.git", from: "16.1.0"),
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
                .product(name: "SocketIO", package: "socket.io-client-swift"),
            ],
            path: "Sources/Networking"
        ),
        .testTarget(
            name: "NetworkingTests",
            dependencies: ["Networking", "Core"],
            path: "Tests/NetworkingTests"
        ),

        // MARK: - DI

        .target(
            name: "DI",
            dependencies: [
                "Core",
                "Networking",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/DI"
        ),
        .testTarget(
            name: "DITests",
            dependencies: ["DI", "Core", "Networking"],
            path: "Tests/DITests"
        ),

        // MARK: - Features

        .target(
            name: "FeatureHome",
            dependencies: [
                "Core", "DesignSystem", "Networking", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureHome",
            exclude: ["Previews"]
        ),
        .testTarget(
            name: "FeatureHomeTests",
            dependencies: [
                "FeatureHome",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Tests/FeatureHomeTests"
        ),
        .target(
            name: "FeatureHomePreviews",
            dependencies: [
                "FeatureHome", "DesignSystem", "Core", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureHome/Previews"
        ),

        .target(
            name: "FeatureRoom",
            dependencies: [
                "Core", "DesignSystem", "Networking", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureRoom",
            exclude: ["Previews"]
        ),
        .testTarget(
            name: "FeatureRoomTests",
            dependencies: [
                "FeatureRoom", "Core", "Networking",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Tests/FeatureRoomTests"
        ),
        .target(
            name: "FeatureRoomPreviews",
            dependencies: [
                "FeatureRoom", "DesignSystem", "Core", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureRoom/Previews"
        ),

        .target(
            name: "FeatureGame",
            dependencies: [
                "Core", "DesignSystem", "Networking", "DI", "FeatureRoom",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureGame",
            exclude: ["Previews"]
        ),
        .testTarget(
            name: "FeatureGameTests",
            dependencies: [
                "FeatureGame", "FeatureRoom", "Core",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Tests/FeatureGameTests"
        ),
        .target(
            name: "FeatureGamePreviews",
            dependencies: [
                "FeatureGame", "FeatureRoom", "FeatureRoomPreviews", "DesignSystem", "Core", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureGame/Previews"
        ),
    ]
)
