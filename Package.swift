// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-swift-metrics",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "CoreMetrics", targets: ["CoreMetrics"]),
        .library(name: "Metrics", targets: ["Metrics"]),
        .library(name: "MetricsTestKit", targets: ["MetricsTestKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-codes/metric", branch: "main"),
    ],
    targets: [
        .target(
            name: "CoreMetrics",
            dependencies: [
                .product(name: "Lock", package: "lock")
            ]
        ),
        .target(
            name: "Metrics",
            dependencies: [
                .target(name: "CoreMetrics")
            ]
        ),
        .target(
            name: "MetricsTestKit",
            dependencies: [
                .target(name: "CoreMetrics"),
                .target(name: "Metrics"),
                .product(name: "Metric", package: "metric"),
            ]
        ),
        .testTarget(
            name: "MetricsTests",
            dependencies: [
                .target(name: "CoreMetrics"),
                .target(name: "Metrics"),
                .target(name: "MetricsTestKit"),
            ]
        ),
        .testTarget(
            name: "Metrics Fork Tests",
            dependencies: [
                .target(name: "CoreMetrics"),
                .target(name: "MetricsTestKit"),
            ],
            path: "Fork Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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
