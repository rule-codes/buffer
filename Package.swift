// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "buffer",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Buffer", targets: ["Buffer"]),

        .library(name: "Buffer Foundation Integration", targets: ["Buffer Foundation Integration"]),
        .library(name: "Buffer Test Support", targets: ["Buffer Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
    ],
    targets: [
        .testTarget(
            name: "Absorbed swift-buffer-storage Tests",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .target(name: "Buffer"),
            ],
            path: "Tests/Absorbed swift-buffer-storage Tests"
        ),
        .testTarget(
            name: "Absorbed swift-buffer-index Tests",
            dependencies: [
                .product(name: "Index", package: "index"),
                .target(name: "Buffer"),
            ],
            path: "Tests/Absorbed swift-buffer-index Tests"
        ),
        .target(
            name: "Buffer",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Store", package: "store"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Buffer"
        ),

        .target(
            name: "Buffer Foundation Integration",
            dependencies: [
                .target(name: "Buffer")
            ],
            path: "Sources/Buffer Foundation Integration"
        ),
        .target(
            name: "Buffer Test Support",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Store", package: "store"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Memory", package: "memory"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Buffer Tests",
            dependencies: [
                .target(name: "Buffer"),
                .target(name: "Buffer Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Store", package: "store"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Buffer Tests"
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
