// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "UlaqCore",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(name: "UlaqCore", targets: ["UlaqCore"]),
    ],
    targets: [
        .target(
            name: "UlaqCore",
            path: "Sources/UlaqCore",
            resources: [
                .copy("PrivacyInfo.xcprivacy"),
            ]
        ),
        .testTarget(
            name: "UlaqCoreTests",
            dependencies: ["UlaqCore"],
            path: "Tests/UlaqCoreTests"
        ),
    ]
)
