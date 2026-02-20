// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TinkerCore",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "TinkerCore", targets: ["TinkerCore"]),
    ],
    targets: [
        .target(
            name: "TinkerCore",
            path: "Sources/TinkerCore",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "TinkerCoreTests",
            dependencies: ["TinkerCore"],
            path: "Tests/TinkerCoreTests",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
