// swift-tools-version: 6.0

// Builds the Getting Started and Topics sample documents with Fabric's procedural graph API.
// It lives beside the samples, outside Fabric's own package, so it never builds
// or runs with Fabric's targets and tests. Run it from the Fabric checkout root:
//
//   swift run --package-path "Fabric-Samples/Tools/SampleGenerator" SampleGenerator [output folder] [--overwrite]

import PackageDescription

let package = Package(
    name: "SampleGenerator",
    platforms: [.macOS(.v15)],
    dependencies: [
        // Fabric-Samples is a submodule of Fabric: this is the enclosing checkout. Satin comes
        // through Fabric, which links it; linking it here too would load every Satin class twice.
        .package(path: "../../.."),
    ],
    targets: [
        .executableTarget(
            name: "SampleGenerator",
            dependencies: [
                .product(name: "Fabric", package: "Fabric"),
            ]
        ),
    ],
    swiftLanguageModes: [.v5]
)
