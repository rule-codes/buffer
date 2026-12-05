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
        .library(name: "Buffer Test Support", targets: ["Buffer Test Support"]),
        .library(name: "Buffer Linear", targets: ["Buffer Linear"]),
        .library(name: "Buffer Ring", targets: ["Buffer Ring"]),
        .library(name: "Buffer Slab", targets: ["Buffer Slab"]),
        .library(name: "Buffer Slots", targets: ["Buffer Slots"]),
        .library(name: "Buffer Linked", targets: ["Buffer Linked"]),
        .library(name: "Buffer Sharing", targets: ["Buffer Sharing"]),
        .library(name: "Buffer Storage", targets: ["Buffer Storage"]),
    ],
    traits: [
        .trait(name: "Linear", description: "Buffer.Linear and Buffer.Linear.Bounded"),
        .trait(name: "Ring", description: "Buffer.Ring and Buffer.Ring.Bounded"),
        .trait(name: "Slab", description: "Buffer.Slab and its bounded, inline and small forms"),
        .trait(name: "Slots", description: "Buffer.Slots"),
        .trait(name: "Storage", description: "Storage.Generational as a Buffer.Protocol"),
        .trait(name: "Sharing", description: "Buffer.Shared", enabledTraits: ["Linear", "Ring", "Storage"]),
        .trait(name: "Linked", description: "Buffer.Linked", enabledTraits: ["Sharing"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemoryAllocatorArena", "MemoryInline", "MemorySmall"]),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Generational", "Memory"]),
        .package(url: "https://github.com/rule-codes/span", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main"),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(url: "https://github.com/rule-codes/cyclic", branch: "main", traits: ["Index", "Tagged"]),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/growth", branch: "main"),
        .package(url: "https://github.com/rule-codes/affine", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(url: "https://github.com/rule-codes/bit", branch: "main", traits: [.defaults, "Vector"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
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
            name: "Buffer Test Support",
            dependencies: [
                .target(name: "Buffer"),
                .target(name: "Buffer Linear"),
                .target(name: "Buffer Ring"),
                .target(name: "Buffer Slab"),
                .target(name: "Buffer Slots"),
                .target(name: "Buffer Linked"),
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
        .target(
            name: "Buffer Linear",
            dependencies: [
                .product(name: "Memory", package: "memory"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .target(name: "Buffer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Store", package: "store"),
                .product(name: "Span", package: "span"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Finite", package: "finite"),
                .product(name: "Property", package: "property"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Sources/Buffer Linear"
        ),
        .testTarget(
            name: "Buffer Linear Tests",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Span", package: "span"),
                .product(name: "Store", package: "store"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ownership", package: "ownership"),
                .target(name: "Buffer Linear"),
                .target(name: "Buffer Test Support"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Tests/Buffer Linear Tests"
        ),
        .testTarget(
            name: "Buffer Linear Bounded Tests",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Span", package: "span"),
                .product(name: "Store", package: "store"),
                .product(name: "Ownership", package: "ownership"),
                .target(name: "Buffer Linear"),
                .target(name: "Buffer Test Support"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Tests/Buffer Linear Bounded Tests"
        ),
        .testTarget(
            name: "Buffer Linear Decision Column Integration Tests",
            dependencies: [
                .target(name: "Buffer Linear"),
                .target(name: "Buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Store", package: "store"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Tests/Buffer Linear Decision Column Integration Tests"
        ),
        .target(
            name: "Buffer Ring",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Span", package: "span"),
                .product(name: "Store", package: "store"),
                .product(name: "Cyclic", package: "cyclic"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Property", package: "property"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Sources/Buffer Ring"
        ),
        .testTarget(
            name: "Buffer Ring Tests",
            dependencies: [
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Span", package: "span"),
                .product(name: "Store", package: "store"),
                .product(name: "Iterator", package: "iterator"),
                .target(name: "Buffer Ring"),
                .target(name: "Buffer Test Support"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Property", package: "property"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Tests/Buffer Ring Tests"
        ),
        .testTarget(
            name: "Buffer Ring Decision Column Integration Tests",
            dependencies: [
                .target(name: "Buffer Ring"),
                .target(name: "Buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
            ],
            path: "Tests/Buffer Ring Decision Column Integration Tests"
        ),
        .target(
            name: "Buffer Slab",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Growth", package: "growth"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Bit Vector", package: "bit"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Affine", package: "affine"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Property", package: "property"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Memory Inline", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Iterator", package: "iterator"),
            ],
            path: "Sources/Buffer Slab"
        ),
        .testTarget(
            name: "Buffer Slab Tests",
            dependencies: [
                .product(name: "Bit Vector", package: "bit"),
                .target(name: "Buffer Test Support"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .target(name: "Buffer Slab"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Storage", package: "storage"),
            ],
            path: "Tests/Buffer Slab Tests"
        ),
        .testTarget(
            name: "Buffer Slab Bounded Tests",
            dependencies: [
                .target(name: "Buffer Slab"),
                .target(name: "Buffer Test Support"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Storage", package: "storage"),
            ],
            path: "Tests/Buffer Slab Bounded Tests"
        ),
        .testTarget(
            name: "Buffer Slab Inline Tests",
            dependencies: [
                .target(name: "Buffer Test Support"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .target(name: "Buffer Slab"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Tests/Buffer Slab Inline Tests"
        ),
        .testTarget(
            name: "Buffer Slab Small Tests",
            dependencies: [
                .target(name: "Buffer Test Support"),
                .product(name: "Memory", package: "memory"),
                .target(name: "Buffer Slab"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Storage", package: "storage"),
            ],
            path: "Tests/Buffer Slab Small Tests"
        ),
        .target(
            name: "Buffer Slots",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Affine", package: "affine"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Property", package: "property"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Sources/Buffer Slots"
        ),
        .testTarget(
            name: "Buffer Slots Tests",
            dependencies: [
                .product(name: "Store", package: "store"),
                .product(name: "Ordinal", package: "ordinal"),
                .target(name: "Buffer Slots"),
                .target(name: "Buffer Test Support"),
                .target(name: "Buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Property", package: "property"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Tests/Buffer Slots Tests"
        ),
        .target(
            name: "Buffer Linked",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .target(name: "Buffer Sharing"),
                .product(name: "Storage", package: "storage"),
                .target(name: "Buffer Storage"),
            ],
            path: "Sources/Buffer Linked"
        ),
        .testTarget(
            name: "Buffer Linked Tests",
            dependencies: [
                .target(name: "Buffer Linked"),
                .target(name: "Buffer Test Support"),
            ],
            path: "Tests/Buffer Linked Tests"
        ),
        .target(
            name: "Buffer Sharing",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Affine", package: "affine"),
                .target(name: "Buffer"),
                .target(name: "Buffer Linear"),
                .target(name: "Buffer Ring"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Span", package: "span"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Property", package: "property"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Memory Small", package: "memory"),
                .target(name: "Buffer Storage"),
            ],
            path: "Sources/Buffer Sharing"
        ),
        .testTarget(
            name: "Buffer Sharing Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Buffer Sharing"),
                .target(name: "Buffer Linear"),
                .target(name: "Buffer Ring"),
                .target(name: "Buffer Test Support"),
                .product(name: "Index", package: "index"),
                .target(name: "Buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Span", package: "span"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Property", package: "property"),
                .product(name: "Memory Small", package: "memory"),
            ],
            path: "Tests/Buffer Sharing Tests"
        ),
        .testTarget(
            name: "Buffer Sharing Decision Column Integration Tests",
            dependencies: [
                .target(name: "Buffer Sharing"),
                .target(name: "Buffer Linear"),
                .target(name: "Buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Tests/Buffer Sharing Decision Column Integration Tests"
        ),
        .target(
            name: "Buffer Storage",
            dependencies: [
                .target(name: "Buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Buffer Storage"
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
            .enableExperimentalFeature("BuiltinModule"),
            .enableExperimentalFeature("RawLayout"),
            .treatAllWarnings(as: .error),
        ]
}
