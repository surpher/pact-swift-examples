// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "AnimalService",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/hummingbird-project/hummingbird", from: "2.0.0"),
        .package(url: "https://github.com/pact-foundation/pact-swift", from: "2.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "AnimalService",
            dependencies: [
                .product(name: "Hummingbird", package: "hummingbird"),
            ]
        ),
        .testTarget(
            name: "AnimalServiceTests",
            dependencies: [
                "AnimalService",
                .product(name: "HummingbirdTesting", package: "hummingbird"),
                .product(name: "PactSwift", package: "pact-swift"),
            ]
        ),
    ]
)
