// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FocusPulse",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "FocusPulseCore",
            targets: ["FocusPulseCore"]
        ),
    ],
    targets: [
        .target(
            name: "FocusPulseCore",
            path: "Sources/FocusPulseCore"
        ),
        .testTarget(
            name: "FocusPulseCoreTests",
            dependencies: ["FocusPulseCore"],
            path: "Tests/FocusPulseCoreTests"
        ),
    ]
)
