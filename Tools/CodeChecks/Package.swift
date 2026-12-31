// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "CodeChecks",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "603.0.0")
    ],
    targets: [
        .target(
            name: "CodeChecksCore",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftOperators", package: "swift-syntax"),
            ]
        ),
        .executableTarget(name: "CodeChecks", dependencies: ["CodeChecksCore"]),
        .testTarget(name: "CodeChecksTests", dependencies: ["CodeChecksCore"]),
    ]
)
