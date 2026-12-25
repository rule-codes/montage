// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "montage",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Montage", targets: ["Montage"]),
        .library(name: "Montage Test Support", targets: ["Montage Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/film", branch: "main", traits: ["Command"]),
        .package(url: "https://github.com/rule-codes/picture", branch: "main", traits: ["CPU", "Coder", "Drawing", "Metal", "PNG", "FileCache"]),
        .package(url: "https://github.com/rule-codes/motion", branch: "main", traits: ["Timeline"]),
        .package(url: "https://github.com/rule-codes/tempo", branch: "main"),
        .package(url: "https://github.com/rule-codes/signal", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/timeline", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Montage",
            dependencies: [
                .product(name: "Film", package: "film"),
                .product(name: "Motion Reel", package: "motion"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Signal", package: "signal"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Tempo", package: "tempo"),
                .product(name: "Timeline", package: "timeline"),
            ]
        ),
        .target(
            name: "Montage Test Support",
            dependencies: [
                .target(name: "Montage")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Montage Tests",
            dependencies: [
                .target(name: "Montage"),
                .target(name: "Montage Test Support"),
                .product(name: "Film", package: "film"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Signal", package: "signal"),
                .product(name: "Tempo", package: "tempo"),
                .product(name: "Timeline", package: "timeline"),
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
