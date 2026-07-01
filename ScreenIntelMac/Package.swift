// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ScreenIntelMac",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "ScreenIntelMac", targets: ["ScreenIntelMac"])
    ],
    targets: [
        .executableTarget(
            name: "ScreenIntelMac",
            path: "Sources/ScreenIntelMac"
        ),
        .testTarget(
            name: "ScreenIntelMacTests",
            dependencies: ["ScreenIntelMac"],
            path: "Tests/ScreenIntelMacTests"
        )
    ]
)
