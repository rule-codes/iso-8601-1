// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iso-8601-1",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ISO 8601-1", targets: ["ISO 8601-1"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso-8601", branch: "main"),
    ],
    targets: [
        .target(
            name: "ISO 8601-1",
            dependencies: [
                .product(name: "ISO 8601", package: "iso-8601"),
            ]
        ),
        .testTarget(
            name: "ISO 8601-1 Tests",
            dependencies: [
                .target(name: "ISO 8601-1")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
