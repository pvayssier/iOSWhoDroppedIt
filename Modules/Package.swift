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
        .library(name: "DI", targets: ["DI"]),

        // Features — produits utilisés par l'app target
        .library(name: "FeatureHome", targets: ["FeatureHome"]),
        .library(name: "FeatureRoom", targets: ["FeatureRoom"]),
        .library(name: "FeatureGame", targets: ["FeatureGame"]),
        .library(name: "FeatureMusicKit", targets: ["FeatureMusicKit"]),

        .library(name: "Previews", targets: ["FeatureHomePreviews", "FeatureRoomPreviews", "FeatureGamePreviews"]),

        // NB : les FeatureXxxPreviews ne sont PAS exposés en products → l'app
        // target ne peut pas les importer. Ils sont visibles uniquement
        // depuis Xcode (schémas Modules) pour le canvas de preview.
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

        // FeatureHome
        .target(
            name: "FeatureHome",
            dependencies: [
                "Core", "DesignSystem", "Networking", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureHome",
            // Previews/ est physiquement nesté ici mais compilé par
            // FeatureHomePreviews uniquement.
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

        // FeatureRoom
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
                "FeatureRoom", "Core",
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

        // FeatureGame — dépend de FeatureRoom car Game/Reveal consomment la
        // RoomSession + le RoomRepository (vote, nextRound). Couplage naturel :
        // ce sont deux phases du même cycle de partie.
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
                "FeatureGame", "FeatureRoom", "DesignSystem", "Core", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureGame/Previews"
        ),

        // FeatureMusicKit (pas de Previews pour l'instant — UI non créée)
        .target(
            name: "FeatureMusicKit",
            dependencies: [
                "Core", "DesignSystem", "DI",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Sources/FeatureMusicKit"
        ),
        .testTarget(
            name: "FeatureMusicKitTests",
            dependencies: [
                "FeatureMusicKit", "Core",
                .product(name: "Factory", package: "Factory"),
            ],
            path: "Tests/FeatureMusicKitTests"
        ),
    ]
)
