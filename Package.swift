// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "StorageStatus",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "StorageStatusCore",
            targets: ["StorageStatusCore"]
        ),
        .executable(
            name: "StorageStatusApp",
            targets: ["StorageStatusApp"]
        )
    ],
    targets: [
        .target(name: "StorageStatusCore"),
        .executableTarget(
            name: "StorageStatusApp",
            dependencies: ["StorageStatusCore"]
        ),
        .testTarget(
            name: "StorageStatusCoreTests",
            dependencies: ["StorageStatusCore"]
        )
    ]
)
