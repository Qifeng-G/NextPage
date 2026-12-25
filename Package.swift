// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "NextPageCore",
    platforms: [.iOS(.v18), .macOS(.v14)],
    products: [
        .library(name: "NextPageCore", targets: ["NextPageCore"])
    ],
    targets: [
        .target(
            name: "NextPageCore",
            path: "Sources/NextPageCore",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "NextPageCoreTests",
            dependencies: ["NextPageCore"],
            path: "Tests/NextPageCoreTests",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
