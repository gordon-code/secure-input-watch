// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "secure-input-watch",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "secure-input-watch", targets: ["secure-input-watch"])
    ],
    targets: [
        .target(name: "SIWCore"),
        .target(
            name: "SIWStore",
            dependencies: ["SIWCore"],
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
        .target(
            name: "SIWPlatform",
            dependencies: ["SIWCore"]
        ),
        .target(
            name: "SIWCLI",
            dependencies: ["SIWCore", "SIWStore"]
        ),
        .executableTarget(
            name: "secure-input-watch",
            dependencies: ["SIWCore", "SIWStore", "SIWPlatform", "SIWCLI"]
        ),
        .testTarget(
            name: "SIWCoreTests",
            dependencies: ["SIWCore"]
        ),
        .testTarget(
            name: "SIWStoreTests",
            dependencies: ["SIWStore", "SIWCore"]
        ),
        .testTarget(
            name: "SIWPlatformTests",
            dependencies: ["SIWPlatform", "SIWCore"]
        ),
        .testTarget(
            name: "SIWCLITests",
            dependencies: ["SIWCLI", "SIWCore", "SIWStore", "secure-input-watch"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
